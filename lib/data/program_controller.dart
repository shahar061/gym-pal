import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/exercise.dart';
import '../models/program.dart';
import '../theme/gym_theme.dart';
import 'program_store.dart';
import 'saver.dart';
import 'starter_program.dart';

/// Holds the program being edited. Every change shows at once and is then
/// written to the [ProgramStore].
class ProgramController extends ChangeNotifier {
  ProgramController._(this._store, this._builtIn, this._custom, this._program);

  static Future<ProgramController> load(
    ProgramStore store,
    List<Exercise> builtIn,
  ) async {
    final custom = await store.loadCustomExercises();
    final program = await store.loadProgram({
      for (final e in [...builtIn, ...custom]) e.id: e,
    });
    return ProgramController._(store, builtIn, custom, program);
  }

  static const _uuid = Uuid();

  final ProgramStore _store;
  final List<Exercise> _builtIn;
  List<Exercise> _custom;
  Program? _program;

  Program? get program => _program;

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
      _program?.workouts.where((w) => w.id == id).firstOrNull;

  // Program

  void createStarterProgram() =>
      _setProgram(starterProgram({for (final e in _builtIn) e.id: e}));

  void createEmptyProgram() => _setProgram(
    Program(id: _uuid.v4(), name: 'My program', workouts: const []),
  );

  void renameProgram(String name) =>
      _setProgram(_program!.copyWith(name: name));

  void deleteProgram() => _setProgram(null);

  // Workouts

  /// The color used least so far, for the next workout.
  PlateColor get suggestedColor {
    final used = [for (final w in _program!.workouts) w.color];
    int uses(PlateColor c) => used.where((u) => u == c).length;
    return PlateColor.values.reduce((a, b) => uses(b) < uses(a) ? b : a);
  }

  /// Adds a workout at the end and returns its id.
  String addWorkout(String name, PlateColor color) {
    final workout = Workout(id: _uuid.v4(), name: name, color: color);
    insertWorkout(_program!.workouts.length, workout);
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
    // is stored with the program, so the program needs no save.
    _program = _program?.copyWith(
      workouts: [
        for (final w in _program!.workouts)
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
    _saveExercise(exercise);
  }

  void _editWorkouts(void Function(List<Workout> all) edit) {
    final workouts = [..._program!.workouts];
    edit(workouts);
    _setProgram(_program!.copyWith(workouts: workouts));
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
  bool _programUnsaved = false;
  final _exercisesUnsaved = <String, Exercise>{};

  /// Called after changes have reached storage.
  VoidCallback? onSaved;

  /// True when the last change is on screen but not in storage.
  bool get saveFailed => _saver.failed;

  void _setProgram(Program? program) {
    _program = program;
    _programUnsaved = true;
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
    if (_programUnsaved) {
      final program = _program;
      await _store.saveProgram(program);
      if (identical(program, _program)) _programUnsaved = false;
    }
  }

  /// Completes once everything so far has been written or has failed.
  Future<void> get saved => _saver.idle;

  /// Shows what is in storage, after a sync has changed it there. Does nothing
  /// if the user changes something meanwhile: that is newer.
  Future<void> reload() async {
    final (program, custom) = (_program, _custom);
    final newCustom = await _store.loadCustomExercises();
    final newProgram = await _store.loadProgram({
      for (final e in [..._builtIn, ...newCustom]) e.id: e,
    });
    if (!identical(program, _program) || !identical(custom, _custom)) return;
    _custom = newCustom;
    _program = newProgram;
    notifyListeners();
  }
}
