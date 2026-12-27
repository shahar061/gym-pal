import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../data/pro_store.dart';
import '../pro_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/links.dart';
import '../widgets/plate.dart';

/// "Free for 14 days, then $19.99 a year until you cancel in Google Play."
String offerTerms(ProOffer offer) {
  final price = switch (offer.plan) {
    ProPlan.yearly => '${offer.price} a year',
    ProPlan.monthly => '${offer.price} a month',
    ProPlan.forever => null,
  };
  if (price == null) return 'You pay once. It’s not a subscription.';
  return offer.freeDays > 0
      ? 'Free for ${offer.freeDays} days, then $price until you cancel in '
            'Google Play.'
      : '$price until you cancel in Google Play.';
}

/// What Gym Pal Pro has and the ways to pay for it.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const PaywallScreen(),
    ),
  );

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  static const _benefits = [
    (PlateColor.red, 'The next weight to lift, worked out for you'),
    (PlateColor.blue, 'As many programs and workouts as you like'),
    (PlateColor.yellow, 'Warm-up sets for every barbell lift'),
    (PlateColor.green, 'Charts that go back to your first workout'),
  ];

  List<ProOffer>? _offers;
  ProOffer? _chosen;
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _message = null);
    try {
      final offers = await ProScope.of(context).offers();
      if (!mounted) return;
      setState(() {
        _offers = offers;
        _chosen = offers.firstOrNull;
        if (offers.isEmpty) {
          _message = 'Pro isn’t for sale here yet. Try again later.';
        }
      });
    } on ProException catch (error) {
      if (mounted) setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final offers = _offers ?? const [];
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(10, 8, 10, 0),
                        child: CloseButton(color: GymColors.ink),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Gym Pal Pro',
                                style: displayStyle(44),
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final (color, text) in _benefits)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                ),
                                child: Row(
                                  spacing: 14,
                                  children: [
                                    Plate(color: color, size: 40),
                                    Expanded(
                                      child: Text(
                                        text,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final offer in offers)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _OfferTile(
                              offer: offer,
                              chosen: offer == _chosen,
                              onTap: _busy
                                  ? null
                                  : () => setState(() => _chosen = offer),
                            ),
                          ),
                        if (_message case final message?)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 10),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        const SizedBox(height: 6),
                        _mainButton(),
                        if (_chosen case final chosen?) ...[
                          const SizedBox(height: 12),
                          Text(
                            offerTerms(chosen),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              color: GymColors.muted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            _small('Restore purchase', _busy ? null : _restore),
                            if (Config.termsUrl.isNotEmpty)
                              _small('Terms', () => openLink(Config.termsUrl)),
                            if (Config.privacyUrl.isNotEmpty)
                              _small(
                                'Privacy',
                                () => openLink(Config.privacyUrl),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _mainButton() {
    final chosen = _chosen;
    if (chosen == null) {
      return FilledButton(
        onPressed: _message == null ? null : _load,
        child: Text(_message == null ? 'One moment…' : 'Try again'),
      );
    }
    return FilledButton(
      onPressed: _busy ? null : () => _buy(chosen),
      child: Text(switch (chosen.plan) {
        _ when _busy => 'One moment…',
        _ when chosen.freeDays > 0 => 'Try ${chosen.freeDays} days free',
        ProPlan.yearly => 'Pay ${chosen.price} a year',
        ProPlan.monthly => 'Pay ${chosen.price} a month',
        ProPlan.forever => 'Pay ${chosen.price} once',
      }, textAlign: TextAlign.center),
    );
  }

  Widget _small(String label, VoidCallback? onTap) => TextButton(
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      minimumSize: const Size(48, 48),
    ),
    onPressed: onTap,
    child: Text(label, style: const TextStyle(fontSize: 15)),
  );

  Future<void> _buy(ProOffer offer) =>
      _run(() => ProScope.of(context).buy(offer), ifNot: null);

  Future<void> _restore() => _run(
    ProScope.of(context).restore,
    ifNot: 'No purchase found for this Google account.',
  );

  Future<void> _run(
    Future<bool> Function() run, {
    required String? ifNot,
  }) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String? message;
    try {
      if (await run()) {
        if (!mounted) return;
        navigator.pop();
        messenger.showSnackBar(
          const SnackBar(content: Text('Gym Pal Pro is on')),
        );
        return;
      }
      message = ifNot;
    } on ProException catch (error) {
      message = error.message;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({
    required this.offer,
    required this.chosen,
    required this.onTap,
  });

  final ProOffer offer;
  final bool chosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ink = chosen ? PlateColor.red.onFill : GymColors.ink;
    final note = switch (offer.plan) {
      _ when offer.freeDays > 0 => 'First ${offer.freeDays} days free',
      ProPlan.forever => 'Pay once',
      _ => null,
    };
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: chosen,
        child: Material(
          color: chosen ? PlateColor.red.fill : GymColors.white,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          switch (offer.plan) {
                            ProPlan.yearly => 'Yearly',
                            ProPlan.monthly => 'Monthly',
                            ProPlan.forever => 'Forever',
                          },
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                        if (note != null)
                          Text(
                            note,
                            style: TextStyle(
                              fontSize: 15,
                              color: chosen ? ink : GymColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        offer.price,
                        style: displayStyle(24, color: ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
