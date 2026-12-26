import '../models/exercise.dart';
import '../models/program.dart';
import '../models/session.dart';
import '../theme/gym_theme.dart';

// How things look in an account. Older versions of the app read what newer
// ones write, so only add to these: never rename or remove a key.

Map<String, dynamic> exerciseToJson(Exercise e) => {
  'name': e.name,
  'muscle': e.muscle.name,
  'equipment': e.equipment,
  'archived': e.archived,
};

Exercise exerciseFromJson(String id, Map<String, dynamic> json) => Exercise(
  id: id,
  name: json['name'] as String,
  muscle: Muscle.values.byName(json['muscle'] as String),
  equipment: json['equipment'] as String,
  archived: json['archived'] as bool,
  custom: true,
);

Map<String, dynamic> programToJson(Program p) => {
  'id': p.id,
  'name': p.name,
  if (p.usedAt case final usedAt?) 'usedAt': _time(usedAt),
  'workouts': [
    for (final w in p.workouts)
      {
        'id': w.id,
        'name': w.name,
        'color': w.color.name,
        'exercises': [
          for (final e in w.exercises)
            {
              'id': e.id,
              'exercise': e.exercise.id,
              'sets': e.sets,
              'minReps': e.minReps,
              'maxReps': e.maxReps,
              'restSeconds': e.rest.inSeconds,
            },
        ],
      },
  ],
};

/// The exercises only have their ids, which is all that storage keeps.
Program programFromJson(Map<String, dynamic> json) => Program(
  id: json['id'] as String,
  name: json['name'] as String,
  usedAt: json['usedAt'] == null ? null : _parse(json['usedAt']),
  workouts: [
    for (final w in _list(json['workouts']))
      Workout(
        id: w['id'] as String,
        name: w['name'] as String,
        color: PlateColor.values.byName(w['color'] as String),
        exercises: [
          for (final e in _list(w['exercises']))
            PlannedExercise(
              id: e['id'] as String,
              exercise: Exercise(
                id: e['exercise'] as String,
                name: '',
                muscle: Muscle.core,
                equipment: '',
              ),
              sets: e['sets'] as int,
              minReps: e['minReps'] as int,
              maxReps: e['maxReps'] as int,
              rest: Duration(seconds: e['restSeconds'] as int),
            ),
        ],
      ),
  ],
);

Map<String, dynamic> sessionToJson(Session s) => {
  'workout': s.workoutId,
  'name': s.workoutName,
  'color': s.color.name,
  'start': _time(s.start),
  'end': _time(s.end!),
  'exercises': [
    for (final e in s.exercises)
      {
        'id': e.id,
        'exercise': e.exerciseId,
        'name': e.name,
        'equipment': e.equipment,
        'sets': e.sets,
        'minReps': e.minReps,
        'maxReps': e.maxReps,
        'restSeconds': e.rest.inSeconds,
        'logged': [
          for (final l in e.logged)
            {'kg': l.kg, 'reps': l.reps, 'at': _time(l.at)},
        ],
      },
  ],
};

Session sessionFromJson(String id, Map<String, dynamic> json) => Session(
  id: id,
  workoutId: json['workout'] as String,
  workoutName: json['name'] as String,
  color: PlateColor.values.byName(json['color'] as String),
  start: _parse(json['start']),
  end: _parse(json['end']),
  exercises: [
    for (final e in _list(json['exercises']))
      SessionExercise(
        id: e['id'] as String,
        exerciseId: e['exercise'] as String,
        name: e['name'] as String,
        equipment: e['equipment'] as String,
        sets: e['sets'] as int,
        minReps: e['minReps'] as int,
        maxReps: e['maxReps'] as int,
        rest: Duration(seconds: e['restSeconds'] as int),
        logged: [
          for (final l in _list(e['logged']))
            LoggedSet(
              kg: (l['kg'] as num).toDouble(),
              reps: l['reps'] as int,
              at: _parse(l['at']),
            ),
        ],
      ),
  ],
);

List<Map<String, dynamic>> _list(Object? json) =>
    (json! as List).cast<Map<String, dynamic>>();

String _time(DateTime t) => t.toUtc().toIso8601String();

DateTime _parse(Object? json) => DateTime.parse(json! as String).toLocal();
