import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../data/pro_controller.dart';
import '../data/pro_store.dart';
import '../data/session_controller.dart';
import '../models/next_weight.dart';
import '../models/session.dart';
import '../pro_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/plate.dart';
import 'paywall_screen.dart';

/// The next weight of one exercise from the workout just finished, and a
/// glimpse of the others that Pro works out.
class ProPreviewScreen extends StatefulWidget {
  const ProPreviewScreen({super.key, required this.finished});

  final FinishedWorkout finished;

  @override
  State<ProPreviewScreen> createState() => _ProPreviewScreenState();
}

class _ProPreviewScreenState extends State<ProPreviewScreen> {
  ProOffer? _offer;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _load(ProScope.of(context));
  }

  Future<void> _load(ProController pro) async {
    try {
      final offer = (await pro.offers()).firstOrNull;
      if (mounted) setState(() => _offer = offer);
    } on ProException catch (_) {
      // The paywall says so. Here the price is only left out.
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.finished.session;
    final all = [
      for (final e in session.exercises)
        if (e.logged.isNotEmpty) (exercise: e, next: widget.finished.next(e)),
    ];
    final shown =
        all.where((e) => e.next?.step == NextStep.more).firstOrNull ??
        all.where((e) => e.next != null).firstOrNull ??
        all.first;
    final others = [
      for (final e in all)
        if (e != shown) e,
    ];
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Next time on ${session.workoutName}',
                      style: displayStyle(
                        session.workoutName.length > 10 ? 32 : 40,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(_why(shown.next), style: text.bodyLarge),
                    const SizedBox(height: 14),
                    _row(shown.exercise, shown.next, session.color),
                    if (others.isNotEmpty)
                      ExcludeSemantics(
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                          child: Column(
                            children: [
                              for (final e in others.take(3))
                                _row(e.exercise, e.next, session.color),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: GymColors.white,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            const Text(
                              'Pro does this for every lift',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              switch (_offer) {
                                null => 'It adds warm-up sets too.',
                                final offer => offerTerms(offer),
                              },
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.4,
                                color: GymColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: _seePro,
                    child: const Text('See Gym Pal Pro'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Not now'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _seePro() async {
    await PaywallScreen.open(context);
    if (mounted && !ProScope.of(context).limited) Navigator.of(context).pop();
  }

  static String _why(NextWeight? next) => switch (next?.step) {
    NextStep.more =>
      'You did every rep you planned today, so it’s time to add weight.',
    NextStep.less =>
      'That was too heavy twice in a row, so go a little lighter.',
    NextStep.same => 'Keep the weight and aim for ${next!.reps} on every set.',
    null => 'Do the same sets again and build up from there.',
  };

  Widget _row(SessionExercise e, NextWeight? next, PlateColor color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      spacing: 14,
      children: [
        Plate(color: color, size: 44),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                e.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Today ${shortSetText(LoggedSet.best(e.logged)!)}',
                style: const TextStyle(fontSize: 16, color: GymColors.muted),
              ),
            ],
          ),
        ),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(switch (next) {
                null => 'Same',
                NextWeight(kg: 0) => count(next.reps, 'rep'),
                _ => '${kgText(next.kg)} kg',
              }, style: displayStyle(20)),
            ),
          ),
        ),
      ],
    ),
  );
}
