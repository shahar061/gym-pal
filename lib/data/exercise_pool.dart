import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/exercise.dart';

/// The built-in exercises, with the usual gym lifts first.
Future<List<Exercise>> loadBuiltInExercises(AssetBundle bundle) async {
  final json = await bundle.loadString('assets/data/exercises.json');
  return [
    for (final e in jsonDecode(json) as List)
      Exercise.fromJson(e as Map<String, dynamic>),
  ];
}

/// The exercises in [pool] matching what was typed, or in [muscle] when nothing
/// was. Every typed word must start a word of the name, muscle or equipment.
List<Exercise> searchExercises(
  List<Exercise> pool, {
  required String query,
  required Muscle muscle,
}) {
  final words = _typedWords(query);
  if (words.isEmpty) return [...pool.where((e) => e.muscle == muscle)];
  final byName = <Exercise>[];
  final byDetails = <Exercise>[];
  for (final e in pool) {
    final name = _words(e.name);
    if (_matches(words, name)) {
      byName.add(e);
    } else if (_matches(words, [
      ...name,
      ..._words(e.muscle.label),
      ..._words(e.equipment),
    ])) {
      byDetails.add(e);
    }
  }
  return [...byName, ...byDetails];
}

bool _matches(List<String> typed, List<String> words) =>
    typed.every((t) => words.any((w) => w.startsWith(t)));

final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// The words someone typed, without a plural "s": "squats" finds "Back squat".
List<String> _typedWords(String text) => [
  for (final word in text.toLowerCase().split(_separators))
    if (word.isNotEmpty)
      word.length > 2 && word.endsWith('s')
          ? word.substring(0, word.length - 1)
          : word,
];

/// Hyphenated words count both apart and joined, so "pull up" and "pullup"
/// both find "Pull-up".
List<String> _words(String text) {
  final lower = text.toLowerCase();
  return [
    ...lower.split(_separators).where((w) => w.isNotEmpty),
    if (lower.contains('-'))
      ...lower.split(' ').map((w) => w.replaceAll('-', '')),
  ];
}
