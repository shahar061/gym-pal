import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/app.dart';
import 'package:gym_pal/data/program_controller.dart';
import 'package:gym_pal/models/session.dart';
import 'package:gym_pal/screens/history_screen.dart';
import 'package:gym_pal/theme/gym_theme.dart';
import 'package:gym_pal/widgets/form_sheet.dart';
import 'package:gym_pal/widgets/plate.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late ProgramController app;

  Future<void> start(WidgetTester tester, {bool starter = true}) async {
    app = await ProgramController.load(FakeStore(), builtInExercises);
    if (starter) app.createStarterProgram();
    await tester.pumpWidget(GymPalApp(load: () async => app));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  test('a workout adds up its sets and length', () async {
    app = await ProgramController.load(FakeStore(), builtInExercises);
    app.createStarterProgram();
    final push = app.program!.workouts.first;
    expect(push.setCount, 16);
    // 16 minutes of lifting plus 10 + 6 + 4.5 + 3 + 3 minutes of rest.
    expect(push.estimatedLength, const Duration(minutes: 42, seconds: 30));
  });

  testWidgets('a program can be built from scratch', (tester) async {
    await start(tester, starter: false);
    await tap(tester, find.text('Build your program'));
    await tap(tester, find.text('Start from scratch'));
    await tap(tester, find.text('Add workout'));
    await tester.enterText(find.byType(TextField), 'Push');
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(FilledButton, 'Add workout').last);

    // The new workout opens, ready for exercises.
    await tap(tester, find.text('Add exercise'));
    await tap(tester, find.text('Bench press'));
    await tester.enterText(find.byType(TextField), 'lateral');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Lateral raise'));
    await tap(tester, find.text('Add 2 exercises'));

    final push = app.program!.workouts.single;
    expect(
      [for (final e in push.exercises) e.exercise.name],
      ['Bench press', 'Lateral raise'],
    );
    expect(find.text('3 sets of 8 to 12, rest 1:30'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Today'));
    expect(find.textContaining('2 exercises, 6 sets'), findsOneWidget);
  });

  testWidgets('sets, reps and rest can be changed', (tester) async {
    await start(tester);
    await tap(tester, find.text('Program'));
    await tap(tester, find.text('Pull').last);
    // The first exercise, pull-ups at 6 to 10, starts open.
    await tap(tester, find.byTooltip('Sets: more'));
    await tap(tester, find.byTooltip('Rest: less'));
    for (var i = 0; i < 5; i++) {
      await tap(tester, find.byTooltip('Reps, at least: more'));
    }
    final pullUp = app.program!.workouts[1].exercises.first;
    expect(pullUp.sets, 4);
    expect(pullUp.rest, const Duration(seconds: 105));
    // The low end pushed the high end along.
    expect((pullUp.minReps, pullUp.maxReps), (11, 11));
  });

  testWidgets('removing an exercise and a workout can be undone', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Program'));
    await tap(tester, find.text('Push').last);
    await tap(tester, find.text('Remove exercise'));
    expect(app.program!.workouts.first.exercises, hasLength(4));
    await tap(tester, find.text('Undo'));
    expect(
      app.program!.workouts.first.exercises.first.exercise.name,
      'Bench press',
    );

    await tap(tester, find.byTooltip('Edit workout'));
    await tap(tester, find.text('Delete workout'));
    expect(app.program!.workouts, hasLength(2));
    await tap(tester, find.text('Undo'));
    expect(app.program!.workouts.first.name, 'Push');
  });

  testWidgets('dragging a slab changes the order', (tester) async {
    await start(tester);
    await tap(tester, find.text('Program'));
    final handle = find.byIcon(Icons.drag_handle_rounded).first;
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 16; i++) {
      await drag.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(
      [for (final w in app.program!.workouts) w.name],
      ['Pull', 'Push', 'Legs'],
    );
  });

  testWidgets('an exercise that is not in the pool can be created', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Program'));
    await tap(tester, find.text('Legs').last);
    await tap(tester, find.text('Add exercise'));
    await tester.enterText(find.byType(TextField), 'Zzz sled');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Create your own'));
    await tap(tester, find.widgetWithText(ChoicePill, 'Legs').last);
    await tap(tester, find.text('Create exercise'));
    await tap(tester, find.text('Add 1 exercise'));
    expect(app.program!.workouts.last.exercises.last.exercise.name, 'Zzz sled');
  });

  testWidgets('a program that fails to open can be retried', (tester) async {
    var tries = 0;
    await tester.pumpWidget(
      GymPalApp(
        load: () async {
          if (tries++ == 0) throw StateError('locked');
          return ProgramController.load(FakeStore(), builtInExercises);
        },
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Try again'));
    expect(find.text('Nothing to lift yet'), findsOneWidget);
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
    testWidgets('every screen fits on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await start(tester, starter: false);
      await tap(tester, find.text('Program'));
      await tap(tester, find.text('Start with push, pull, legs'));
      await tap(tester, find.text('History'));
      await tap(tester, find.text('Today'));
      await tap(tester, find.text('Program'));
      await tap(tester, find.byTooltip('Edit program'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Push').last);
      await tap(tester, find.byTooltip('Edit workout'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Add exercise'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('screens meet the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await start(tester);
    await check();
    await tap(tester, find.text('Program'));
    await check();
    await tap(tester, find.text('Push').last);
    await check();
    await tap(tester, find.text('Add exercise'));
    await check();
    handle.dispose();
  });
}
