import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/program.dart';
import 'cloud.dart';
import 'program_controller.dart';
import 'record_json.dart';
import 'session_controller.dart';
import 'sync_store.dart';

/// Signs in and out, and keeps the phone and the account the same.
///
/// The phone's storage always comes first: nothing waits for a connection.
/// Changes made here are uploaded when there is one, and then what other
/// phones changed comes in.
class AccountController extends ChangeNotifier {
  AccountController._(
    this._cloud,
    this._store,
    this._program,
    this._sessions,
    this._asking,
    this._expired,
  ) {
    _signedIn = account != null;
    _program.onSaved = _saved;
    _sessions.onSaved = _saved;
    _changes = _cloud.accountChanges.listen((_) {
      if (account != null) {
        _signedIn = true;
      } else if (_signedIn) {
        _signedIn = false;
        _expired = !_leaving;
      }
      notifyListeners();
    });
    if (account != null) unawaited(sync());
  }

  static Future<AccountController> load(
    Cloud cloud,
    SyncStore store,
    ProgramController program,
    SessionController sessions,
  ) async {
    final owner = await store.owner();
    final signedOut = cloud.available && cloud.account == null;
    return AccountController._(
      cloud,
      store,
      program,
      sessions,
      signedOut && owner == null && !await store.skippedSignIn(),
      signedOut && owner != null,
    );
  }

  static const _saveDelay = Duration(seconds: 2);
  static const _retryDelay = Duration(minutes: 1);
  static const _batch = 50;

  final Cloud _cloud;
  final SyncStore _store;
  final ProgramController _program;
  final SessionController _sessions;
  late final StreamSubscription<void> _changes;
  bool _asking;
  bool _expired;
  bool _signedIn = false;
  bool _leaving = false;
  bool _disposed = false;

  /// False when this build has no server to sign in to.
  bool get available => _cloud.available;

  Account? get account => _cloud.account;

  /// True on the first start, until you sign in or choose not to.
  bool get askToSignIn => _asking;

  /// True when the server ended the sign-in, for example after a long time.
  bool get expired => _expired && account == null;

  // Signing in and out

  Future<void> skipSignIn() async {
    _asking = false;
    notifyListeners();
    await _store.skipSignIn();
  }

  /// Returns false when the user backs out. Throws a [SignInException].
  Future<bool> signIn() async {
    final account = await _cloud.signInWithGoogle();
    if (account == null) return false;
    final owner = await _store.owner();
    if (owner != null && owner != account.id) {
      // Mixing two people's workouts can't be undone.
      _leaving = true;
      await _cloud.signOut();
      _leaving = false;
      throw const SignInException(
        'This phone has workouts from another account. Sign in with that '
        'account first, then sign out to switch.',
      );
    }
    _asking = false;
    _expired = false;
    notifyListeners();
    unawaited(sync());
    return true;
  }

  /// Uploads what it can before signing out. Returns how many changes are
  /// still only on this phone.
  Future<int> prepareSignOut() async {
    await sync().timeout(const Duration(seconds: 10), onTimeout: () {});
    return (await _store.pending()).length;
  }

  /// Signs out and empties the phone. The account keeps everything uploaded.
  Future<void> signOut() => _leave(_cloud.signOut);

  /// Deletes the account and empties the phone.
  Future<void> deleteAccount() => _leave(_cloud.deleteAccount);

  Future<void> _leave(Future<void> Function() leave) async {
    _leaving = true;
    try {
      _timer?.cancel();
      // A sync that is still going would fill the phone again.
      await _running;
      await leave();
      _sessions.forgetActive();
      await Future.wait([_program.saved, _sessions.saved]);
      await _store.clear();
      await Future.wait([_program.reload(), _sessions.reload()]);
      _asking = true;
      _expired = false;
      _syncFailed = false;
    } finally {
      _leaving = false;
      // Still signed in when it failed, so go on backing up.
      if (account != null) _syncIn(_saveDelay);
      notifyListeners();
    }
  }

  // Syncing

  Timer? _timer;
  Future<void>? _running;
  bool _again = false;
  bool _syncFailed = false;
  bool _allUploaded = false;
  ProgramChoice? _choice;

  bool get syncing => _running != null;

  /// True when the last try didn't get through.
  bool get syncFailed => _syncFailed;

  /// True when the account has everything on this phone.
  bool get backedUp => _allUploaded && !_syncFailed;

  /// Set while the user has to choose which program to use.
  ProgramChoice? get choice => _choice;

  void _saved() {
    if (account == null || _leaving) return;
    _allUploaded = false;
    _syncIn(_saveDelay);
  }

  void _syncIn(Duration delay) {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer(delay, sync);
  }

  /// Makes the phone and the account the same. Never throws: without a
  /// connection it tries again later.
  Future<void> sync() {
    if (account == null || _leaving || _disposed) return Future.value();
    _again = _running != null;
    return _running ??= _run();
  }

  Future<void> _run() async {
    _timer?.cancel();
    notifyListeners();
    try {
      do {
        _again = false;
        await _download();
        await _upload();
      } while (_again && !_leaving);
      _allUploaded = (await _store.pending()).isEmpty;
      _syncFailed = false;
    } catch (error) {
      // Mostly no connection, which is normal in a gym.
      debugPrint('Sync failed: $error');
      _syncFailed = true;
      if (account != null && !_leaving) _syncIn(_retryDelay);
    } finally {
      _running = null;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _download() async {
    final owner = account?.id;
    if (owner == null) return;
    final since = await _store.syncedTo();
    final records = await _cloud.changedSince(since);
    await Future.wait([_program.saved, _sessions.saved]);
    final chosen = await _store.owner() == null
        ? await _chooseProgram(records)
        : null;
    if (_leaving || account?.id != owner) return;
    if (await _store.apply(owner, records)) {
      await Future.wait([_program.reload(), _sessions.reload()]);
    }
    if (chosen != null) {
      _program.useProgram(chosen);
      await _program.saved;
    }
  }

  /// On the first sync both the phone and the account can have a program in
  /// use. Returns the id of the one the user picks.
  Future<String?> _chooseProgram(List<CloudRecord> records) async {
    final here = _program.program;
    final there = <String, Program>{};
    for (final r in records) {
      if (r.kind != RecordKind.program) continue;
      final id = SyncStore.localId(r);
      r.data == null ? there.remove(id) : there[id] = programFromJson(r.data!);
    }
    if (here == null || there.isEmpty || there.containsKey(here.id)) {
      return null;
    }
    final inAccount = there.values.reduce(
      (a, b) => (b.usedAt ?? _never).isAfter(a.usedAt ?? _never) ? b : a,
    );
    final choice = _choice = ProgramChoice._(here, inAccount);
    notifyListeners();
    final useHere = await choice._useHere.future;
    _choice = null;
    if (!_disposed) notifyListeners();
    return useHere ? here.id : inAccount.id;
  }

  static final _never = DateTime(0);

  Future<void> _upload() async {
    while (account != null && !_leaving) {
      final pending = (await _store.pending()).take(_batch).toList();
      if (pending.isEmpty) return;
      await _cloud.upload([for (final p in pending) await _store.read(p)]);
      for (final p in pending) {
        await _store.uploaded(p);
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _changes.cancel();
    super.dispose();
  }
}

/// Two programs, of which one will be in use. Both stay.
class ProgramChoice {
  ProgramChoice._(this.here, this.inAccount);

  final Program here;
  final Program inAccount;
  final _useHere = Completer<bool>();

  void choose({required bool here}) {
    if (!_useHere.isCompleted) _useHere.complete(here);
  }
}
