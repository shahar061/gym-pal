import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/data/starter_program.dart';
import 'package:gym_pal/theme/gym_theme.dart';
import 'package:gym_pal/widgets/lifter.dart';
import 'package:gym_pal/widgets/lifter_motions.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  final byId = {for (final e in builtInExercises) e.id: e};

  test('the usual gym lifts have an animation', () {
    final starter = {
      for (final w in starterProgram(byId).workouts)
        for (final e in w.exercises) e.exercise.id,
    };
    expect(motions.keys, containsAll(starter));
    // They come first in the list.
    final ids = [for (final e in builtInExercises) e.id];
    expect(motions.keys, containsAll(ids.take(67)));
    expect(ids, containsAll(motions.keys));
  });

  for (final MapEntry(key: id, value: motion) in motions.entries) {
    test('$id moves smoothly and stays above the floor', () {
      var before = motion.body(0);
      // Moves with steps, such as a muscle-up, are quicker.
      final quick = motion.steps.isNotEmpty;
      // Two frames at a time.
      final ticks = motion.duration.inMilliseconds ~/ 34;
      for (var i = 0; i <= ticks; i++) {
        final body = motion.body(motion.at(i / ticks).reach);
        for (var side = 0; side < 2; side++) {
          for (final (now, last) in [
            (body.arms[side], before.arms[side]),
            (body.legs[side], before.legs[side]),
          ]) {
            // No joint jumps, which it would if a direction flipped.
            expect(
              (now.joint - last.joint).length,
              lessThan(quick ? .08 : .05),
            );
            // The feet go furthest, in a hanging leg raise.
            expect((now.tip - last.tip).length, lessThan(quick ? .08 : .06));
            expect(now.joint.y, greaterThan(.04));
            expect((now.joint - now.root).length, closeTo(now.upper, .001));
            expect((now.tip - now.joint).length, closeTo(now.lower, .001));
          }
        }
        before = body;
      }
    });
  }

  Future<void> show(WidgetTester tester, {bool still = false}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: gymTheme(),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: still),
            child: Scaffold(
              body: LifterCard(
                motion: motions['Barbell_Squat']!,
                exercise: byId['Barbell_Squat']!,
                color: GymColors.yellow,
              ),
            ),
          ),
        ),
      );

  testWidgets('it plays, pauses and says what to do', (tester) async {
    await show(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Lower'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('Stand up'), findsOneWidget);

    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    expect(find.byTooltip('Pause'), findsOneWidget);
  });

  testWidgets('it waits for play when the phone asks for less motion', (
    tester,
  ) async {
    await show(tester, still: true);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsOneWidget);
  });

  testWidgets('dragging turns it, all the way around', (tester) async {
    await show(tester, still: true);
    double yaw() => tester.widget<Slider>(find.byType(Slider)).value;
    final before = yaw();
    await tester.drag(
      find.bySemanticsLabel(RegExp('How to')),
      const Offset(100, 0),
    );
    await tester.pump();
    expect(yaw(), greaterThan(before));
    for (var i = 0; i < 4; i++) {
      await tester.drag(
        find.bySemanticsLabel(RegExp('How to')),
        const Offset(300, 0),
      );
      await tester.pump();
      expect(yaw(), inInclusiveRange(-180, 180));
    }
  });
}
