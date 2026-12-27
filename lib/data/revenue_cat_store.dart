import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../config.dart';
import 'pro_store.dart';

/// Google Play through RevenueCat, or [NoProStore] in a build without a key.
Future<ProStore> openProStore() async {
  if (Config.revenueCatKey.isEmpty || !Platform.isAndroid) {
    return const NoProStore();
  }
  try {
    await Purchases.configure(PurchasesConfiguration(Config.revenueCatKey));
    return RevenueCatStore();
  } catch (error) {
    // Training matters more than selling.
    debugPrint('The store didn’t open: $error');
    return const NoProStore();
  }
}

class RevenueCatStore implements ProStore {
  RevenueCatStore() {
    Purchases.addCustomerInfoUpdateListener(_heard);
    // Comes from the phone when there is no connection.
    unawaited(Purchases.getCustomerInfo().then(_heard, onError: (_) {}));
  }

  /// What the RevenueCat dashboard calls it.
  static const _entitlement = 'pro';

  final _pro = StreamController<bool>();
  final _packages = <ProPlan, Package>{};

  @override
  bool get available => true;

  @override
  Stream<bool> get pro => _pro.stream;

  bool _heard(CustomerInfo info) {
    final on = info.entitlements.active.containsKey(_entitlement);
    _pro.add(on);
    return on;
  }

  @override
  Future<void> useAccount(String? id) async {
    if (id != null) {
      _heard((await Purchases.logIn(id)).customerInfo);
    } else if (!await Purchases.isAnonymous) {
      _heard(await Purchases.logOut());
    }
  }

  @override
  Future<List<ProOffer>> offers() => _try(() async {
    final offering = (await Purchases.getOfferings()).current;
    _packages
      ..clear()
      ..addAll({
        ProPlan.yearly: ?offering?.annual,
        ProPlan.monthly: ?offering?.monthly,
        ProPlan.forever: ?offering?.lifetime,
      });
    return [
      for (final MapEntry(key: plan, value: package) in _packages.entries)
        _offer(plan, package.storeProduct),
    ];
  });

  static ProOffer _offer(ProPlan plan, StoreProduct product) {
    final option = product.defaultOption;
    return ProOffer(
      plan: plan,
      price: option?.fullPricePhase?.price.formatted ?? product.priceString,
      freeDays: switch (option?.freePhase?.billingPeriod) {
        null => 0,
        final period => switch (period.unit) {
          PeriodUnit.day => period.value,
          PeriodUnit.week => period.value * 7,
          PeriodUnit.month => period.value * 30,
          PeriodUnit.year => period.value * 365,
          PeriodUnit.unknown => 0,
        },
      },
    );
  }

  @override
  Future<bool> buy(ProOffer offer) => _try(() async {
    try {
      final result = await Purchases.purchase(
        PurchaseParams.package(_packages[offer.plan]!),
      );
      return _heard(result.customerInfo);
    } on PlatformException catch (error) {
      switch (PurchasesErrorHelper.getErrorCode(error)) {
        case PurchasesErrorCode.purchaseCancelledError:
          return false;
        case PurchasesErrorCode.paymentPendingError:
          throw const ProException(
            'Google is still waiting for your payment. Pro turns on by itself '
            'once it arrives.',
          );
        case PurchasesErrorCode.productAlreadyPurchasedError:
          throw const ProException(
            'You already bought this. Tap Restore purchase to turn it on.',
          );
        default:
          rethrow;
      }
    }
  });

  @override
  Future<bool> restore() =>
      _try(() async => _heard(await Purchases.restorePurchases()));

  static Future<T> _try<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on PlatformException {
      throw const ProException(
        'Google Play didn’t answer. Check your connection and try again.',
      );
    }
  }
}
