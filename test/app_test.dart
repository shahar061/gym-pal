import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/app.dart';
import 'package:drift/native.dart';
import 'package:gym_pal/data/account_controller.dart';
import 'package:gym_pal/data/cloud.dart';
import 'package:gym_pal/data/database.dart';
import 'package:gym_pal/data/pro_controller.dart';
import 'package:gym_pal/data/pro_store.dart';
import 'package:gym_pal/data/program_controller.dart';
import 'package:gym_pal/data/session_controller.dart';
import 'package:gym_pal/data/sync_store.dart';
import 'package:gym_pal/models/session.dart';
import 'package:gym_pal/screens/history_screen.dart';
import 'package:gym_pal/theme/gym_theme.dart';
import 'package:gym_pal/widgets/form_sheet.dart';
import 'package:gym_pal/widgets/plate.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late ProgramController app;
  late SessionController sessions;
  late FakeSessionStore sessionStore;
  late FakeRestAlert alert;
  late GymDatabase db;
  late Cloud cloud;

  setUp(() {
    sessionStore = FakeSessionStore();
    alert = FakeRestAlert();
    db = GymDatabase(NativeDatabase.memory());
    cloud = const NoCloud();
  });
  tearDown(() => db.close());

  Future<GymData> load() async {
    app = await ProgramController.load(FakeStore(), builtInExercises);
    sessions = await SessionController.load(sessionStore, alert);
    final account = await AccountController.load(
      cloud,
      SyncStore(db),
      app,
      sessions,
    );
    addTearDown(account.dispose);
    final pro = ProController(const NoProStore(), account, sessions);
    addTearDown(pro.dispose);
    return (program: app, sessions: sessions, account: account, pro: pro);
  }

  Future<void> start(WidgetTester tester, {bool starter = true}) async {
    // An exercise animation never settles.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final data = await tester.runAsync(load);
    if (starter) app.createStarterProgram();
    await tester.pumpWidget(GymPalApp(load: () async => data!));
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

  testWidgets('another program can be made and switched back from', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Program'));
    await tap(tester, find.text('Push pull legs'));
    expect(find.text('3 workouts, in use'), findsOneWidget);
    await tap(tester, find.text('New program'));
    await tester.enterText(find.byType(TextField), 'Holiday');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Create program'));
    expect(app.program!.name, 'Holiday');

    await tap(tester, find.text('Holiday'));
    expect(find.text('3 workouts, never done'), findsOneWidget);
    await tap(tester, find.text('Push pull legs'));
    expect(app.program!.name, 'Push pull legs');
    await tap(tester, find.text('Today'));
    expect(find.bySemanticsLabel('Start Push'), findsOneWidget);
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
          return load();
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
    SessionSummary push(DateTime start) => SessionSummary(
      id: '$start',
      workoutId: 'push',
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
            today: DateTime(2026, 12, 24),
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

    await tap(tester, find.byTooltip('Month before'));
    expect(find.text('November'), findsOneWidget);
    expect(find.text('1 workout'), findsOneWidget);
    expect(find.text('Mo 30, 54 min'), findsOneWidget);
    await tap(tester, find.byTooltip('Month before'));
    // Nothing is older than November.
    expect(find.text('November'), findsOneWidget);
    await tap(tester, find.byTooltip('Month after'));
    expect(find.text('December'), findsOneWidget);
  });

  /// Bench press twice, with a slip in the second workout: 825 for 82.5 kg.
  Future<void> doTwoWorkouts(WidgetTester tester) async {
    for (final kg in [80.0, 825.0]) {
      await sessions.start(app.program!.workouts.first);
      sessions.logSet(kg, 8);
      sessions.finish();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('a slip in a past workout can be corrected', (tester) async {
    await start(tester);
    await doTwoWorkouts(tester);
    await tap(tester, find.text('History'));
    await tap(tester, find.text('Exercises'));
    expect(find.text('825 kg × 8'), findsOneWidget);
    await tap(tester, find.text('Bench press'));
    expect(find.text('Best set'), findsOneWidget);
    await tap(tester, find.text('825 kg × 8').last);
    await tap(tester, find.widgetWithText(TextButton, '825 kg × 8'));
    await tester.enterText(find.byKey(const ValueKey('kg')), '82.5');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save set'));
    expect(find.text('82.5 kg × 8'), findsOneWidget);

    // The screens below follow.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('82.5 kg × 8'), findsNWidgets(2));
    expect(find.text('80 kg × 8'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('82.5 kg × 8'), findsOneWidget);
  });

  testWidgets('a past workout can be deleted and brought back', (tester) async {
    await start(tester);
    await doTwoWorkouts(tester);
    await tap(tester, find.text('History'));
    await tap(tester, find.text('Push').first);
    expect(find.text('Skipped'), findsWidgets);
    await tap(tester, find.byTooltip('Delete workout'));
    expect(find.text('1 workout so far'), findsOneWidget);
    expect(sessionStore.sessions, hasLength(1));
    await tap(tester, find.text('Undo'));
    expect(find.text('2 workouts so far'), findsOneWidget);
    expect(sessionStore.sessions, hasLength(2));
  });

  testWidgets('history shows the muscles of each week', (tester) async {
    Future<void> doWorkout(int index, DateTime at) =>
        withClock(Clock.fixed(at), () async {
          await sessions.start(app.program!.workouts[index]);
          for (var e = sessions.active!.current; e != null;) {
            sessions.logSet(20, 8);
            e = sessions.active!.current;
          }
          sessions.finish();
        });
    await start(tester);
    final now = clock.now();
    final lastWeek = DateTime(now.year, now.month, now.day - 7, 12);
    await doWorkout(0, lastWeek);
    await doWorkout(2, lastWeek.add(const Duration(hours: 2)));
    await tester.pumpAndSettle();
    await tap(tester, find.text('History'));
    await tap(tester, find.text('Muscles'));
    expect(find.text('This week'), findsOneWidget);
    expect(find.textContaining('light up here'), findsOneWidget);

    await tap(tester, find.byTooltip('Week before'));
    expect(find.text('Last week'), findsOneWidget);
    expect(find.textContaining('2 workouts'), findsOneWidget);
    expect(
      find.text('Traps, upper back, lats, biceps, forearms and abs'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Hamstrings'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Quads'), findsOneWidget);
    expect(find.text('8 sets'), findsOneWidget);
    // It only helped, so it has no sets of its own.
    expect(find.text('Glutes'), findsNothing);
    await tester.scrollUntilVisible(
      find.byTooltip('Week after'),
      -100,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.byTooltip('Week after'));
    expect(find.text('This week'), findsOneWidget);
  });

  testWidgets('an exercise shows its muscles before it was ever done', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Program'));
    await tap(tester, find.text('Push').last);
    await tap(tester, find.text('Add exercise'));
    await tap(tester, find.byTooltip('About Bench press'));
    expect(find.textContaining('Shoulders and triceps'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Trains chest, helped by shoulders and triceps'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    // Looking didn't pick it.
    expect(find.text('Pick exercises to add'), findsOneWidget);
  });

  testWidgets('a set is logged, rested from and finished', (tester) async {
    await start(tester);
    await tap(tester, find.text('Start'));
    expect(find.text('Set 1 of 4'), findsOneWidget);
    expect(find.text('Empty bar'), findsOneWidget);
    await tap(tester, find.byTooltip('kg: more'));
    await tap(tester, find.byTooltip('reps: less'));
    expect(find.text('Load each side'), findsOneWidget);
    await tap(tester, find.text('Log set'));
    final logged = sessions.active!.exercises.first.logged.single;
    expect((logged.kg, logged.reps), (22.5, 7));

    // Resting, with an alert set for the end.
    expect(find.bySemanticsLabel('2:30 left'), findsOneWidget);
    expect(alert.at, sessions.active!.rest!.end);
    expect(alert.next, 'Bench press, 22.5 kg for 7 reps');
    await tap(tester, find.text('+15'));
    expect(alert.at, sessions.active!.rest!.end);
    await tester.pump(const Duration(seconds: 100));
    await tester.pump(const Duration(seconds: 100));
    expect(find.text('Set 2 of 4'), findsOneWidget);
    // Not cancelled: it is what tells you.
    expect(alert.at, isNotNull);

    await tap(tester, find.text('22.5 × 7'));
    await tester.enterText(find.byKey(const ValueKey('kg')), '60,5');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save set'));
    expect(find.text('60.5 × 7'), findsOneWidget);
    expect(find.text('Closest you can load: 60 kg'), findsOneWidget);

    await tap(tester, find.text('Finish'));
    await tap(tester, find.text('Finish workout'));
    expect(find.text('Push, done'), findsOneWidget);
    expect(find.text('60.5 kg × 7'), findsOneWidget);
    expect(alert.at, isNull);
    await tap(tester, find.text('Done'));

    // Today moved on, and history has the workout.
    expect(find.bySemanticsLabel('Start Pull'), findsOneWidget);
    await tap(tester, find.text('History'));
    expect(find.text('1 workout so far'), findsOneWidget);
  });

  testWidgets('the next weight is suggested and explained', (tester) async {
    await start(tester);
    final push = app.program!.workouts.first;
    await tester.runAsync(() async {
      await sessions.start(push);
      for (var i = 0; i < 4; i++) {
        sessions.logSet(80, 8);
      }
      sessions.finish();
      await sessions.saved;
      await sessions.start(push);
    });
    await tester.pumpAndSettle();
    await tap(tester, find.text('Resume'));
    await tap(tester, find.text('Skip warm-up'));
    await tap(tester, find.text('2.5 kg more than last time'));
    expect(find.text('Why 82.5 kg?'), findsOneWidget);
    await tap(tester, find.text('Stay at 80 kg'));
    expect(find.text('Suggested: 82.5 kg'), findsOneWidget);
    await tap(tester, find.text('Suggested: 82.5 kg'));
    await tap(tester, find.text('Use 82.5 kg'));
    await tap(tester, find.text('Log set'));
    final set = sessions.active!.exercises.first.logged.single;
    expect((set.kg, set.reps), (82.5, 6));

    await tap(tester, find.text('Skip rest'));
    expect(find.text('2.5 kg more than last time'), findsNothing);
    await tap(tester, find.text('Finish'));
    await tap(tester, find.text('Finish workout'));
    await tap(tester, find.text('See next time'));
    expect(find.text('Today 82.5 kg × 6'), findsOneWidget);
    expect(find.text('Same, aim for 7'), findsOneWidget);
    await tap(tester, find.text('Done'));
    expect(find.bySemanticsLabel('Start Pull'), findsOneWidget);
  });

  testWidgets('warm-up sets come first and are not logged', (tester) async {
    await start(tester);
    final push = app.program!.workouts.first;
    await tester.runAsync(() async {
      await sessions.start(push);
      sessions
        ..logSet(80, 8)
        ..finish();
      await sessions.saved;
      await sessions.start(push);
    });
    await tester.pumpAndSettle();
    await tap(tester, find.text('Resume'));
    expect(find.text('Warm-up 1 of 3'), findsOneWidget);
    expect(find.text('Then 4 sets at 80 kg'), findsOneWidget);
    expect(find.text('40 kg × 5'), findsOneWidget);
    await tap(tester, find.text('Done'));
    expect(find.text('Warm-up 2 of 3'), findsOneWidget);
    await tap(tester, find.text('Done'));
    await tap(tester, find.text('Done'));
    expect(find.text('Set 1 of 4'), findsOneWidget);
    expect(sessions.active!.loggedCount, 0);
    await tap(tester, find.text('Log set'));
    await tap(tester, find.text('Skip rest'));
    expect(find.text('Set 2 of 4'), findsOneWidget);
  });

  testWidgets('a workout goes on where it was when the app was closed', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Start'));
    await tap(tester, find.text('Log set'));
    await tester.pumpWidget(const SizedBox());
    await start(tester);
    expect(find.text('Skip rest'), findsOneWidget);
    await tap(tester, find.text('Skip rest'));
    expect(find.text('Set 2 of 4'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 of 16 sets logged'), findsOneWidget);
    await tap(tester, find.text('Resume'));
    expect(find.text('Set 2 of 4'), findsOneWidget);
  });

  testWidgets('a discarded workout can be brought back', (tester) async {
    await start(tester);
    await tap(tester, find.text('Start'));
    await tap(tester, find.text('Log set'));
    await tap(tester, find.text('Skip rest'));
    await tap(tester, find.text('Finish'));
    await tap(tester, find.text('Discard workout'));
    expect(sessions.active, isNull);
    expect(sessionStore.sessions, isEmpty);
    await tap(tester, find.text('Undo'));
    expect(sessions.active!.loggedCount, 1);
    expect(sessionStore.sessions, hasLength(1));
  });

  testWidgets('signing in, seeing the account and signing out', (tester) async {
    cloud = FakeCloud(FakeServer())..online = false;
    await start(tester);
    await tap(tester, find.text('Continue with Google'));
    expect(find.text('Offline'), findsOneWidget);
    (cloud as FakeCloud).online = true;
    await tap(tester, find.text('Continue with Google'));
    expect(find.text('Start'), findsOneWidget);
    await tap(tester, find.byTooltip('Account'));
    expect(find.text('ann@example.com'), findsOneWidget);
    expect(find.text('Everything is backed up'), findsOneWidget);
    await tap(tester, find.text('Sign out'));
    expect(
      find.textContaining('Your account keeps everything'),
      findsOneWidget,
    );
    await tap(tester, find.text('Cancel'));
    await tap(tester, find.text('Sign out'));
    await tap(tester, find.widgetWithText(TextButton, 'Sign out'));
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('the app works without signing in', (tester) async {
    cloud = FakeCloud(FakeServer());
    await start(tester);
    await tap(tester, find.text('Not now'));
    await tap(tester, find.byTooltip('Account'));
    expect(find.textContaining('only on this phone'), findsOneWidget);
    await tap(tester, find.text('Continue with Google'));
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('another workout can be done today', (tester) async {
    await start(tester);
    await tap(tester, find.text('Legs').first);
    expect(find.bySemanticsLabel('Start Legs'), findsOneWidget);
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
      cloud = FakeCloud(FakeServer());
      await start(tester, starter: false);
      await tap(tester, find.text('Continue with Google'));
      await tap(tester, find.byTooltip('Account'));
      await tap(tester, find.text('Delete account'));
      await tap(tester, find.text('Cancel'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Program'));
      await tap(tester, find.text('Start with push, pull, legs'));
      await tap(tester, find.text('History'));
      await tap(tester, find.text('Today'));
      await tap(tester, find.text('Program'));
      await tap(tester, find.byTooltip('Edit program'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Push pull legs'));
      await tap(tester, find.text('New program'));
      await tap(tester, find.text('Start with push, pull, legs'));
      await tap(tester, find.text('Push').last);
      await tap(tester, find.byTooltip('Edit workout'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Add exercise'));
      await tap(tester, find.byTooltip('About Bench press'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tap(tester, find.text('Today'));
      await tap(tester, find.text('Start'));
      alert.allowed = false;
      await tap(tester, find.text('Log set'));
      expect(find.text('Alert me when rest is over'), findsOneWidget);
      await tap(tester, find.text('Skip rest'));
      await tap(tester, find.text('Finish'));
      await tap(tester, find.text('Keep going'));
      // The longest name, without a barbell.
      sessions.select(sessions.active!.exercises[2].id);
      await tester.pumpAndSettle();
      while (sessions.active!.current != null) {
        sessions.logSet(102.25, 12);
      }
      await tester.pumpAndSettle();
      await tap(tester, find.text('See your workout'));
      await tap(tester, find.text('See next time'));
      await tap(tester, find.text('Done'));
      // Again, with a suggestion this time.
      await tap(tester, find.text('Today'));
      sessions.choose(app.program!.workouts.first.id);
      await tester.pumpAndSettle();
      await tap(tester, find.text('Start'));
      sessions.select(sessions.active!.exercises[1].id);
      await tester.pumpAndSettle();
      expect(find.text('Warm-up 1 of 3'), findsOneWidget);
      await tap(tester, find.text('Done'));
      await tap(tester, find.text('Skip warm-up'));
      await tap(tester, find.textContaining('than last time'));
      await tap(tester, find.textContaining('Stay at'));
      await tap(tester, find.text('Finish'));
      await tap(tester, find.text('Discard workout'));
      // Until the message about it is gone.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tap(tester, find.text('History'));
      await tap(tester, find.text('Push').last);
      await tap(tester, find.text('Bench press'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Exercises'));
      await tap(tester, find.text('Muscles'));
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

    cloud = FakeCloud(FakeServer());
    await start(tester);
    await check();
    await tap(tester, find.text('Continue with Google'));
    await check();
    await tap(tester, find.byTooltip('Account'));
    await check();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Program'));
    await check();
    await tap(tester, find.text('Push pull legs'));
    await check();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Push').last);
    await check();
    await tap(tester, find.text('Add exercise'));
    await check();
    await tap(tester, find.byTooltip('About Bench press'));
    await check();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Today'));
    alert.allowed = false;
    await tap(tester, find.text('Start'));
    await check();
    await tap(tester, find.text('Log set'));
    await check();
    await tap(tester, find.text('Skip rest'));
    await check();
    final first = sessions.active!.exercises.first.id;
    sessions
      ..select(sessions.active!.exercises[1].id)
      ..logSet(60, 8)
      ..skipRest()
      ..select(first);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Finish'));
    await check();
    await tap(tester, find.text('Finish workout'));
    await check();
    await tap(tester, find.text('See next time'));
    await check();
    await tap(tester, find.text('Done'));
    sessions.choose(app.program!.workouts.first.id);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Start'));
    await check();
    sessions.select(sessions.active!.exercises[1].id);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Done'));
    await check();
    sessions.select(sessions.active!.exercises.first.id);
    await tester.pumpAndSettle();
    await tap(tester, find.textContaining('Same weight'));
    await check();
    await tap(tester, find.text('Got it'));
    await tap(tester, find.text('Finish'));
    await tap(tester, find.text('Discard workout'));
    // Until the message about it is gone.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap(tester, find.text('History'));
    await check();
    await tap(tester, find.text('Muscles'));
    await check();
    await tap(tester, find.text('Exercises'));
    await check();
    await tap(tester, find.text('Bench press'));
    await check();
    await tap(tester, find.text('Best set'));
    await check();
    handle.dispose();
  });
}
