import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/session_controller.dart';
import '../models/next_weight.dart';
import '../models/session.dart';
import '../program_scope.dart';
import '../session_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/barbell.dart';
import '../widgets/counts.dart';
import '../widgets/form_sheet.dart';
import '../widgets/lifter.dart';
import '../widgets/lifter_motions.dart';
import '../widgets/save_failed_banner.dart';
import 'done_screen.dart';
import 'exercise_screen.dart';
import 'next_weight_sheet.dart';
import 'rest_view.dart';
import 'set_form.dart';
import 'warm_up_view.dart';

/// The workout being done: log a set, rest, repeat.
class TrainScreen extends StatefulWidget {
  const TrainScreen({super.key});

  @override
  State<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends State<TrainScreen> {
  late final AppLifecycleListener _lifecycle;
  late SessionController _sessions;

  /// Still shown while this screen slides away after the workout has ended.
  late Session _session;

  @override
  void initState() {
    super.initState();
    // Alerts may have been switched on or off in the phone's settings.
    _lifecycle = AppLifecycleListener(onResume: () => _sessions.checkAlerts());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sessions = SessionScope.of(context);
    _session = _sessions.active ?? _session;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _session.color;
    final current = _session.current;
    final rest = _session.rest;
    final resting =
        rest != null &&
        current != null &&
        rest.left(clock.now()) > Duration.zero;
    final warmUp = current == null ? null : _sessions.warmUp(current);
    return AnnotatedRegion(
      value: color.onFill == GymColors.white && !resting
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: color.fill,
        body: Column(
          children: [
            if (_sessions.saveFailed)
              const ColoredBox(
                color: GymColors.ink,
                child: SafeArea(bottom: false, child: SaveFailedBanner()),
              ),
            Expanded(
              child: resting
                  ? RestView(
                      rest: rest,
                      color: color,
                      next: current,
                      onChangeExercise: _pickExercise,
                    )
                  : SafeArea(
                      top: !_sessions.saveFailed,
                      child: current == null
                          ? _allDone()
                          : warmUp != null
                          ? WarmUpView(
                              exercise: current,
                              sets: warmUp.sets,
                              done: warmUp.done,
                              color: color,
                              onFinish: _finish,
                              onChangeExercise: _pickExercise,
                            )
                          : _LogView(
                              // Starts over from the suggestion at every set.
                              key: ValueKey(
                                '${current.id} ${current.logged.length}',
                              ),
                              exercise: current,
                              color: color,
                              onFinish: _finish,
                              onChangeExercise: _pickExercise,
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _allDone() => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 48)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 48, bottom: 24),
              child: Text(
                'That was the last set',
                style: displayStyle(48, color: _session.color.onFill),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: _session.color.onFill,
                  ),
                  onPressed: _pickExercise,
                  child: const Text('Add or change a set'),
                ),
                FilledButton(
                  style: bigButtonStyle,
                  onPressed: _finish,
                  child: const Text(
                    'See your workout',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _pickExercise() async {
    final id = await showFormSheet<String>(
      context,
      Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Go to exercise', style: displayStyle(28)),
            const SizedBox(height: 10),
            for (final e in _session.exercises)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 64,
                selected: e.id == _session.currentId,
                selectedColor: GymColors.ink,
                title: Text(
                  e.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: e.id == _session.currentId
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  '${e.logged.length} of ${count(e.sets, 'set')} logged',
                  style: const TextStyle(fontSize: 16, color: GymColors.muted),
                ),
                trailing: e.done
                    ? const Icon(Icons.check_rounded, semanticLabel: 'Done')
                    : null,
                onTap: () => Navigator.of(context).pop(e.id),
              ),
          ],
        ),
      ),
    );
    if (id != null && _sessions.active != null) _sessions.select(id);
  }

  Future<void> _finish() async {
    if (_session.allDone) return _showDone();
    final logged = _session.loggedCount;
    final choice = await showFormSheet<bool>(
      context,
      Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              logged == 0 ? 'Nothing logged yet' : 'Finish early?',
              style: displayStyle(28),
            ),
            const SizedBox(height: 10),
            Text(
              logged == 0
                  ? 'There is no workout to save. You can discard this one.'
                  : 'You logged $logged of '
                        '${count(_session.plannedCount, 'set')}. They are '
                        'saved either way, unless you discard the workout.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            if (logged > 0)
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Finish workout'),
              ),
            const SizedBox(height: 8),
            FilledButton(
              style: secondaryButtonStyle(),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Keep going'),
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: GymColors.redText),
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Discard workout'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted || _sessions.active == null) return;
    choice ? _showDone() : _discard();
  }

  void _showDone() {
    final finished = _sessions.finish();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => DoneScreen(finished: finished)),
    );
  }

  void _discard() {
    final sessions = _sessions;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    final discarded = sessions.discard();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Workout discarded'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => sessions.restore(discarded),
          ),
        ),
      );
  }
}

/// The main button while training.
final bigButtonStyle = FilledButton.styleFrom(
  backgroundColor: GymColors.ink,
  foregroundColor: GymColors.white,
  minimumSize: const Size.fromHeight(76),
  textStyle: displayStyle(24),
);

class _LogView extends StatefulWidget {
  const _LogView({
    super.key,
    required this.exercise,
    required this.color,
    required this.onFinish,
    required this.onChangeExercise,
  });

  final SessionExercise exercise;
  final PlateColor color;
  final VoidCallback onFinish;
  final VoidCallback onChangeExercise;

  @override
  State<_LogView> createState() => _LogViewState();
}

class _LogViewState extends State<_LogView> {
  SetValues? _changed;

  SessionExercise get _exercise => widget.exercise;
  Color get _ink => widget.color.onFill;

  @override
  Widget build(BuildContext context) {
    final sessions = SessionScope.of(context);
    final set = _changed ?? sessions.suggestion(_exercise);
    final number = _exercise.logged.length + 1;
    final last = sessions.lastTimeSet(_exercise);
    // Takes the place of last time's set. Later sets go on from the first one.
    final next = _exercise.logged.isEmpty ? sessions.next(_exercise) : null;
    final body = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: _ink,
    );
    final step = _exercise.weightStep;
    final motion = motions[_exercise.exerciseId];
    final known = ProgramScope.of(context).exercise(_exercise.exerciseId);
    return LayoutBuilder(
      builder: (context, box) {
        // Short phones get smaller numbers instead of scrolling.
        final short = box.maxHeight < 680;
        return Column(
          children: [
            TrainHeader(
              label: number > _exercise.sets
                  ? 'Extra set'
                  : 'Set $number of ${_exercise.sets}',
              color: _ink,
              onFinish: widget.onFinish,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ExerciseButton(
                                name: _exercise.name,
                                size: 32,
                                color: _ink,
                                onTap: widget.onChangeExercise,
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  4,
                                  24,
                                  0,
                                ),
                                child: next != null
                                    ? Align(
                                        alignment: Alignment.centerLeft,
                                        child: _NextPill(
                                          next: next,
                                          repeating: sessions.isRepeating(
                                            _exercise,
                                          ),
                                          onTap: () => _explain(next),
                                        ),
                                      )
                                    : Text(
                                        last == null
                                            ? 'No sets from before'
                                            : 'Last time: '
                                                  '${setText(last.kg, last.reps)}',
                                        style: body,
                                      ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                  left: 24,
                                  top: short ? 6 : 18,
                                ),
                                child: _exercise.usesBarbell
                                    ? Barbell(
                                        kg: set.kg,
                                        color: widget.color,
                                        height: short ? 60 : 112,
                                      )
                                    : Text(
                                        _gear(_exercise.equipment),
                                        style: body,
                                      ),
                              ),
                            ],
                          ),
                          // Takes the room that is left, if any.
                          if (!short && motion != null && known != null)
                            Expanded(
                              child: Semantics(
                                button: true,
                                label: 'How to do it',
                                child: InkWell(
                                  onTap: () =>
                                      ExerciseScreen.open(context, known.id),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 8,
                                    ),
                                    child: LifterOnColor(
                                      key: ValueKey(known.id),
                                      motion: motion,
                                      exercise: known,
                                      color: widget.color,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                            child: Column(
                              spacing: short ? 6 : 14,
                              children: [
                                _Number(
                                  label: 'kg',
                                  value: kgText(set.kg),
                                  color: _ink,
                                  compact: short,
                                  onType: () => _type(set),
                                  onLess: set.kg <= 0
                                      ? null
                                      : () => _change(
                                          kg: math.max(0, set.kg - step),
                                          from: set,
                                        ),
                                  onMore: set.kg >= LoggedSet.maxKg
                                      ? null
                                      : () => _change(
                                          kg: math.min(
                                            LoggedSet.maxKg,
                                            set.kg + step,
                                          ),
                                          from: set,
                                        ),
                                ),
                                _Number(
                                  label: 'reps',
                                  value: '${set.reps}',
                                  color: _ink,
                                  compact: short,
                                  onType: () => _type(set, startAtReps: true),
                                  onLess: set.reps <= 1
                                      ? null
                                      : () => _change(
                                          reps: set.reps - 1,
                                          from: set,
                                        ),
                                  onMore: set.reps >= LoggedSet.maxReps
                                      ? null
                                      : () => _change(
                                          reps: set.reps + 1,
                                          from: set,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _SetChips(exercise: _exercise, color: widget.color),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: FilledButton(
                style: bigButtonStyle,
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  sessions.logSet(set.kg, set.reps);
                },
                child: const Text('Log set'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _change({double? kg, int? reps, required SetValues from}) => setState(
    () => _changed = (
      // Steps of 2.5 can't build up a rounding error this way.
      kg: kg == null ? from.kg : (kg * 100).round() / 100,
      reps: reps ?? from.reps,
    ),
  );

  Future<void> _type(SetValues set, {bool startAtReps = false}) async {
    final typed = await showSetForm(
      context,
      title: _exercise.name,
      submitLabel: 'Use this',
      initial: set,
      startAtReps: startAtReps,
    );
    if (typed != null && mounted) setState(() => _changed = typed);
  }

  Future<void> _explain(NextWeight next) async {
    final sessions = SessionScope.of(context);
    final follow = await showNextWeight(context, _exercise, next);
    if (follow == null || !mounted) return;
    setState(() => _changed = null);
    sessions.followNext(_exercise, follow);
  }

  static String _gear(String equipment) => switch (equipment) {
    'Dumbbells' => 'Weight of each dumbbell',
    'Kettlebell' => 'Weight of the kettlebell',
    'Cable' || 'Machine' => 'Weight on the stack',
    'EZ bar' => 'Weight with the bar',
    'Bodyweight' => 'Added weight, 0 for just your body',
    _ => 'Weight you use, 0 for none',
  };
}

/// What to do compared to last time. Tap it to see why.
class _NextPill extends StatelessWidget {
  const _NextPill({
    required this.next,
    required this.repeating,
    required this.onTap,
  });

  final NextWeight next;

  /// Last time's weight was chosen instead.
  final bool repeating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final change = '${kgText(next.change)} kg';
    return FilledButton(
      style: secondaryButtonStyle().copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.fromLTRB(18, 6, 12, 6),
        ),
      ),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Flexible(
            child: Text(
              repeating
                  ? 'Suggested: ${kgText(next.kg)} kg'
                  : switch (next.step) {
                      NextStep.more => '$change more than last time',
                      NextStep.less => '$change less than last time',
                      NextStep.same when next.kg == 0 =>
                        'Aim for ${count(next.reps, 'rep')}',
                      NextStep.same => 'Same weight, aim for ${next.reps}',
                    },
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const Icon(Icons.expand_more_rounded, size: 22),
        ],
      ),
    );
  }
}

/// Which set this is, and the way out.
class TrainHeader extends StatelessWidget {
  const TrainHeader({
    super.key,
    required this.label,
    required this.color,
    required this.onFinish,
  });

  final String label;
  final Color color;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 8, 10, 0),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: color),
          onPressed: onFinish,
          child: const Text('Finish'),
        ),
      ],
    ),
  );
}

/// The exercise's name. Opens the list of exercises.
class ExerciseButton extends StatelessWidget {
  const ExerciseButton({
    super.key,
    required this.name,
    required this.size,
    required this.color,
    required this.onTap,
  });

  final String name;
  final double size;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$name, change exercise',
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            spacing: 6,
            children: [
              Flexible(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    name.length > 16 ? size * 0.75 : size,
                    color: color,
                  ),
                ),
              ),
              Icon(Icons.expand_more_rounded, color: color, size: 28),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A big number with buttons to change it. Tap the number to type it.
class _Number extends StatelessWidget {
  const _Number({
    required this.label,
    required this.value,
    required this.color,
    required this.compact,
    required this.onType,
    required this.onLess,
    required this.onMore,
  });

  final String label;
  final String value;
  final Color color;
  final bool compact;
  final VoidCallback onType;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 16,
    children: [
      Expanded(
        child: Semantics(
          button: true,
          liveRegion: true,
          label: '$value $label, type it',
          excludeSemantics: true,
          onTap: onType,
          child: InkWell(
            onTap: onType,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    textScaler: TextScaler.noScaling,
                    style: displayStyle(compact ? 58 : 88, color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      Column(
        spacing: 2,
        children: [
          _button('$label: more', Icons.add_rounded, onMore, top: true),
          _button('$label: less', Icons.remove_rounded, onLess, top: false),
        ],
      ),
    ],
  );

  Widget _button(
    String tooltip,
    IconData icon,
    VoidCallback? onTap, {
    required bool top,
  }) {
    const round = Radius.circular(28);
    const flat = Radius.circular(6);
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        fixedSize: Size(60, compact ? 48 : 56),
        backgroundColor: GymColors.white,
        foregroundColor: GymColors.ink,
        disabledBackgroundColor: GymColors.white.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: top ? round : flat,
            bottom: top ? flat : round,
          ),
        ),
      ),
      icon: Icon(icon, size: 28),
    );
  }
}

/// One pill per set. Tap a logged one to change it.
class _SetChips extends StatefulWidget {
  const _SetChips({required this.exercise, required this.color});

  final SessionExercise exercise;
  final PlateColor color;

  @override
  State<_SetChips> createState() => _SetChipsState();
}

class _SetChipsState extends State<_SetChips> {
  ScrollController? _scroll;

  SessionExercise get exercise => widget.exercise;
  PlateColor get color => widget.color;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logged = exercise.logged;
    final n = math.max(exercise.sets, logged.length + 1);
    return SizedBox(
      height: 48,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = math.max(84.0, (box.maxWidth - 48 - 8 * (n - 1)) / n);
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            // Bring the current set into view when there are many.
            controller: _scroll ??= ScrollController(
              initialScrollOffset: math.max(
                0,
                math.min(
                  (width + 8) * (logged.length - 1),
                  (width + 8) * n - 8 + 48 - box.maxWidth,
                ),
              ),
            ),
            itemCount: n,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) => SizedBox(
              width: width,
              child: i < logged.length
                  ? _logged(context, i)
                  : Center(
                      child: _pill(
                        i == logged.length ? 'Now' : '${i + 1}',
                        now: i == logged.length,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _logged(BuildContext context, int i) {
    final set = exercise.logged[i];
    return Semantics(
      button: true,
      label: 'Set ${i + 1}, ${setText(set.kg, set.reps)}, change',
      excludeSemantics: true,
      onTap: () => _edit(context, i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _edit(context, i),
        child: Center(
          child: _pill(
            set.kg == 0
                ? count(set.reps, 'rep')
                : '${kgText(set.kg)} × ${set.reps}',
            filled: true,
          ),
        ),
      ),
    );
  }

  Widget _pill(String text, {bool filled = false, bool now = false}) =>
      Container(
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: filled ? GymColors.white : null,
          borderRadius: BorderRadius.circular(20),
          border: now ? Border.all(color: color.onFill, width: 2) : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: filled ? GymColors.ink : color.onFill,
            ),
          ),
        ),
      );

  Future<void> _edit(BuildContext context, int i) async {
    final sessions = SessionScope.of(context);
    final set = exercise.logged[i];
    final edited = await showSetForm(
      context,
      title: 'Set ${i + 1}',
      submitLabel: 'Save set',
      initial: (kg: set.kg, reps: set.reps),
      onDelete: () => sessions.deleteSet(exercise.id, i),
    );
    if (edited == null) return;
    sessions.editSet(exercise.id, i, edited.kg, edited.reps);
  }
}
