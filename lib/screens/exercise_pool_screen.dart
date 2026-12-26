import 'package:material_ui/material_ui.dart';

import '../data/exercise_pool.dart';
import '../data/pro_controller.dart';
import '../data/program_controller.dart';
import '../models/exercise.dart';
import '../pro_scope.dart';
import '../program_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/form_sheet.dart';
import 'exercise_form.dart';
import 'exercise_screen.dart';
import 'limit_sheet.dart';

/// Picks exercises to add to a workout. Pops with the ones picked, in the order
/// they were tapped.
class ExercisePoolScreen extends StatefulWidget {
  const ExercisePoolScreen({super.key, required this.workoutName});

  final String workoutName;

  @override
  State<ExercisePoolScreen> createState() => _ExercisePoolScreenState();
}

class _ExercisePoolScreenState extends State<ExercisePoolScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _pickedIds = <String>[];
  Muscle _muscle = Muscle.chest;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _show({Muscle? muscle, String? query}) {
    setState(() {
      _muscle = muscle ?? _muscle;
      if (query != null) _search.text = query;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _toggle(Exercise e) => setState(() {
    if (!_pickedIds.remove(e.id)) _pickedIds.add(e.id);
  });

  @override
  Widget build(BuildContext context) {
    final controller = ProgramScope.of(context);
    final pool = controller.pool;
    final query = _search.text.trim();
    final found = searchExercises(pool, query: query, muscle: _muscle);
    // Looked up again on each build, so an exercise deleted here drops out.
    final byId = {for (final e in pool) e.id: e};
    final picked = [for (final id in _pickedIds) ?byId[id]];
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 24, 8),
              child: Row(
                children: [
                  const BackButton(color: GymColors.ink),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Add to ${widget.workoutName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(24),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                controller: _search,
                onChanged: (_) => _show(),
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontSize: 17, color: GymColors.ink),
                decoration: InputDecoration(
                  hintText: 'Search exercises',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: GymColors.ink,
                  ),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () => _show(query: ''),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: GymColors.ink,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                spacing: 8,
                children: [
                  for (final m in Muscle.values)
                    ChoicePill(
                      label: m.label,
                      selected: query.isEmpty && m == _muscle,
                      onTap: () => _show(muscle: m, query: ''),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: found.length + 1,
                itemBuilder: (context, i) {
                  if (i == found.length) {
                    return _CreateRow(
                      nothingFound: found.isEmpty,
                      onTap: () => _create(controller, query),
                    );
                  }
                  final e = found[i];
                  return _ExerciseRow(
                    exercise: e,
                    showMuscle: query.isNotEmpty,
                    picked: _pickedIds.contains(e.id),
                    onTap: () => _toggle(e),
                    onEdit: e.custom ? () => _edit(controller, e) : null,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: FilledButton(
                onPressed: picked.isEmpty
                    ? null
                    : () => Navigator.pop(context, picked),
                child: Text(
                  picked.isEmpty
                      ? 'Pick exercises to add'
                      : 'Add ${count(picked.length, 'exercise')}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _create(ProgramController controller, String query) async {
    final own = controller.pool.where((e) => e.custom).length;
    if (ProScope.of(context).limited && own >= ProController.freeExercises) {
      if (!await showLimit(context, ProLimit.exercises) || !mounted) return;
    }
    final details = await showExerciseForm(
      context,
      name: query,
      muscle: _muscle,
    );
    if (details == null || !mounted) return;
    final exercise = controller.createExercise(
      details.name,
      details.muscle,
      details.equipment,
    );
    _pickedIds.add(exercise.id);
    _show(muscle: exercise.muscle, query: '');
  }

  Future<void> _edit(ProgramController controller, Exercise e) async {
    final details = await showExerciseForm(
      context,
      name: e.name,
      muscle: e.muscle,
      equipment: e.equipment,
      onDelete: () {
        controller.updateCustomExercise(e.copyWith(archived: true));
        setState(() => _pickedIds.remove(e.id));
      },
    );
    if (details == null) return;
    controller.updateCustomExercise(
      e.copyWith(
        name: details.name,
        muscle: details.muscle,
        equipment: details.equipment,
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.exercise,
    required this.showMuscle,
    required this.picked,
    required this.onTap,
    required this.onEdit,
  });

  final Exercise exercise;
  final bool showMuscle;
  final bool picked;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (showMuscle) exercise.muscle.label,
      exercise.equipment,
      if (exercise.custom) 'yours',
    ].join(', ');
    return Row(
      children: [
        Expanded(
          child: Semantics(
            selected: picked,
            button: true,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 70),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exercise.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              details,
                              style: const TextStyle(
                                fontSize: 16,
                                color: GymColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _PickMark(picked: picked),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'About ${exercise.name}',
          onPressed: () => ExerciseScreen.open(context, exercise.id),
          icon: const Icon(Icons.info_outline_rounded, color: GymColors.ink),
        ),
        if (onEdit != null)
          IconButton(
            tooltip: 'Edit ${exercise.name}',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded, color: GymColors.ink),
          ),
      ],
    );
  }
}

class _PickMark extends StatelessWidget {
  const _PickMark({required this.picked});

  final bool picked;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: picked ? GymColors.red : GymColors.white,
    ),
    child: Icon(
      picked ? Icons.check_rounded : Icons.add_rounded,
      size: 22,
      color: picked ? GymColors.white : GymColors.ink,
    ),
  );
}

class _CreateRow extends StatelessWidget {
  const _CreateRow({required this.nothingFound, required this.onTap});

  final bool nothingFound;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          nothingFound
              ? 'No exercise matches that. Try another word, or create it.'
              : 'Can’t find yours?',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        FilledButton.icon(
          style: secondaryButtonStyle(),
          onPressed: onTap,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Create your own'),
        ),
      ],
    ),
  );
}
