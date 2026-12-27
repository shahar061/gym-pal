/// What kinds of things an account keeps. The names are stored: never change
/// them.
enum RecordKind { program, exercise, session }

/// Before there could be several programs, the only one had this id in the
/// account. Its data has the program's own id.
const onlyProgram = 'current';

/// One program, own exercise or finished workout, as the account keeps it.
class CloudRecord {
  const CloudRecord({
    required this.kind,
    required this.id,
    required this.data,
    this.changedAt = '',
  });

  final RecordKind kind;
  final String id;

  /// Null when it was deleted.
  final Map<String, dynamic>? data;

  /// The server's time of the last change, exactly as the server wrote it.
  final String changedAt;
}

class Account {
  const Account({required this.id, required this.email});

  final String id;
  final String email;
}

/// Signing in failed in a way the user can read about.
class SignInException implements Exception {
  const SignInException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The account on the server and what it keeps.
abstract interface class Cloud {
  /// False when this build has no server to sign in to.
  bool get available;

  /// The one signed in, also without a connection.
  Account? get account;

  /// Fires when someone is signed in or out, also by the server.
  Stream<void> get accountChanges;

  /// Returns null when the user backs out.
  Future<Account?> signInWithGoogle();

  Future<void> signOut();

  /// Deletes the account and everything in it.
  Future<void> deleteAccount();

  /// Records changed after [since], oldest change first. All when it is null.
  /// Can repeat some that were already returned.
  Future<List<CloudRecord>> changedSince(String? since);

  Future<void> upload(List<CloudRecord> records);
}

/// For builds without a server: the app works, but there is no signing in.
class NoCloud implements Cloud {
  const NoCloud();

  @override
  bool get available => false;

  @override
  Account? get account => null;

  @override
  Stream<void> get accountChanges => const Stream.empty();

  @override
  Future<Account?> signInWithGoogle() => throw UnsupportedError('No server');

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() => throw UnsupportedError('No server');

  @override
  Future<List<CloudRecord>> changedSince(String? since) async => const [];

  @override
  Future<void> upload(List<CloudRecord> records) async {}
}
