import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:gym_pal/data/cloud.dart';
import 'package:gym_pal/data/pro_store.dart';
import 'package:gym_pal/data/program_store.dart';
import 'package:gym_pal/data/rest_alert.dart';
import 'package:gym_pal/data/session_store.dart';
import 'package:gym_pal/models/exercise.dart';
import 'package:gym_pal/models/program.dart';
import 'package:gym_pal/models/session.dart';

/// Keeps what is saved in memory, and can be told to fail.
class FakeStore implements ProgramStore {
  final programs = <String, Program>{};
  final exercises = <String, Exercise>{};
  bool failing = false;
  int programSaves = 0;

  @override
  Future<List<Exercise>> loadCustomExercises() async => [...exercises.values];

  @override
  Future<List<Program>> loadPrograms(Map<String, Exercise> exercises) async => [
    ...programs.values,
  ];

  @override
  Future<void> saveProgram(Program program) async {
    if (failing) throw const FileSystemException('No space left');
    programSaves++;
    programs[program.id] = program;
  }

  @override
  Future<void> deleteProgram(String id) async => programs.remove(id);

  @override
  Future<void> saveCustomExercise(Exercise exercise) async {
    if (failing) throw const FileSystemException('No space left');
    exercises[exercise.id] = exercise;
  }
}

class FakeSessionStore implements SessionStore {
  final sessions = <String, Session>{};
  bool failing = false;

  List<Session> get _finished =>
      sessions.values.where((s) => s.end != null).toList()
        ..sort((a, b) => b.start.compareTo(a.start));

  @override
  Future<Session?> loadActive() async =>
      sessions.values.where((s) => s.end == null).firstOrNull;

  @override
  Future<List<SessionSummary>> loadSummaries() async => [
    for (final s in _finished) s.summary,
  ];

  @override
  Future<Map<String, List<List<LoggedSet>>>> recentSets(Set<String> ids) async {
    final found = <String, List<List<LoggedSet>>>{};
    for (final s in _finished) {
      for (final e in s.exercises) {
        if (!ids.contains(e.exerciseId) || e.logged.isEmpty) continue;
        final times = found[e.exerciseId] ??= [];
        if (times.length < 2) times.add(e.logged);
      }
    }
    return found;
  }

  @override
  Future<Session?> loadSession(String id) async => sessions[id];

  @override
  Future<List<ExerciseHistory>> loadExercises() async {
    final logs = <SessionExercise, ExerciseLog>{
      for (final s in _finished)
        for (final e in s.exercises)
          if (e.logged.isNotEmpty)
            e: ExerciseLog(
              sessionId: s.id,
              workoutName: s.workoutName,
              color: s.color,
              start: s.start,
              sets: e.logged,
            ),
    };
    return [
      for (final id in {for (final e in logs.keys) e.exerciseId})
        ExerciseHistory(
          exerciseId: id,
          name: logs.keys.firstWhere((e) => e.exerciseId == id).name,
          logs: [
            for (final MapEntry(key: e, value: log) in logs.entries)
              if (e.exerciseId == id) log,
          ],
        ),
    ];
  }

  @override
  Future<void> saveSession(Session session) async {
    if (failing) throw const FileSystemException('No space left');
    sessions[session.id] = session;
  }

  @override
  Future<void> deleteSession(String id) async => sessions.remove(id);
}

/// Remembers the alert that is set.
class FakeRestAlert implements RestAlert {
  bool allowed = true;
  DateTime? at;
  String? next;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> askPermission() async => allowed = true;

  @override
  Future<void> schedule(DateTime at, {required String next}) async {
    this.at = at;
    this.next = next;
  }

  @override
  Future<void> cancel() async => at = next = null;
}

/// Sells Pro without money.
class FakeProStore implements ProStore {
  FakeProStore({bool on = false}) {
    _pro.add(on);
  }

  final _pro = StreamController<bool>();
  String? accountId;
  bool online = true;

  /// Someone else's phone paid for it before.
  bool boughtBefore = false;

  void set({required bool on}) => _pro.add(on);

  @override
  bool get available => true;

  @override
  Stream<bool> get pro => _pro.stream;

  @override
  Future<void> useAccount(String? id) async => accountId = id;

  @override
  Future<List<ProOffer>> offers() async {
    if (!online) throw const ProException('Google Play didn’t answer.');
    return const [
      ProOffer(plan: ProPlan.forever, price: r'$49.99'),
      ProOffer(plan: ProPlan.monthly, price: r'$2.99'),
      ProOffer(plan: ProPlan.yearly, price: r'$19.99', freeDays: 14),
    ];
  }

  @override
  Future<bool> buy(ProOffer offer) async {
    set(on: true);
    return true;
  }

  @override
  Future<bool> restore() async {
    if (boughtBefore) set(on: true);
    return boughtBefore;
  }
}

/// Accounts that several phones can sign in to. Data goes through JSON, as on
/// the real server.
class FakeServer {
  final _records = <String, Map<(RecordKind, String), (int, String)>>{};
  int _clock = 0;

  int count(String user) => _records[user]?.length ?? 0;
}

class FakeCloud implements Cloud {
  FakeCloud(this.server, {this.next = 'ann'});

  final FakeServer server;

  /// Who signs in next. Null backs out.
  String? next;
  bool online = true;

  /// Runs while an upload is under way.
  void Function()? duringUpload;
  Account? _account;
  final _changes = StreamController<void>.broadcast();

  void _check() {
    if (!online) throw const SocketException('Offline');
  }

  @override
  bool get available => true;

  @override
  Account? get account => _account;

  @override
  Stream<void> get accountChanges => _changes.stream;

  @override
  Future<Account?> signInWithGoogle() async {
    if (!online) throw const SignInException('Offline');
    if (next case final id?) {
      _account = Account(id: id, email: '$id@example.com');
      _changes.add(null);
      return _account;
    }
    return null;
  }

  @override
  Future<void> signOut() async {
    _account = null;
    _changes.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    _check();
    server._records.remove(_account!.id);
    await signOut();
  }

  @override
  Future<List<CloudRecord>> changedSince(String? since) async {
    _check();
    final all = server._records[_account!.id] ?? const {};
    return [
      for (final MapEntry(key: (kind, id), value: (at, data)) in all.entries)
        if (at >= int.parse(since ?? '0'))
          CloudRecord(
            kind: kind,
            id: id,
            data: jsonDecode(data) as Map<String, dynamic>?,
            changedAt: '$at',
          ),
    ]..sort((a, b) => int.parse(a.changedAt) - int.parse(b.changedAt));
  }

  @override
  Future<void> upload(List<CloudRecord> records) async {
    _check();
    duringUpload?.call();
    duringUpload = null;
    for (final r in records) {
      (server._records[_account!.id] ??= {})[(r.kind, r.id)] = (
        ++server._clock,
        jsonEncode(r.data),
      );
    }
  }
}

/// The list that ships with the app.
final builtInExercises = [
  for (final e in jsonDecode(
    File('assets/data/exercises.json').readAsStringSync(),
  ) as List)
    Exercise.fromJson(e as Map<String, dynamic>),
];
