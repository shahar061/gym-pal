import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/exercise.dart';
import '../models/program.dart';
import '../theme/gym_theme.dart';
import 'program_store.dart';
import 'saver.dart';
import 'starter_program.dart';

/// Holds the programs, of which one is in use and can be edited. Every change
/// shows at once and is then written to the [ProgramStore].
class ProgramController extends ChangeNotifier {
  ProgramController._(this._store, this._builtIn, this._custom, this._programs);

  static Future<ProgramController> load(
    ProgramStore store,
    List<Exercise> builtIn,
  ) async {
    final custom = await store.loadCustomExercises();
    final programs = await store.loadPrograms({
      for (final e in [...builtIn, ...custom]) e.id: e,
    });
    return ProgramController._(store, builtIn, custom, programs);
  }

  static const _uuid = Uuid();

  final ProgramStore _store;
  final List<Exercise> _builtIn;
  List<Exercise> _custom;
  List<Program> _programs;

  /// Every program, the last used first.
  List<Program> get programs => _programs;

  /// The one in use.
  Program? get program => _programs.firstOrNull;

  /// Everything you can add to a workout, your own exercises first.
  List<Exercise> get pool => [
    ..._custom.where((e) => !e.archived),
    ..._builtIn,
  ];

  /// Also finds the user's deleted exercises. Null when it isn't on this phone.
  Exercise? exercise(String id) =>
      _custom.where((e) => e.id == id).firstOrNull ?? _builtInById[id];

  late final _builtInById = {for (final e in _builtIn) e.id: e};

  /// What an exercise is called now, or null when it isn't on this phone.
  String? nameOf(String exerciseId) => exercise(exerciseId)?.name;

  Workout? workout(String id) =>
      program?.workouts.where((w) => w.id == id).firstOrNull;

  // Programs

  void createStarterProgram() =>
      _use(starterProgram({for (final e in _builtIn) e.id: e}));

  void createEmptyProgram({String name = 'My program'}) =>
      _use(Program(id: _uuid.v4(), name: name, workouts: const []));

  /// Switches to another program.
  void useProgram(String id) {
    if (id == program?.id) return;
    if (_programs.where((p) => p.id == id).firstOrNull case final p?) _use(p);
  }

  /// Puts [program] first, also on a phone whose clock is behind.
  void _use(Program program) {
    // Whole milliseconds, which is what storage keeps.
    var now = clock.now().millisecondsSinceEpoch;
    if (this.program?.usedAt case final last?) {
      now = math.max(now, last.millisecondsSinceEpoch + 1);
    }
    final used = program.copyWith(
      usedAt: DateTime.fromMillisecondsSinceEpoch(now),
    );
    _programs = [
      used,
      for (final p in _programs)
        if (p.id != program.id) p,
    ];
    _saveProgram(used.id, used);
  }

  void renameProgram(String name) => _setProgram(program!.copyWith(name: name));

  /// Deletes the program in use. The one used before it takes its place.
  void deleteProgram() {
    final id = program!.id;
    _programs = _programs.sublist(1);
    _saveProgram(id, null);
  }

  // Workouts

  /// The color used least so far, for the next workout.
  PlateColor get suggestedColor {
    final used = [for (final w in program!.workouts) w.color];
    int uses(PlateColor c) => used.where((u) => u == c).length;
    return PlateColor.values.reduce((a, b) => uses(b) < uses(a) ? b : a);
  }

  /// Adds a workout at the end and returns its id.
  String addWorkout(String name, PlateColor color) {
    final workout = Workout(id: _uuid.v4(), name: name, color: color);
    insertWorkout(program!.workouts.length, workout);
    return workout.id;
  }

  void insertWorkout(int index, Workout workout) =>
      _editWorkouts((all) => all.insert(index.clamp(0, all.length), workout));

  void updateWorkout(String id, {String? name, PlateColor? color}) =>
      _editWorkout(id, (w) => w.copyWith(name: name, color: color));

  void deleteWorkout(String id) =>
      _editWorkouts((all) => all.removeWhere((w) => w.id == id));

  void moveWorkout(int from, int to) =>
      _editWorkouts((all) => all.insert(to, all.removeAt(from)));

  // Exercises in a workout

  void addExercises(String workoutId, List<Exercise> exercises) =>
      _editExercises(
        workoutId,
        (all) => all.addAll([
          for (final e in exercises)
            PlannedExercise(id: _uuid.v4(), exercise: e),
        ]),
      );

  void insertExercise(String workoutId, int index, PlannedExercise exercise) =>
      _editExercises(
        workoutId,
        (all) => all.insert(index.clamp(0, all.length), exercise),
      );

  void updateExercise(String workoutId, PlannedExercise exercise) =>
      _editExercises(workoutId, (all) {
        final i = all.indexWhere((e) => e.id == exercise.id);
        if (i != -1) all[i] = exercise;
      });

  void removeExercise(String workoutId, String id) =>
      _editExercises(workoutId, (all) => all.removeWhere((e) => e.id == id));

  void moveExercise(String workoutId, int from, int to) =>
      _editExercises(workoutId, (all) => all.insert(to, all.removeAt(from)));

  // The user's own exercises

  Exercise createExercise(String name, Muscle muscle, String equipment) {
    final exercise = Exercise(
      id: _uuid.v4(),
      name: name,
      muscle: muscle,
      equipment: equipment,
      custom: true,
    );
    _custom = [exercise, ..._custom];
    _saveExercise(exercise);
    return exercise;
  }

  void updateCustomExercise(Exercise exercise) {
    _custom = [for (final e in _custom) e.id == exercise.id ? exercise : e];
    // Workouts hold the exercise itself, so refresh it there too. Only its id
    // is stored with a program, so no program needs a save.
    _programs = [for (final p in _programs) _withExercise(p, exercise)];
    _saveExercise(exercise);
  }

  static Program _withExercise(Program program, Exercise exercise) =>
      program.copyWith(
        workouts: [
          for (final w in program.workouts)
            w.copyWith(
              exercises: [
                for (final p in w.exercises)
                  p.exercise.id == exercise.id
                      ? p.copyWith(exercise: exercise)
                      : p,
              ],
            ),
        ],
      );

  void _editWorkouts(void Function(List<Workout> all) edit) {
    final workouts = [...program!.workouts];
    edit(workouts);
    _setProgram(program!.copyWith(workouts: workouts));
  }

  void _editWorkout(String id, Workout Function(Workout w) edit) =>
      _editWorkouts((all) {
        final i = all.indexWhere((w) => w.id == id);
        if (i != -1) all[i] = edit(all[i]);
      });

  void _editExercises(
    String workoutId,
    void Function(List<PlannedExercise> all) edit,
  ) => _editWorkout(workoutId, (w) {
    final exercises = [...w.exercises];
    edit(exercises);
    return w.copyWith(exercises: exercises);
  });

  // Saving

  late final _saver = Saver(
    write: _write,
    onChanged: notifyListeners,
    onSaved: () => onSaved?.call(),
  );

  /// Null for a program to delete.
  final _programsUnsaved = <String, Program?>{};
  final _exercisesUnsaved = <String, Exercise>{};

  /// Called after changes have reached storage.
  VoidCallback? onSaved;

  /// True when the last change is on screen but not in storage.
  bool get saveFailed => _saver.failed;

  /// Changes the program in use.
  void _setProgram(Program program) {
    _programs = [program, ..._programs.skip(1)];
    _saveProgram(program.id, program);
  }

  void _saveProgram(String id, Program? program) {
    _programsUnsaved[id] = program;
    notifyListeners();
    _saver.save();
  }

  void _saveExercise(Exercise exercise) {
    _exercisesUnsaved[exercise.id] = exercise;
    notifyListeners();
    _saver.save();
  }

  Future<void> _write() async {
    for (final exercise in [..._exercisesUnsaved.values]) {
      await _store.saveCustomExercise(exercise);
      if (_exercisesUnsaved[exercise.id] == exercise) {
        _exercisesUnsaved.remove(exercise.id);
      }
    }
    for (final MapEntry(key: id, value: program) in [
      ..._programsUnsaved.entries,
    ]) {
      program == null
          ? await _store.deleteProgram(id)
          : await _store.saveProgram(program);
      if (identical(_programsUnsaved[id], program)) _programsUnsaved.remove(id);
    }
  }

  /// Completes once everything so far has been written or has failed.
  Future<void> get saved => _saver.idle;

  /// Shows what is in storage, after a sync has changed it there. Does nothing
  /// if the user changes something meanwhile: that is newer.
  Future<void> reload() async {
    final (programs, custom) = (_programs, _custom);
    final newCustom = await _store.loadCustomExercises();
    final newPrograms = await _store.loadPrograms({
      for (final e in [..._builtIn, ...newCustom]) e.id: e,
    });
    if (!identical(programs, _programs) || !identical(custom, _custom)) return;
    _custom = newCustom;
    _programs = newPrograms;
    notifyListeners();
  }
}
