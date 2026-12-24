import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/app.dart';
import 'package:gym_pal/data/starter_program.dart';
import 'package:gym_pal/models/session.dart';
import 'package:gym_pal/screens/history_screen.dart';
import 'package:gym_pal/theme/gym_theme.dart';
import 'package:gym_pal/widgets/plate.dart';

void main() {
  test('a workout adds up its sets and length', () {
    final push = starterProgram.workouts.first;
    expect(push.setCount, 16);
    // 16 minutes of lifting plus 10 + 6 + 4.5 + 3 + 3 minutes of rest.
    expect(push.estimatedLength, const Duration(minutes: 42, seconds: 30));
  });

  testWidgets('the tabs switch between the three screens', (tester) async {
    await tester.pumpWidget(const GymPalApp());
    expect(find.text('5 exercises, 16 sets, about 40 minutes'), findsOneWidget);

    await tester.tap(find.text('Program'));
    await tester.pumpAndSettle();
    expect(find.text('Push pull legs'), findsOneWidget);
    expect(find.text('4 exercises, 14 sets'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.textContaining('its plate lands on that day'), findsOneWidget);
  });

  testWidgets('history marks trained days of the shown month only', (
    tester,
  ) async {
    Session push(DateTime start) => Session(
      workoutName: 'Push',
      color: PlateColor.red,
      start: start,
      length: const Duration(minutes: 54),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: gymTheme(),
        home: Scaffold(
          body: HistoryScreen(
            month: DateTime(2026, 12),
            sessions: [
              push(DateTime(2026, 12, 22, 18)),
              push(DateTime(2026, 11, 30, 18)),
            ],
          ),
        ),
      ),
    );
    expect(find.text('1 workout so far'), findsOneWidget);
    expect(find.text('Tu 22, 54 min'), findsOneWidget);
    // One in the calendar, one in the list.
    expect(find.byType(Plate), findsNWidgets(2));
  });

  for (final (name, size, scale) in [
    ('a small phone', const Size(320, 568), 1.0),
    ('large text', const Size(390, 844), 2.0),
    ('landscape', const Size(844, 390), 1.0),
  ]) {
    testWidgets('every tab fits on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(const GymPalApp());
      for (final tab in ['Program', 'History', 'Today']) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('tap targets and contrast meet the accessibility guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const GymPalApp());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
