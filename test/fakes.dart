import 'dart:convert';
import 'dart:io';

import 'package:gym_pal/data/program_store.dart';
import 'package:gym_pal/data/rest_alert.dart';
import 'package:gym_pal/data/session_store.dart';
import 'package:gym_pal/models/exercise.dart';
import 'package:gym_pal/models/program.dart';
import 'package:gym_pal/models/session.dart';

/// Keeps what is saved in memory, and can be told to fail.
class FakeStore implements ProgramStore {
  Program? program;
  final exercises = <String, Exercise>{};
  bool failing = false;
  int programSaves = 0;

  @override
  Future<List<Exercise>> loadCustomExercises() async => [...exercises.values];

  @override
  Future<Program?> loadProgram(Map<String, Exercise> exercises) async =>
      program;

  @override
  Future<void> saveProgram(Program? program) async {
    if (failing) throw const FileSystemException('No space left');
    programSaves++;
    this.program = program;
  }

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
  Future<Map<String, List<LoggedSet>>> lastSets(Set<String> ids) async => {
    for (final s in _finished.reversed)
      for (final e in s.exercises)
        if (ids.contains(e.exerciseId) && e.logged.isNotEmpty)
          e.exerciseId: e.logged,
  };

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

/// The list that ships with the app.
final builtInExercises = [
  for (final e in jsonDecode(
    File('assets/data/exercises.json').readAsStringSync(),
  ) as List)
    Exercise.fromJson(e as Map<String, dynamic>),
];
