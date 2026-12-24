import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import 'cloud.dart';

/// The server, or [NoCloud] in a build without one.
Future<Cloud> openCloud() async {
  // On an iPhone, Google sign-in also needs Apple sign-in beside it.
  if (Config.supabaseUrl.isEmpty || !Platform.isAndroid) return const NoCloud();
  await Supabase.initialize(
    url: Config.supabaseUrl,
    publishableKey: Config.supabaseKey,
  );
  return SupabaseCloud(Supabase.instance.client);
}

class SupabaseCloud implements Cloud {
  SupabaseCloud(this._client);

  final SupabaseClient _client;
  Future<void>? _googleReady;

  static const _page = 500;

  /// Two uploads at once can finish out of order, so look back a little.
  static const _overlap = Duration(minutes: 1);

  static const _offline = SignInException(
    'Signing in didn’t work. Check your connection and try again.',
  );

  @override
  bool get available => true;

  @override
  Account? get account => switch (_client.auth.currentUser) {
    null => null,
    final user => Account(id: user.id, email: user.email ?? ''),
  };

  @override
  Stream<void> get accountChanges =>
      _client.auth.onAuthStateChange
      // Errors here are failed token refreshes, which happen offline.
      .handleError((Object _) {});

  @override
  Future<Account?> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    try {
      await (_googleReady ??= google.initialize(
        serverClientId: Config.googleServerClientId,
      ));
      final user = await google.authenticate();
      final token = user.authentication.idToken;
      if (token == null) throw _offline;
      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: token,
      );
      return account;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw _offline;
    } on AuthException {
      throw _offline;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException {
      // The phone has already forgotten the account. Only telling the server
      // failed, and that sign-in runs out by itself.
    }
    await _forgetGoogle();
  }

  @override
  Future<void> deleteAccount() async {
    await _client.rpc<void>('delete_account');
    await signOut();
  }

  /// So that the next sign-in asks which account to use.
  Future<void> _forgetGoogle() async {
    try {
      await (_googleReady ??= GoogleSignIn.instance.initialize(
        serverClientId: Config.googleServerClientId,
      ));
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException {
      // It only means Google may suggest the same account again.
    }
  }

  @override
  Future<List<CloudRecord>> changedSince(String? since) async {
    var from = since == null
        ? null
        : DateTime.parse(since).toUtc().subtract(_overlap).toIso8601String();
    final found = <(String, String), CloudRecord>{};
    while (true) {
      var query = _client.from('records').select('kind, id, data, changed_at');
      if (from != null) query = query.gte('changed_at', from);
      final rows = await query
          .order('changed_at', ascending: true)
          .limit(_page);
      for (final row in rows) {
        final kind = row['kind'] as String;
        final id = row['id'] as String;
        from = row['changed_at'] as String;
        // Newer versions of the app may keep more kinds.
        final known = RecordKind.values.asNameMap()[kind];
        if (known == null) continue;
        // Taken out first, so that a repeated one moves to the end.
        found
          ..remove((kind, id))
          ..[(kind, id)] = CloudRecord(
            kind: known,
            id: id,
            data: row['data'] as Map<String, dynamic>?,
            changedAt: from,
          );
      }
      if (rows.length < _page) return [...found.values];
    }
  }

  @override
  Future<void> upload(List<CloudRecord> records) =>
      _client.from('records').upsert([
        for (final r in records)
          {'kind': r.kind.name, 'id': r.id, 'data': r.data},
      ], onConflict: 'user_id,kind,id');
}
