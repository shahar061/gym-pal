enum ProPlan { yearly, monthly, forever }

/// A way to pay for Gym Pal Pro.
class ProOffer {
  const ProOffer({required this.plan, required this.price, this.freeDays = 0});

  final ProPlan plan;

  /// In the buyer's own currency, like "$19.99".
  final String price;

  /// Days before the first payment. Zero for people who had them before.
  final int freeDays;
}

/// Paying didn't work, in a way the user can read about.
class ProException implements Exception {
  const ProException(this.message);

  final String message;
}

/// Where Gym Pal Pro is bought and remembered.
abstract interface class ProStore {
  /// False when this build can't sell anything.
  bool get available;

  /// Sends whether Pro is on, now and after every change. It also works
  /// without a connection, from what was known last.
  Stream<bool> get pro;

  /// Ties what was bought to an account, so it works on a new phone too. Null
  /// after signing out.
  Future<void> useAccount(String? id);

  /// Empty when there is nothing to buy. Throws a [ProException].
  Future<List<ProOffer>> offers();

  /// Whether Pro is on now. False when the user backs out. Throws a
  /// [ProException].
  Future<bool> buy(ProOffer offer);

  /// Looks for an earlier purchase. Throws a [ProException].
  Future<bool> restore();
}

/// For builds without a shop. Everything is open in them.
class NoProStore implements ProStore {
  const NoProStore();

  @override
  bool get available => false;

  @override
  Stream<bool> get pro => const Stream.empty();

  @override
  Future<void> useAccount(String? id) async {}

  @override
  Future<List<ProOffer>> offers() async => const [];

  @override
  Future<bool> buy(ProOffer offer) async => false;

  @override
  Future<bool> restore() async => false;
}
