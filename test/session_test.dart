import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/data/cloud.dart';
import 'package:gym_pal/data/database.dart';
import 'package:gym_pal/data/program_controller.dart';
import 'package:gym_pal/data/program_store.dart';
import 'package:gym_pal/data/session_controller.dart';
import 'package:gym_pal/data/session_store.dart';
import 'package:gym_pal/data/sync_store.dart';
import 'package:gym_pal/models/plates.dart';
import 'package:gym_pal/models/program.dart';
import 'package:gym_pal/models/session.dart';

import 'fakes.dart';
import 'generated_migrations/schema.dart';

/// Everything about a workout that must survive the app closing.
String describe(Session s) => [
  '${s.workoutName} ${s.color.name} ${s.start} at ${s.current?.name}',
  'rest ${s.rest?.end} ${s.rest?.total}',
  for (final e in s.exercises)
    '${e.name} ${e.equipment} ${e.sets}x${e.minReps}-${e.maxReps} ${e.rest}: '
        '${[for (final l in e.logged) '${l.kg}x${l.reps} ${l.at}']}',
].join('\n');

void main() {
  late GymDatabase db;
  late FakeRestAlert alert;
  late Program program;
  late DateTime now;

  setUp(() async {
    db = GymDatabase(NativeDatabase.memory());
    alert = FakeRestAlert();
    now = DateTime(2026, 12, 24, 18);
    final programs = await ProgramController.load(
      FakeStore(),
      builtInExercises,
    );
    programs.createStarterProgram();
    program = programs.program!;
  });
  tearDown(() async {
    // Let the last changes be written first.
    await pumpEventQueue();
    await db.close();
  });

  Future<SessionController> open() =>
      SessionController.load(DatabaseSessionStore(db), alert);

  /// Runs with a clock that only moves when [now] is changed.
  void at(String name, Future<void> Function() body) =>
      test(name, () => withClock(Clock(() => now), body));

  at('a workout survives the app closing at any moment', () async {
    final app = await open();
    await app.start(program.workouts.first);
    app.logSet(80, 8);
    now = now.add(const Duration(minutes: 3));
    app.logSet(82.5, 6);
    app.adjustRest(const Duration(seconds: 15));
    await app.saved;

    final reopened = await open();
    expect(describe(reopened.active!), describe(app.active!));
    expect(reopened.active!.rest!.total, const Duration(seconds: 165));

    // And again after going on.
    reopened.skipRest();
    reopened.logSet(82.5, 5);
    await reopened.saved;
    expect(describe((await open()).active!), describe(reopened.active!));
  });

  at('a finished workout gives the next one its numbers', () async {
    final app = await open();
    final push = program.workouts.first;
    await app.start(push);
    expect(app.suggestion(app.active!.current!), (kg: 20.0, reps: 8));
    app.logSet(80, 8);
    app.logSet(80, 7);
    now = now.add(const Duration(minutes: 20));
    app.finish();
    await app.saved;

    final later = await open();
    expect(later.active, isNull);
    expect(later.history.single.length, const Duration(minutes: 20));
    now = now.add(const Duration(days: 2));
    await later.start(push);
    final bench = later.active!.current!;
    expect(later.suggestion(bench), (kg: 80.0, reps: 8));
    later.logSet(82.5, 8);
    // Past last time's second set, its last one is shown.
    expect(later.lastTimeSet(later.active!.current!)!.reps, 7);
    expect(later.suggestion(later.active!.current!).kg, 82.5);
    final done = later.finish();
    expect(
      done.progress(done.session.exercises.first),
      '2.5 kg more than last time',
    );
  });

  at('the weight follows the last two workouts', () async {
    final app = await open();
    final push = program.workouts.first;
    Future<void> bench(List<(double, int)> sets) async {
      await app.start(push);
      for (final (kg, reps) in sets) {
        app.logSet(kg, reps);
      }
      app.finish();
      await app.saved;
      now = now.add(const Duration(days: 3));
    }

    await bench([(80, 8), (80, 8), (80, 8), (80, 8)]);
    await app.start(push);
    var current = app.active!.current!;
    expect(app.suggestion(current), (kg: 82.5, reps: 6));
    app.followNext(current, false);
    expect(app.suggestion(current), (kg: 80.0, reps: 8));
    app.followNext(current, true);
    app.discard();

    await bench([(82.5, 5), (82.5, 5)]);
    await bench([(82.5, 6), (82.5, 5)]);
    await app.start(push);
    current = app.active!.current!;
    // Read back from storage, both times are there.
    await app.saved;
    expect((await open()).suggestion(current), (kg: 72.5, reps: 6));
    // The second set goes on from the first.
    app.logSet(75, 7);
    expect(app.suggestion(app.active!.current!), (kg: 75.0, reps: 7));
  });

  at('best sets and progress come from every finished workout', () async {
    final app = await open();
    final push = program.workouts.first;
    for (final sets in [
      [(80.0, 8), (80.0, 7)],
      [(85.0, 5), (85.0, 4)],
      [(85.0, 5), (80.0, 9)],
    ]) {
      await app.start(push);
      for (final (kg, reps) in sets) {
        app.logSet(kg, reps);
      }
      app.finish();
      now = now.add(const Duration(days: 3));
    }
    // One going on doesn't count yet.
    await app.start(push);
    app.logSet(200, 1);

    final bench = (await app.exercises()).single;
    expect(bench.name, 'Bench press');
    expect(
      [for (final log in bench.logs) '${log.best.kg} ${log.best.reps}'],
      ['85.0 5', '85.0 5', '80.0 8'],
    );
    // The first of two equal ones, on the second day.
    expect(bench.best.start, DateTime(2026, 12, 27, 18));
    expect(bench.logs.last.sets, hasLength(2));
  });

  at('correcting a finished workout changes the next numbers', () async {
    final app = await open();
    final push = program.workouts.first;
    await app.start(push);
    app.logSet(800, 8);
    final slip = app.finish().session;
    await app.saved;
    now = now.add(const Duration(days: 2));
    await app.start(push);
    expect(app.suggestion(app.active!.current!).kg, 800);

    final bench = slip.exercises.first;
    app.updateFinished(
      slip.copyWith(
        exercises: [
          bench.withLogged([
            LoggedSet(kg: 80, reps: 8, at: bench.logged.single.at),
          ]),
          ...slip.exercises.skip(1),
        ],
      ),
    );
    await pumpEventQueue();
    expect(app.suggestion(app.active!.current!).kg, 80);
    expect((await open()).history, hasLength(1));

    app.deleteFinished(slip.id);
    await pumpEventQueue();
    expect(await app.finished(slip.id), isNull);
    expect(app.lastTimeSet(app.active!.current!), isNull);
    expect((await open()).history, isEmpty);
  });

  at('history outlives the program', () async {
    final programs = await ProgramController.load(
      DatabaseProgramStore(db),
      builtInExercises,
    );
    programs.createStarterProgram();
    final app = await open();
    await app.start(programs.program!.workouts.first);
    app.logSet(80, 8);
    app.finish();
    programs.deleteProgram();
    await Future.wait([app.saved, programs.saved]);
    expect((await open()).history.single.workoutName, 'Push');
  });

  at('sets move on to the exercises that are not done', () async {
    final app = await open();
    await app.start(program.workouts.first);
    final all = app.active!.exercises;
    // The rack is busy: start with the second exercise.
    app.select(all[1].id);
    for (var i = 0; i < all[1].sets; i++) {
      app.logSet(50, 8);
    }
    expect(app.active!.currentId, all[2].id);
    app.select(all.last.id);
    for (var i = 0; i < all.last.sets; i++) {
      app.logSet(30, 12);
    }
    expect(app.active!.currentId, all.first.id);
    while (app.active!.current != null) {
      app.logSet(20, 8);
    }
    expect(app.active!.allDone, isTrue);
    expect(app.active!.rest, isNull);

    app.deleteSet(all[2].id, 0);
    expect(app.active!.currentId, all[2].id);
  });

  at('rest follows the clock and keeps its alert right', () async {
    final app = await open();
    await app.start(program.workouts.first);
    app.logSet(80, 8);
    final end = now.add(const Duration(seconds: 150));
    await app.saved;
    expect(alert.at, end);
    app.adjustRest(const Duration(seconds: -15));
    await app.saved;
    expect(alert.at, end.subtract(const Duration(seconds: 15)));
    app.editSet(app.active!.exercises.first.id, 0, 85, 8);
    await app.saved;
    expect(alert.next, 'Bench press, 85 kg for 8 reps');

    now = now.add(const Duration(seconds: 130));
    app.adjustRest(const Duration(seconds: -15));
    await app.saved;
    expect(app.active!.rest, isNull);
    expect(alert.at, isNull);
  });

  at('a workout left open ends at its last set', () async {
    final app = await open();
    await app.start(program.workouts.first);
    now = now.add(const Duration(minutes: 40));
    app.logSet(80, 8);
    now = now.add(const Duration(hours: 9));
    expect(app.finish().session.summary.length, const Duration(minutes: 40));
  });

  at('the next workout follows the last one done', () async {
    final app = await open();
    List<String> names() => [for (final w in app.upcoming(program)) w.name];
    expect(names(), ['Push', 'Pull', 'Legs']);
    app.choose(program.workouts.last.id);
    expect(names(), ['Legs', 'Push', 'Pull']);
    await app.start(app.upcoming(program).first);
    app.logSet(100, 5);
    app.finish();
    expect(names(), ['Push', 'Pull', 'Legs']);
    expect(app.upcoming(null), isEmpty);
  });

  test('a set that could not be saved is saved with the next one', () async {
    final previous = FlutterError.onError;
    FlutterError.onError = (_) {};
    addTearDown(() => FlutterError.onError = previous);
    final store = FakeSessionStore()..failing = true;
    final app = await SessionController.load(store, alert);
    await app.start(program.workouts.first);
    app.logSet(80, 8);
    await app.saved;
    expect(app.saveFailed, isTrue);
    // Finishing and starting another must not drop the unsaved one.
    app.finish();
    await app.saved;
    store.failing = false;
    await app.start(program.workouts[1]);
    await app.saved;
    expect(app.saveFailed, isFalse);
    expect(store.sessions.values.map((s) => s.loggedCount), [1, 0]);
  });

  test('plates add up to the weight', () {
    expect(PlateLoad.of(82.5).perSide, [25, 5, 1.25]);
    expect(PlateLoad.of(20).perSide, isEmpty);
    expect(PlateLoad.of(15).perSide, isEmpty);
    expect(PlateLoad.of(220).perSide, [25, 25, 25, 25]);
    expect(PlateLoad.of(61).total, 60);
    for (var kg = 20.0; kg <= 400; kg += 2.5) {
      expect(PlateLoad.of(kg).total, kg);
    }
  });

  test('updating the app keeps the saved program', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase
      ..execute("INSERT INTO programs (id, name) VALUES ('p', 'My split')")
      ..execute(
        'INSERT INTO workouts (id, program_id, name, color, position) '
        "VALUES ('w', 'p', 'Push', 'red', 0)",
      );
    final upgraded = GymDatabase(schema.newConnection());
    await verifier.migrateAndValidate(upgraded, 4);
    final saved = (await DatabaseProgramStore(upgraded).loadPrograms({}))
        .single;
    expect(saved.name, 'My split');
    expect(saved.workouts.single.name, 'Push');
    // It still has to go to an account.
    final pending = await SyncStore(upgraded).pending();
    expect((pending.single.kind, pending.single.id), (RecordKind.program, 'p'));
    await upgraded.close();
  });
}
