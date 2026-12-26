import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/next_weight.dart';
import '../models/program.dart';
import '../models/session.dart';
import '../models/warm_up.dart';
import '../widgets/counts.dart';
import 'rest_alert.dart';
import 'saver.dart';
import 'session_store.dart';

/// Holds the workout being done and the finished ones. Every logged set is
/// written to the [SessionStore] right away, so nothing is lost if the app
/// closes.
class SessionController extends ChangeNotifier {
  SessionController._(
    this._store,
    this._alert,
    this._active,
    this._history,
    this._recent,
  );

  static Future<SessionController> load(
    SessionStore store,
    RestAlert alert,
  ) async {
    final active = await store.loadActive();
    return SessionController._(
      store,
      alert,
      active,
      await store.loadSummaries(),
      active == null ? const {} : await store.recentSets(_exerciseIds(active)),
    );
  }

  static const _uuid = Uuid();

  /// After this long without a set, the workout is taken to have ended at the
  /// last one: you forgot to press Finish.
  static const _forgotten = Duration(minutes: 30);

  final SessionStore _store;
  final RestAlert _alert;
  Session? _active;
  List<SessionSummary> _history;
  Map<String, List<List<LoggedSet>>> _recent;
  String? _chosenWorkoutId;
  bool _starting = false;

  /// The workout being done.
  Session? get active => _active;

  /// Finished workouts, newest first.
  List<SessionSummary> get history => _history;

  // Which workout is next

  /// Workouts in the order they come up, the next one first. Ones without
  /// exercises are left out.
  List<Workout> upcoming(Program? program) {
    final all = [
      for (final w in program?.workouts ?? const <Workout>[])
        if (w.exercises.isNotEmpty) w,
    ];
    if (all.isEmpty) return all;
    var next = all.indexWhere((w) => w.id == _chosenWorkoutId);
    if (next == -1) {
      // Position in the whole program, so that a workout which lost its
      // exercises still counts as the last one done.
      final order = [for (final w in program!.workouts) w.id];
      final last = _history
          .map((s) => order.indexOf(s.workoutId))
          .where((i) => i != -1)
          .firstOrNull;
      next = last == null
          ? 0
          : all.indexWhere((w) => order.indexOf(w.id) > last);
      if (next == -1) next = 0;
    }
    return [...all.skip(next), ...all.take(next)];
  }

  /// Puts [workoutId] first, until a workout is finished.
  void choose(String workoutId) {
    _chosenWorkoutId = workoutId;
    notifyListeners();
  }

  // Doing a workout

  Future<void> start(Workout workout) async {
    if (_active != null || _starting) return;
    _starting = true;
    final session = Session(
      id: _uuid.v4(),
      workoutId: workout.id,
      workoutName: workout.name,
      color: workout.color,
      start: clock.now(),
      exercises: [
        for (final e in workout.exercises)
          SessionExercise.fromPlan(_uuid.v4(), e),
      ],
    );
    try {
      _recent = await _store.recentSets(_exerciseIds(session));
    } catch (error, stack) {
      // Last time's numbers are a help, not a reason to stop a workout.
      _recent = const {};
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'gym_pal'),
      );
    } finally {
      _starting = false;
    }
    _setActive(
      session.copyWith(currentId: () => session.exercises.firstOrNull?.id),
    );
  }

  /// The sets of the last finished workout with this exercise.
  List<LoggedSet> lastTime(SessionExercise e) =>
      _recent[e.exerciseId]?.firstOrNull ?? const [];

  /// Whether to work out the next weight and warm-up sets, which is part of
  /// Pro. Without it, last time's sets are repeated.
  bool get coaching => _coaching;
  bool _coaching = true;
  set coaching(bool on) {
    if (on == _coaching) return;
    _coaching = on;
    notifyListeners();
  }

  /// What to lift this time, or null when there is nothing to go on.
  NextWeight? next(SessionExercise e) =>
      coaching ? NextWeight.after(e, _recent[e.exerciseId] ?? const []) : null;

  /// Exercises of this workout that repeat last time's weight instead.
  final _repeating = <String>{};

  bool isRepeating(SessionExercise e) => _repeating.contains(e.id);

  /// Follows [next] or repeats last time's weight.
  void followNext(SessionExercise e, bool follow) {
    follow ? _repeating.remove(e.id) : _repeating.add(e.id);
    notifyListeners();
  }

  /// How many warm-up sets are done, by exercise of this workout. Not saved:
  /// they don't count, and after a restart they can be skipped.
  final _warmedUp = <String, int>{};

  /// The warm-up sets before the first set of [e] and how many are done. Null
  /// when there are none, or none left.
  ({List<WarmUpSet> sets, int done})? warmUp(SessionExercise e) {
    if (!coaching || !e.usesBarbell || e.logged.isNotEmpty) return null;
    final sets = warmUpFor(suggestion(e).kg);
    final done = _warmedUp[e.id] ?? 0;
    return done < sets.length ? (sets: sets, done: done) : null;
  }

  void warmUpSetDone(SessionExercise e) {
    final warmUp = this.warmUp(e);
    if (warmUp == null) return;
    final done = warmUp.done + 1;
    if (done == warmUp.sets.length) return skipWarmUp(e);
    _warmedUp[e.id] = done;
    notifyListeners();
  }

  /// Goes on to the first real set. The warm-up stays over, also when another
  /// weight is chosen.
  void skipWarmUp(SessionExercise e) {
    _warmedUp[e.id] = LoggedSet.maxReps;
    notifyListeners();
  }

  /// Last time's set at the same place, or its last one if there were fewer.
  LoggedSet? lastTimeSet(SessionExercise e) {
    final sets = lastTime(e);
    if (sets.isEmpty) return null;
    return sets[e.logged.length.clamp(0, sets.length - 1)];
  }

  /// What the log screen starts at for the next set.
  ({double kg, int reps}) suggestion(SessionExercise e) {
    if (e.logged.isEmpty && !isRepeating(e)) {
      if (next(e) case final next?) return (kg: next.kg, reps: next.reps);
    }
    final from = e.logged.lastOrNull ?? lastTimeSet(e);
    if (from != null) return (kg: from.kg, reps: from.reps);
    return (kg: e.usesBarbell ? barKg : 0, reps: e.maxReps);
  }

  void logSet(double kg, int reps) {
    final session = _active!;
    final done = session.current!;
    final now = clock.now();
    final exercises = _replace(
      done.withLogged([...done.logged, LoggedSet(kg: kg, reps: reps, at: now)]),
    );
    final next = _nextAfter(done.id, exercises);
    _setActive(
      session.copyWith(
        exercises: exercises,
        currentId: () => next,
        rest: () => next == null || done.rest == Duration.zero
            ? null
            : Rest(end: now.add(done.rest), total: done.rest),
      ),
    );
    _alerts.save();
    if (_active!.rest != null) checkAlerts();
  }

  /// Stays on the exercise until its planned sets are done, then goes to the
  /// next one with sets left, starting over from the top at the end.
  static String? _nextAfter(String id, List<SessionExercise> all) {
    final i = all.indexWhere((e) => e.id == id);
    return [
      ...all.skip(i),
      ...all.take(i),
    ].where((e) => !e.done).firstOrNull?.id;
  }

  void editSet(String exerciseId, int index, double kg, int reps) =>
      _editLogged(
        exerciseId,
        (sets) =>
            sets[index] = LoggedSet(kg: kg, reps: reps, at: sets[index].at),
      );

  void deleteSet(String exerciseId, int index) {
    _editLogged(exerciseId, (sets) => sets.removeAt(index));
    // After the last set there is no current exercise. Now there is one again.
    if (_active!.currentId == null && !_active!.allDone) select(exerciseId);
  }

  void _editLogged(String id, void Function(List<LoggedSet> sets) edit) {
    final exercise = _active!.exercises.firstWhere((e) => e.id == id);
    final sets = [...exercise.logged];
    edit(sets);
    _setActive(
      _active!.copyWith(exercises: _replace(exercise.withLogged(sets))),
    );
    _refreshAlert();
  }

  /// Goes to an exercise, also one that is done, to add a set to it.
  void select(String exerciseId) {
    _setActive(_active!.copyWith(currentId: () => exerciseId));
    _refreshAlert();
  }

  List<SessionExercise> _replace(SessionExercise exercise) => [
    for (final e in _active!.exercises) e.id == exercise.id ? exercise : e,
  ];

  // Rest

  void adjustRest(Duration by) {
    final rest = _active?.rest;
    if (rest == null) return;
    final left = rest.left(clock.now()) + by;
    if (left <= Duration.zero) return skipRest();
    _setActive(
      _active!.copyWith(
        rest: () => Rest(
          end: rest.end.add(by),
          total: left > rest.total ? left : rest.total,
        ),
      ),
    );
    _alerts.save();
  }

  void skipRest() {
    restOver();
    _alerts.save();
  }

  /// The rest ran out. The alert stays: it is what tells you.
  void restOver() {
    if (_active?.rest == null) return;
    _setActive(_active!.copyWith(rest: () => null));
  }

  bool _alertsOff = false;

  /// True when a rest would end without an alert.
  bool get alertsOff => _alertsOff;

  late final _alerts = Saver(write: _writeAlert, onChanged: () {});

  /// Updates the alert's text while a rest is going on.
  void _refreshAlert() {
    if (_resting) _alerts.save();
  }

  bool get _resting =>
      (_active?.rest?.left(clock.now()) ?? Duration.zero) > Duration.zero;

  Future<void> _writeAlert() async {
    final session = _active;
    final next = session?.current;
    if (!_resting || next == null) return _alert.cancel();
    await _alert.schedule(session!.rest!.end, next: nextSetText(next));
  }

  /// "Bench press, 82.5 kg for 8 reps"
  String nextSetText(SessionExercise e) {
    if (warmUp(e) case final warmUp?) {
      final set = warmUp.sets[warmUp.done];
      return '${e.name}, warm up with ${setText(set.kg, set.reps)}';
    }
    final set = suggestion(e);
    return '${e.name}, ${setText(set.kg, set.reps)}';
  }

  /// Looks at the phone's settings again, which can change at any time.
  Future<void> checkAlerts() async => _setAlertsOff(!await _alert.isAllowed());

  Future<void> turnOnAlerts() async {
    _setAlertsOff(!await _alert.askPermission());
    _refreshAlert();
  }

  void _setAlertsOff(bool off) {
    if (off == _alertsOff) return;
    _alertsOff = off;
    notifyListeners();
  }

  // Ending a workout

  /// Moves the workout to history and returns it.
  FinishedWorkout finish() {
    final session = _active!;
    final now = clock.now();
    final last = session.lastLoggedAt;
    final finished = session.copyWith(
      end: last != null && now.difference(last) > _forgotten ? last : now,
      currentId: () => null,
      rest: () => null,
    );
    final result = FinishedWorkout(finished, _recent);
    _history = [finished.summary, ..._history];
    _chosenWorkoutId = null;
    _active = null;
    _save(finished.id, finished);
    _alerts.save();
    return result;
  }

  /// Throws the workout away. Give what it returns to [restore] to undo.
  Session discard() {
    final session = _active!;
    _active = null;
    _save(session.id, null);
    _alerts.save();
    return session;
  }

  void restore(Session session) {
    if (_active != null) return;
    _setActive(session);
    _refreshAlert();
  }

  // Looking back

  /// A finished workout with its sets, or null if it was deleted.
  Future<Session?> finished(String id) async {
    await _saver.idle;
    return _unsaved.containsKey(id) ? _unsaved[id] : _store.loadSession(id);
  }

  /// Every exercise ever logged, the last done first.
  Future<List<ExerciseHistory>> exercises() async {
    await _saver.idle;
    return _store.loadExercises();
  }

  /// Saves a finished workout after its sets were corrected. Also brings back
  /// one that was deleted.
  void updateFinished(Session session) {
    _history = [
      for (final s in _history)
        if (s.id != session.id) s,
      session.summary,
    ]..sort((a, b) => b.start.compareTo(a.start));
    _save(session.id, session);
    _refreshLastTime();
  }

  void deleteFinished(String id) {
    _history = [
      for (final s in _history)
        if (s.id != id) s,
    ];
    _save(id, null);
    _refreshLastTime();
  }

  /// The workout going on may show numbers from the one that changed.
  Future<void> _refreshLastTime() async {
    final session = _active;
    if (session == null) return;
    await _saver.idle;
    final sets = await _store.recentSets(_exerciseIds(session));
    if (_active?.id != session.id) return;
    _recent = sets;
    notifyListeners();
  }

  // Saving

  late final _saver = Saver(
    write: _write,
    onChanged: notifyListeners,
    onSaved: () => onSaved?.call(),
  );

  /// Null for a workout to delete.
  final _unsaved = <String, Session?>{};

  /// Called after changes have reached storage.
  VoidCallback? onSaved;

  /// True when the last change is on screen but not in storage.
  bool get saveFailed => _saver.failed;

  void _setActive(Session session) {
    _active = session;
    _save(session.id, session);
  }

  void _save(String id, Session? session) {
    _unsaved[id] = session;
    notifyListeners();
    _saver.save();
  }

  Future<void> _write() async {
    for (final MapEntry(key: id, value: session) in [..._unsaved.entries]) {
      session == null
          ? await _store.deleteSession(id)
          : await _store.saveSession(session);
      if (identical(_unsaved[id], session)) _unsaved.remove(id);
    }
  }

  /// Completes once everything so far has been written or has failed.
  Future<void> get saved async {
    await _saver.idle;
    await _alerts.idle;
  }

  /// Shows the finished workouts in storage, after a sync has added some. Does
  /// nothing if one is finished meanwhile.
  Future<void> reload() async {
    final before = _history;
    final history = await _store.loadSummaries();
    if (!identical(before, _history)) return;
    _history = history;
    notifyListeners();
  }

  /// Lets go of the workout being done, after storage has been emptied.
  void forgetActive() {
    _active = null;
    _chosenWorkoutId = null;
    _alerts.save();
    notifyListeners();
  }

  static Set<String> _exerciseIds(Session s) => {
    for (final e in s.exercises) e.exerciseId,
  };
}

/// A finished workout next to what was lifted the time before.
class FinishedWorkout {
  const FinishedWorkout(this.session, this._recent);

  final Session session;
  final Map<String, List<List<LoggedSet>>> _recent;

  /// What to lift the next time.
  NextWeight? next(SessionExercise e) =>
      NextWeight.after(e, [e.logged, ...?_recent[e.exerciseId]]);

  /// "2.5 kg more than last time", or null when it wasn't more.
  String? progress(SessionExercise e) {
    final now = LoggedSet.best(e.logged);
    final before = LoggedSet.best(
      _recent[e.exerciseId]?.firstOrNull ?? const [],
    );
    if (now == null || before == null || !now.beats(before)) return null;
    return now.kg > before.kg
        ? '${kgText(now.kg - before.kg)} kg more than last time'
        : '${count(now.reps - before.reps, 'rep')} more than last time';
  }
}
