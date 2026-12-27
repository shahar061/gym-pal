import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/data/account_controller.dart';
import 'package:gym_pal/data/cloud.dart';
import 'package:gym_pal/data/database.dart';
import 'package:gym_pal/data/program_controller.dart';
import 'package:gym_pal/data/program_store.dart';
import 'package:gym_pal/data/record_json.dart';
import 'package:gym_pal/data/session_controller.dart';
import 'package:gym_pal/data/session_store.dart';
import 'package:gym_pal/data/sync_store.dart';
import 'package:gym_pal/models/exercise.dart';
import 'package:gym_pal/models/session.dart';

import 'fakes.dart';

/// One phone with its own storage.
class Phone {
  Phone(FakeServer server) : cloud = FakeCloud(server);

  final db = GymDatabase(NativeDatabase.memory());
  final FakeCloud cloud;
  late ProgramController program;
  late SessionController sessions;
  late AccountController account;

  /// Also what happens when the app is closed and opened.
  Future<void> open() async {
    program = await ProgramController.load(
      DatabaseProgramStore(db),
      builtInExercises,
    );
    sessions = await SessionController.load(
      DatabaseSessionStore(db),
      FakeRestAlert(),
    );
    account = await AccountController.load(
      cloud,
      SyncStore(db),
      program,
      sessions,
    );
  }

  Future<void> signIn() async {
    await account.signIn();
    await account.sync();
  }

  Future<void> train(double kg) async {
    await sessions.start(program.program!.workouts.first);
    sessions.logSet(kg, 8);
    sessions.finish();
    await sessions.saved;
  }

  Future<Object?> stored() async {
    final all = await DatabaseProgramStore(db).loadPrograms(const {});
    return all.isEmpty ? null : programToJson(all.first);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeServer server;
  late Phone a;
  late Phone b;

  setUp(() async {
    server = FakeServer();
    a = Phone(server);
    b = Phone(server);
    await a.open();
    await b.open();
  });
  tearDown(() async {
    for (final phone in [a, b]) {
      phone.account.dispose();
      await phone.db.close();
    }
  });

  test('a second phone gets the program and history', () async {
    a.program.createStarterProgram();
    final sled = a.program.createExercise('Sled', Muscle.legs, 'Other');
    a.program.addExercises(a.program.program!.workouts.first.id, [sled]);
    await a.train(82.5);
    await a.signIn();
    expect(a.account.backedUp, isTrue);

    await b.signIn();
    expect(await b.stored(), await a.stored());
    expect(
      b.program.program!.workouts.first.exercises.last.exercise.name,
      'Sled',
    );
    final there = b.sessions.history.single;
    final here = a.sessions.history.single;
    expect((there.id, there.length), (here.id, here.length));
    // Its numbers are there too, down to the set.
    final sets = await DatabaseSessionStore(b.db).recentSets({
      b.program.program!.workouts.first.exercises.first.exercise.id,
    });
    expect((sets.values.single.single.single.kg, sets.length), (82.5, 1));
  });

  test('changes go both ways', () async {
    a.program.createStarterProgram();
    await a.signIn();
    await b.signIn();
    b.program.renameProgram('Winter');
    await b.train(60);
    await b.account.sync();
    await a.account.sync();
    expect(a.program.program!.name, 'Winter');
    expect(a.sessions.history, hasLength(1));

    a.program.deleteProgram();
    await a.account.sync();
    await b.account.sync();
    expect(b.program.program, isNull);
    expect(b.sessions.history, hasLength(1));
  });

  test(
    'what changes offline is uploaded later, also after a restart',
    () async {
      a.program.createStarterProgram();
      await a.signIn();
      a.cloud.online = false;
      await a.train(70);
      await a.account.sync();
      expect(a.account.backedUp, isFalse);
      expect(a.account.syncFailed, isTrue);

      a.account.dispose();
      await a.open();
      a.cloud.online = true;
      await a.account.sync();
      expect(a.account.backedUp, isTrue);
      await b.signIn();
      expect(b.sessions.history, hasLength(1));
    },
  );

  test('correcting and deleting past workouts reach other phones', () async {
    a.program.createStarterProgram();
    await a.program.saved;
    await a.train(800);
    await a.train(60);
    await a.signIn();
    await b.signIn();
    final [kept, slip] = [for (final s in b.sessions.history) s.id];

    final session = (await a.sessions.finished(slip))!;
    final bench = session.exercises.first;
    a.sessions.updateFinished(
      session.copyWith(
        exercises: [
          bench.withLogged([
            LoggedSet(kg: 80, reps: 8, at: bench.logged.single.at),
          ]),
          ...session.exercises.skip(1),
        ],
      ),
    );
    a.sessions.deleteFinished(kept);
    await a.sessions.saved;
    await a.account.sync();
    await b.account.sync();
    expect(b.sessions.history.single.id, slip);
    expect((await b.sessions.exercises()).single.best.best.kg, 80);
    // What came from the account doesn't go back up.
    expect(await SyncStore(b.db).pending(), isEmpty);
  });

  test('a change during an upload is uploaded too', () async {
    a.program.createStarterProgram();
    await a.signIn();
    a.program.renameProgram('First');
    a.cloud.duringUpload = () => a.program.renameProgram('Second');
    await a.account.sync();
    await a.program.saved;
    await a.account.sync();
    await b.signIn();
    expect(b.program.program!.name, 'Second');
  });

  test('a workout going on is not uploaded', () async {
    a.program.createStarterProgram();
    await a.signIn();
    final before = server.count('ann');
    await a.sessions.start(a.program.program!.workouts.first);
    a.sessions.logSet(80, 8);
    await a.sessions.saved;
    await a.account.sync();
    expect(server.count('ann'), before);
  });

  for (final keepHere in [true, false]) {
    test(
      'two programs: use the one ${keepHere ? 'here' : 'in the account'}',
      () async {
        a.program.createStarterProgram();
        a.program.renameProgram('From A');
        await a.signIn();
        b.program.createStarterProgram();
        b.program.renameProgram('From B');
        await b.program.saved;
        await b.account.signIn();
        while (b.account.choice == null) {
          await Future<void>.delayed(Duration.zero);
        }
        expect(b.account.choice!.inAccount.name, 'From A');
        b.account.choice!.choose(here: keepHere);
        await b.account.sync();
        await a.account.sync();
        final name = keepHere ? 'From B' : 'From A';
        expect(
          (a.program.program!.name, b.program.program!.name),
          (name, name),
        );
        // Neither is lost.
        expect(a.program.programs, hasLength(2));
        expect(b.program.programs, hasLength(2));
      },
    );
  }

  test(
    'several programs and switching between them reach other phones',
    () async {
      a.program.createStarterProgram();
      a.program.createEmptyProgram(name: 'Holiday');
      await a.signIn();
      await b.signIn();
      expect(
        [for (final p in b.program.programs) p.name],
        ['Holiday', 'Push pull legs'],
      );
      b.program.useProgram(b.program.programs.last.id);
      await b.account.sync();
      await a.account.sync();
      expect(a.program.program!.name, 'Push pull legs');
      a.program.deleteProgram();
      await a.account.sync();
      await b.account.sync();
      expect(b.program.programs.single.name, 'Holiday');
    },
  );

  test('a program from before there were several still comes in', () async {
    a.program.createStarterProgram();
    await a.signIn();
    final id = a.program.program!.id;
    // An older version uploads it without the time it was used.
    final old = programToJson(a.program.program!.copyWith(name: 'Old phone'))
      ..remove('usedAt');
    CloudRecord record(Map<String, dynamic>? data) =>
        CloudRecord(kind: RecordKind.program, id: onlyProgram, data: data);
    await a.cloud.upload([record(old)]);
    await a.account.sync();
    expect(a.program.programs.single.name, 'Old phone');
    expect(a.program.program!.id, id);

    // What changed here and isn't uploaded yet is newer.
    a.program.renameProgram('New phone');
    await a.account.sync();
    await b.signIn();
    expect(a.program.programs.single.name, 'New phone');
    expect(b.program.programs.single.name, 'New phone');
  });

  test('signing out empties the phone but not the account', () async {
    a.program.createStarterProgram();
    await a.train(80);
    await a.signIn();
    expect(await a.account.prepareSignOut(), 0);
    await a.account.signOut();
    expect(a.program.program, isNull);
    expect(a.sessions.history, isEmpty);
    expect(await a.stored(), isNull);
    expect(a.account.askToSignIn, isTrue);
    expect(a.account.expired, isFalse);

    // Someone else can use the phone now, and sees nothing of it.
    a.cloud.next = 'bob';
    await a.signIn();
    expect(a.program.program, isNull);
    a.program.createEmptyProgram();
    await a.account.sync();

    await b.signIn();
    expect(b.program.program!.name, isNot('My program'));
    expect(b.sessions.history, hasLength(1));
  });

  test('signing out offline says what would be lost', () async {
    a.program.createStarterProgram();
    await a.signIn();
    a.cloud.online = false;
    await a.train(80);
    expect(await a.account.prepareSignOut(), 1);
  });

  test('deleting the account removes it everywhere', () async {
    a.program.createStarterProgram();
    await a.train(80);
    await a.signIn();
    a.cloud.online = false;
    await expectLater(a.account.deleteAccount(), throwsException);
    // Nothing is gone when it fails.
    expect(a.sessions.history, hasLength(1));
    a.cloud.online = true;
    await a.account.deleteAccount();
    expect(server.count('ann'), 0);
    expect(a.sessions.history, isEmpty);
  });

  test('another account can not take over a phone', () async {
    a.program.createStarterProgram();
    await a.signIn();
    // The server ends the sign-in.
    await a.cloud.signOut();
    await Future<void>.delayed(Duration.zero);
    expect(a.account.expired, isTrue);
    expect(a.program.program, isNotNull);
    a.cloud.next = 'bob';
    await expectLater(a.account.signIn(), throwsA(isA<SignInException>()));
    expect(server.count('bob'), 0);
    a.cloud.next = 'ann';
    await a.signIn();
    expect(a.account.expired, isFalse);
  });

  test('not signing in is remembered', () async {
    expect(a.account.askToSignIn, isTrue);
    await a.account.skipSignIn();
    a.account.dispose();
    await a.open();
    expect(a.account.askToSignIn, isFalse);
    expect(a.account.expired, isFalse);
  });

  test('a workout reads back from the account exactly as it was', () async {
    a.program.createStarterProgram();
    await withClock(
      Clock.fixed(DateTime(2026, 12, 24, 18, 5, 7)),
      () => a.train(82.5),
    );
    final id = a.sessions.history.single.id;
    final session = (await DatabaseSessionStore(a.db).loadSession(id))!;
    final json = sessionToJson(session);
    expect(sessionToJson(sessionFromJson(id, json)), json);
    expect(sessionFromJson(id, json).start, session.start);
  });
}
