import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/data/exercise_pool.dart';
import 'package:gym_pal/models/exercise.dart';

import 'fakes.dart';

void main() {
  List<String> search(String query, {Muscle muscle = Muscle.chest}) => [
    for (final e in searchExercises(
      builtInExercises,
      query: query,
      muscle: muscle,
    ))
      e.name,
  ];

  test('every built-in exercise has its own id', () {
    expect({
      for (final e in builtInExercises) e.id,
    }, hasLength(builtInExercises.length));
  });

  test('without a search, a muscle lists its usual lifts first', () {
    expect(search('').first, 'Bench press');
    expect(search('', muscle: Muscle.legs).first, 'Back squat');
  });

  test('search finds a lift however it is typed', () {
    for (final typed in ['pull up', 'pull-up', 'pullup', 'Pull Ups ']) {
      expect(search(typed), contains('Pull-up'), reason: typed);
    }
    expect(search('squats').first, 'Back squat');
    expect(search('press bench').first, 'Bench press');
  });

  test('search ignores the muscle filter and covers equipment', () {
    expect(search('deadlift', muscle: Muscle.core).first, 'Deadlift');
    expect(search('kettlebell swing'), isNotEmpty);
    expect(search('machine legs'), contains('Leg press'));
  });

  test('search can find nothing', () => expect(search('zzz'), isEmpty));
}
