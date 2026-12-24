// Builds assets/data/exercises.json from free-exercise-db (public domain):
// https://github.com/yuhonas/free-exercise-db
//
//   dart run tool/build_exercises.dart path/to/dist/exercises.json
import 'dart:convert';
import 'dart:io';

/// Stretches and cardio can't be logged as weight and reps.
const skipped = {'stretching', 'cardio'};

/// Our name for each muscle, and the group it is listed under.
const muscles = {
  'chest': ('chest', 'chest'),
  'lats': ('lats', 'back'),
  'middle back': ('upperBack', 'back'),
  'lower back': ('lowerBack', 'back'),
  'traps': ('traps', 'back'),
  'neck': ('neck', 'shoulders'),
  'shoulders': ('shoulders', 'shoulders'),
  'biceps': ('biceps', 'arms'),
  'triceps': ('triceps', 'arms'),
  'forearms': ('forearms', 'arms'),
  'quadriceps': ('quads', 'legs'),
  'hamstrings': ('hamstrings', 'legs'),
  'glutes': ('glutes', 'legs'),
  'calves': ('calves', 'legs'),
  'adductors': ('innerThighs', 'legs'),
  'abductors': ('outerHips', 'legs'),
  'abdominals': ('abs', 'core'),
};

const equipment = {
  'body only': 'Bodyweight',
  'barbell': 'Barbell',
  'dumbbell': 'Dumbbells',
  'cable': 'Cable',
  'machine': 'Machine',
  'kettlebells': 'Kettlebell',
  'bands': 'Bands',
  'medicine ball': 'Medicine ball',
  'exercise ball': 'Exercise ball',
  'foam roll': 'Foam roller',
  'e-z curl bar': 'EZ bar',
};

/// The usual gym lifts, in the order they are listed, under the names people
/// use for them. Everything else follows alphabetically.
const popular = {
  'Barbell Bench Press - Medium Grip': 'Bench press',
  'Dumbbell Bench Press': 'Dumbbell bench press',
  'Barbell Incline Bench Press - Medium Grip': 'Incline bench press',
  'Incline Dumbbell Press': 'Incline dumbbell press',
  'Decline Barbell Bench Press': 'Decline bench press',
  'Machine Bench Press': 'Machine chest press',
  'Dumbbell Flyes': 'Dumbbell fly',
  'Cable Crossover': 'Cable crossover',
  'Butterfly': 'Pec deck',
  'Dips - Chest Version': 'Chest dip',
  'Pushups': 'Push-up',
  'Barbell Deadlift': 'Deadlift',
  'Pullups': 'Pull-up',
  'Chin-Up': 'Chin-up',
  'Wide-Grip Lat Pulldown': 'Lat pulldown',
  'Bent Over Barbell Row': 'Barbell row',
  'One-Arm Dumbbell Row': 'Dumbbell row',
  'Seated Cable Rows': 'Seated cable row',
  'T-Bar Row with Handle': 'T-bar row',
  'Straight-Arm Pulldown': 'Straight-arm pulldown',
  'Barbell Shrug': 'Barbell shrug',
  'Dumbbell Shrug': 'Dumbbell shrug',
  'Hyperextensions (Back Extensions)': 'Back extension',
  'Barbell Shoulder Press': 'Overhead press',
  'Dumbbell Shoulder Press': 'Dumbbell shoulder press',
  'Arnold Dumbbell Press': 'Arnold press',
  'Machine Shoulder (Military) Press': 'Machine shoulder press',
  'Side Lateral Raise': 'Lateral raise',
  'Cable Seated Lateral Raise': 'Cable lateral raise',
  'Front Dumbbell Raise': 'Front raise',
  'Reverse Flyes': 'Reverse fly',
  'Reverse Machine Flyes': 'Reverse pec deck',
  'Face Pull': 'Face pull',
  'Dumbbell Bicep Curl': 'Biceps curl',
  'Barbell Curl': 'Barbell curl',
  'EZ-Bar Curl': 'EZ-bar curl',
  'Hammer Curls': 'Hammer curl',
  'Incline Dumbbell Curl': 'Incline curl',
  'Preacher Curl': 'Preacher curl',
  'Standing Biceps Cable Curl': 'Cable curl',
  'Triceps Pushdown': 'Triceps pushdown',
  'Triceps Pushdown - Rope Attachment': 'Rope pushdown',
  'Triceps Overhead Extension with Rope': 'Overhead triceps extension',
  'EZ-Bar Skullcrusher': 'Skull crusher',
  'Close-Grip Barbell Bench Press': 'Close-grip bench press',
  'Dips - Triceps Version': 'Triceps dip',
  'Barbell Squat': 'Back squat',
  'Front Squat (Clean Grip)': 'Front squat',
  'Goblet Squat': 'Goblet squat',
  'Leg Press': 'Leg press',
  'Hack Squat': 'Hack squat',
  'Romanian Deadlift': 'Romanian deadlift',
  'Sumo Deadlift': 'Sumo deadlift',
  'Dumbbell Lunges': 'Dumbbell lunge',
  'Split Squat with Dumbbells': 'Split squat',
  'Leg Extensions': 'Leg extension',
  'Lying Leg Curls': 'Lying leg curl',
  'Seated Leg Curl': 'Seated leg curl',
  'Barbell Hip Thrust': 'Hip thrust',
  'Standing Calf Raises': 'Standing calf raise',
  'Seated Calf Raise': 'Seated calf raise',
  'Plank': 'Plank',
  'Crunches': 'Crunch',
  'Cable Crunch': 'Cable crunch',
  'Hanging Leg Raise': 'Hanging leg raise',
  'Ab Roller': 'Ab wheel rollout',
  'Russian Twist': 'Russian twist',
};

/// Lifts filed under a different muscle than most lifters look for them.
const muscleFixes = {'Barbell Deadlift': 'back'};

const keepCase = {
  'EZ', 'JM', 'V', 'T', 'DB', 'Arnold', 'Romanian', 'Russian', 'Zottman', //
  'Turkish', 'Gironda', 'Svend', 'Tate', 'Cuban', 'Bradford', 'Rocky',
  'Bosu', 'Pallof', 'Janda', 'Otis', 'Jefferson', 'London', 'Smith',
};

/// "Smith Machine Squat" becomes "Smith machine squat".
String sentenceCase(String name) {
  var first = true;
  return name.replaceAllMapped(RegExp('[A-Za-z]+'), (m) {
    final word = m[0]!;
    final keep = first || keepCase.contains(word);
    first = false;
    return keep ? word : word.toLowerCase();
  });
}

List<String> _names(Object? source) => [
  for (final m in source as List) muscles[m]!.$1,
];

List<String> _helping(Map<String, dynamic> e) {
  final main = _names(e['primaryMuscles']);
  return [
    for (final m in _names(e['secondaryMuscles']))
      if (!main.contains(m)) m,
  ];
}

void main(List<String> args) {
  final source = (jsonDecode(File(args.single).readAsStringSync()) as List)
      .cast<Map<String, dynamic>>()
      .where((e) => !skipped.contains(e['category']))
      .toList();
  final names = {for (final e in source) e['name']};
  final missing = popular.keys.where((name) => !names.contains(name));
  if (missing.isNotEmpty) {
    stderr.writeln('Not in the source: ${missing.join('; ')}');
    exit(1);
  }
  final order = popular.keys.toList();
  final out = [
    for (final e in source)
      {
        'id': e['id'],
        'name': popular[e['name']] ?? sentenceCase(e['name'] as String),
        'muscle':
            muscleFixes[e['name']] ??
            muscles[(e['primaryMuscles'] as List).first]!.$2,
        'main': _names(e['primaryMuscles']),
        if (_helping(e) case final helping when helping.isNotEmpty)
          'helping': helping,
        'equipment': equipment[e['equipment']] ?? 'Other',
        if (popular.containsKey(e['name'])) 'rank': order.indexOf(e['name']),
      },
  ];
  out.sort((a, b) {
    final ranks = ((a['rank'] ?? 9999) as int).compareTo(
      (b['rank'] ?? 9999) as int,
    );
    return ranks != 0
        ? ranks
        : (a['name'] as String).compareTo(b['name'] as String);
  });
  final lines = out.map((e) => jsonEncode(e..remove('rank'))).join(',\n');
  File('assets/data/exercises.json').writeAsStringSync('[\n$lines\n]\n');
  stdout.writeln('Wrote ${out.length} exercises.');
}
