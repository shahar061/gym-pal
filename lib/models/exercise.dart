enum Muscle {
  chest('Chest'),
  back('Back'),
  shoulders('Shoulders'),
  arms('Arms'),
  legs('Legs'),
  core('Core');

  const Muscle(this.label);

  final String label;
}

/// A muscle on the body figure.
enum BodyMuscle {
  chest('Chest', Muscle.chest),
  traps('Traps', Muscle.back),
  upperBack('Upper back', Muscle.back),
  lats('Lats', Muscle.back),
  lowerBack('Lower back', Muscle.back),
  shoulders('Shoulders', Muscle.shoulders),
  neck('Neck', Muscle.shoulders, major: false),
  biceps('Biceps', Muscle.arms),
  triceps('Triceps', Muscle.arms),
  forearms('Forearms', Muscle.arms),
  quads('Quads', Muscle.legs),
  hamstrings('Hamstrings', Muscle.legs),
  glutes('Glutes', Muscle.legs),
  calves('Calves', Muscle.legs),
  innerThighs('Inner thighs', Muscle.legs, major: false),
  outerHips('Outer hips', Muscle.legs, major: false),
  abs('Abs', Muscle.core);

  const BodyMuscle(this.label, this.group, {this.major = true});

  final String label;
  final Muscle group;

  /// Worth a reminder when it wasn't trained. Few people train the others on
  /// their own.
  final bool major;
}

/// Something you can lift, from the built-in pool or made by the user.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    this.custom = false,
    this.archived = false,
    this._main,
    this.helping = const [],
  });

  /// Reads the list that ships with the app.
  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String,
    name: json['name'] as String,
    muscle: Muscle.values.byName(json['muscle'] as String),
    equipment: json['equipment'] as String,
    main: _muscles(json['main']),
    helping: _muscles(json['helping']) ?? const [],
  );

  static List<BodyMuscle>? _muscles(Object? json) => json == null
      ? null
      : [for (final m in json as List) BodyMuscle.values.byName(m as String)];

  final String id;
  final String name;
  final Muscle muscle;
  final String equipment;

  /// Made by the user, so it can be edited.
  final bool custom;

  /// Taken out of the pool, but kept for the workouts that still use it.
  final bool archived;

  final List<BodyMuscle>? _main;

  /// What it trains most. The user's own exercises only say which part of the
  /// body they are for, so they count for all of it.
  List<BodyMuscle> get main =>
      _main ??
      [
        for (final m in BodyMuscle.values)
          if (m.group == muscle && m.major) m,
      ];

  /// What it also works.
  final List<BodyMuscle> helping;

  Exercise copyWith({
    String? name,
    Muscle? muscle,
    String? equipment,
    bool? archived,
  }) => Exercise(
    id: id,
    name: name ?? this.name,
    muscle: muscle ?? this.muscle,
    equipment: equipment ?? this.equipment,
    custom: custom,
    archived: archived ?? this.archived,
    main: _main,
    helping: helping,
  );
}
