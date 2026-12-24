import '../theme/gym_theme.dart';

/// A finished workout.
class Session {
  const Session({
    required this.workoutName,
    required this.color,
    required this.start,
    required this.length,
  });

  final String workoutName;
  final PlateColor color;
  final DateTime start;
  final Duration length;
}
