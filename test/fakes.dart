import 'dart:convert';
import 'dart:io';

import 'package:gym_pal/data/program_store.dart';
import 'package:gym_pal/models/exercise.dart';
import 'package:gym_pal/models/program.dart';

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

/// The list that ships with the app.
final builtInExercises = [
  for (final e in jsonDecode(
    File('assets/data/exercises.json').readAsStringSync(),
  ) as List)
    Exercise.fromJson(e as Map<String, dynamic>),
];
