import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/app.dart';
import 'package:gym_pal/data/account_controller.dart';
import 'package:gym_pal/data/cloud.dart';
import 'package:gym_pal/data/database.dart';
import 'package:gym_pal/data/pro_controller.dart';
import 'package:gym_pal/data/program_controller.dart';
import 'package:gym_pal/data/session_controller.dart';
import 'package:gym_pal/data/sync_store.dart';
import 'package:gym_pal/models/exercise.dart';
import 'package:gym_pal/theme/gym_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late ProgramController app;
  late SessionController sessions;
  late ProController pro;
  late FakeProStore store;
  late GymDatabase db;
  late Cloud cloud;

  setUp(() {
    store = FakeProStore();
    db = GymDatabase(NativeDatabase.memory());
    cloud = const NoCloud();
  });
  tearDown(() => db.close());

  Future<GymData> load() async {
    app = await ProgramController.load(FakeStore(), builtInExercises);
    sessions = await SessionController.load(
      FakeSessionStore(),
      FakeRestAlert(),
    );
    final account = await AccountController.load(
      cloud,
      SyncStore(db),
      app,
      sessions,
    );
    pro = ProController(store, account, sessions);
    addTearDown(account.dispose);
    addTearDown(pro.dispose);
    return (program: app, sessions: sessions, account: account, pro: pro);
  }

  Future<void> start(WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final data = await tester.runAsync(load);
    app.createStarterProgram();
    await tester.pumpWidget(GymPalApp(load: () async => data!));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Four sets of bench press and one of overhead press, [daysAgo].
  Future<void> workOut({int daysAgo = 0}) => withClock(
    Clock.fixed(DateTime.now().subtract(Duration(days: daysAgo))),
    () async {
      await sessions.start(app.program!.workouts.first);
      for (var i = 0; i < 4; i++) {
        sessions.logSet(80, 8);
      }
      sessions
        ..logSet(45, 8)
        ..finish();
      await sessions.saved;
    },
  );

  testWidgets('a second program needs Pro, and buying it goes on', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Program'));
    await tap(tester, find.text('Push pull legs'));
    await tap(tester, find.text('New program'));
    expect(find.text('One program is free'), findsOneWidget);
    await tap(tester, find.text('Not now'));
    expect(app.programs, hasLength(1));

    await tap(tester, find.text('Push pull legs'));
    await tap(tester, find.text('New program'));
    await tap(tester, find.text('See Gym Pal Pro'));
    expect(
      find.text(
        r'Free for 14 days, then $19.99 a year until you cancel in Google Play.',
      ),
      findsOneWidget,
    );
    await tap(tester, find.text('Monthly'));
    expect(find.text(r'Pay $2.99 a month'), findsOneWidget);
    await tap(tester, find.text('Forever'));
    expect(find.text(r'Pay $49.99 once'), findsOneWidget);
    await tap(tester, find.text('Yearly'));
    await tap(tester, find.text('Try 14 days free'));
    expect(pro.isPro, isTrue);
    expect(find.text('Create program'), findsOneWidget);
  });

  testWidgets('a fifth workout and an eighth own exercise need Pro', (
    tester,
  ) async {
    await start(tester);
    app.addWorkout('Arms', PlateColor.green);
    for (var i = 0; i < 7; i++) {
      app.createExercise('Mine $i', Muscle.chest, 'Other');
    }
    await tester.pumpAndSettle();
    await tap(tester, find.text('Program'));
    await tap(tester, find.text('Add workout'));
    expect(find.text('4 workouts are free'), findsOneWidget);
    await tap(tester, find.text('Not now'));
    await tap(tester, find.text('Push').last);
    await tap(tester, find.text('Add exercise'));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Create your own'));
    expect(find.text('7 of your own are free'), findsOneWidget);
  });

  testWidgets('when Pro ends, the other programs are kept but locked', (
    tester,
  ) async {
    store.set(on: true);
    await start(tester);
    app.createEmptyProgram(name: 'Holiday');
    store.set(on: false);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Program'));
    await tap(tester, find.text('Holiday'));
    await tap(tester, find.text('Push pull legs'));
    expect(find.text('One program is free'), findsOneWidget);
    expect(app.program!.name, 'Holiday');
    expect(app.programs, hasLength(2));
  });

  testWidgets('Pro is shown after the first workout only', (tester) async {
    await start(tester);
    Future<void> finish() async {
      await tester.runAsync(() => sessions.start(app.program!.workouts.first));
      for (var i = 0; i < 4; i++) {
        sessions.logSet(80, 8);
      }
      await tester.pumpAndSettle();
      await tap(tester, find.text('Resume'));
      await tap(tester, find.text('Skip rest'));
      await tap(tester, find.text('Finish'));
      await tap(tester, find.text('Finish workout'));
      await tap(tester, find.text('Done'));
    }

    await finish();
    expect(find.text('Next time on Push'), findsOneWidget);
    expect(find.text('82.5 kg'), findsOneWidget);
    await tap(tester, find.text('Not now'));
    await finish();
    expect(find.text('Next time on Push'), findsNothing);
  });

  testWidgets('without Pro the last sets are repeated', (tester) async {
    await start(tester);
    await tester.runAsync(() async {
      await workOut();
      await sessions.start(app.program!.workouts.first);
    });
    final bench = sessions.active!.exercises.first;
    expect(sessions.suggestion(bench), (kg: 80.0, reps: 8));
    expect(sessions.warmUp(bench), isNull);
    store.set(on: true);
    await tester.pumpAndSettle();
    expect(sessions.suggestion(bench).kg, 82.5);
    expect(sessions.warmUp(bench), isNotNull);
  });

  testWidgets('charts show three months without Pro', (tester) async {
    await start(tester);
    await tester.runAsync(() async {
      await workOut(daysAgo: 200);
      await workOut(daysAgo: 150);
      await workOut();
    });
    await tester.pumpAndSettle();
    await tap(tester, find.text('History'));
    await tap(tester, find.text('Exercises'));
    await tap(tester, find.text('Bench press'));
    await tap(tester, find.text('See all 3 workouts on the chart'));
    expect(find.text('3 months are free'), findsOneWidget);
    store.set(on: true);
    await tap(tester, find.text('Not now'));
    expect(find.text('See all 3 workouts on the chart'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    store.set(on: false);
    await tap(tester, find.text('Muscles'));
    for (var i = 0; i < 14; i++) {
      await tap(tester, find.byTooltip('Week before'));
      if (find.text('Not now').evaluate().isNotEmpty) break;
    }
    expect(find.text('3 months are free'), findsOneWidget);
  });

  testWidgets('a purchase can be restored and belongs to the account', (
    tester,
  ) async {
    cloud = FakeCloud(FakeServer());
    await start(tester);
    expect(store.accountId, isNull);
    await tap(tester, find.text('Continue with Google'));
    expect(store.accountId, isNotNull);
    await tap(tester, find.byTooltip('Account'));
    store.online = false;
    await tap(tester, find.text('Gym Pal Pro'));
    expect(find.text('Google Play didn’t answer.'), findsOneWidget);
    store.online = true;
    await tap(tester, find.text('Try again'));
    await tap(tester, find.text('Restore purchase'));
    expect(
      find.text('No purchase found for this Google account.'),
      findsOneWidget,
    );
    store.boughtBefore = true;
    await tap(tester, find.text('Restore purchase'));
    expect(find.text('You have Gym Pal Pro'), findsOneWidget);
  });

  test('nobody is limited before the store has answered', () async {
    final data = await load();
    expect(data.pro.limited, isFalse);
    await pumpEventQueue();
    expect(data.pro.limited, isTrue);
  });

  for (final (name, size, scale) in [
    ('a small phone', const Size(320, 568), 1.0),
    ('large text', const Size(390, 844), 2.0),
    ('landscape', const Size(844, 390), 1.0),
    ('a normal phone', const Size(390, 844), 1.0),
  ]) {
    testWidgets('the Pro screens fit on $name', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      Future<void> check() async {
        expect(tester.takeException(), isNull);
        if (name != 'a normal phone') return;
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await start(tester);
      await tester.runAsync(() => sessions.start(app.program!.workouts.first));
      for (var i = 0; i < 5; i++) {
        sessions.logSet(80, 8);
      }
      await tester.pumpAndSettle();
      await tap(tester, find.text('Resume'));
      await tap(tester, find.text('Skip rest'));
      await tap(tester, find.text('Finish'));
      await tap(tester, find.text('Finish workout'));
      await tap(tester, find.text('See next time'));
      await check();
      await tap(tester, find.text('See Gym Pal Pro'));
      await check();
      await tap(tester, find.byType(CloseButton));
      await tap(tester, find.text('Not now'));
      app.createEmptyProgram();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Program'));
      await tap(tester, find.text('My program'));
      await check();
      await tap(tester, find.text('New program'));
      await check();
      handle.dispose();
    });
  }
}
