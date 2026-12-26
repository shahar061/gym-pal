import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import 'account_controller.dart';
import 'pro_store.dart';
import 'session_controller.dart';

/// Knows whether Gym Pal Pro is on, and what is free without it.
class ProController extends ChangeNotifier {
  ProController(this._store, this._account, this._sessions) {
    _changes = _store.pro.listen((on) {
      _known = true;
      _isPro = on;
      _apply();
    });
    _account.addListener(_followAccount);
    _followAccount();
    _apply();
  }

  static const freePrograms = 1;
  static const freeWorkouts = 4;
  static const freeExercises = 7;
  static const freeMonths = 3;

  final ProStore _store;
  final AccountController _account;
  final SessionController _sessions;
  late final StreamSubscription<bool> _changes;
  bool _known = false;
  bool _isPro = false;
  bool _followed = false;
  String? _accountId;

  /// False when this build can't sell Pro.
  bool get available => _store.available;

  bool get isPro => _isPro;

  /// The free limits count. Until the store has answered they don't, so that
  /// nobody who paid gets stopped.
  bool get limited => available && _known && !_isPro;

  /// Charts and muscle weeks from before this are part of Pro. Null when all
  /// of them are open.
  DateTime? get chartsFrom {
    if (!limited) return null;
    final now = clock.now();
    return DateTime(now.year, now.month - freeMonths, now.day);
  }

  void _apply() {
    _sessions.coaching = !limited;
    notifyListeners();
  }

  void _followAccount() {
    // An expired sign-in is still the same person.
    if (_account.expired) return;
    final id = _account.account?.id;
    if (_followed && id == _accountId) return;
    _followed = true;
    _accountId = id;
    unawaited(
      _store.useAccount(id).onError((error, _) {
        debugPrint('Telling the store about the account failed: $error');
        // Tried again when the account changes or syncs.
        _followed = false;
      }),
    );
  }

  /// Ways to pay, the one to choose first at the start.
  Future<List<ProOffer>> offers() async =>
      [...await _store.offers()]
        ..sort((a, b) => a.plan.index.compareTo(b.plan.index));

  Future<bool> buy(ProOffer offer) => _store.buy(offer);

  Future<bool> restore() => _store.restore();

  @override
  void dispose() {
    _account.removeListener(_followAccount);
    unawaited(_changes.cancel());
    super.dispose();
  }
}
