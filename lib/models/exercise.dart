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

/// Something you can lift, from the built-in pool or made by the user.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    this.custom = false,
    this.archived = false,
  });

  /// Reads the list that ships with the app.
  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String,
    name: json['name'] as String,
    muscle: Muscle.values.byName(json['muscle'] as String),
    equipment: json['equipment'] as String,
  );

  final String id;
  final String name;
  final Muscle muscle;
  final String equipment;

  /// Made by the user, so it can be edited.
  final bool custom;

  /// Taken out of the pool, but kept for the workouts that still use it.
  final bool archived;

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
  );
}
