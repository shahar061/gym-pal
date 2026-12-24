import 'package:material_ui/material_ui.dart';

import '../models/program.dart';
import '../theme/gym_theme.dart';
import 'counts.dart';

/// A program drawn as an upright bar with one slab per workout. Drag a slab by
/// its handle to change the order.
class LoadedBar extends StatelessWidget {
  const LoadedBar({
    super.key,
    required this.workouts,
    required this.onOpen,
    required this.onMove,
    required this.onAdd,
  });

  final List<Workout> workouts;
  final ValueChanged<Workout> onOpen;
  final void Function(int from, int to) onMove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned(
          top: 0,
          bottom: 0,
          child: SizedBox(
            width: 22,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: GymColors.steel,
                borderRadius: BorderRadius.all(Radius.circular(11)),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: Column(
            children: [
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: workouts.length,
                onReorderItem: onMove,
                proxyDecorator: (child, _, _) =>
                    Material(color: Colors.transparent, child: child),
                itemBuilder: (context, i) => Padding(
                  key: ValueKey(workouts[i].id),
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _Slab(
                    workout: workouts[i],
                    index: i,
                    onTap: () => onOpen(workouts[i]),
                  ),
                ),
              ),
              FilledButton.icon(
                style: secondaryButtonStyle(),
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add workout'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Slab extends StatelessWidget {
  const _Slab({
    required this.workout,
    required this.index,
    required this.onTap,
  });

  final Workout workout;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = workout.color;
    return Material(
      color: color.fill,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 124),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 16, 0, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        workout.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: displayStyle(
                          workout.name.length > 10 ? 26 : 36,
                          color: color.onFill,
                        ),
                      ),
                      Text(
                        workoutCounts(workout),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: color.onFill,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DragHandle(
                index: index,
                label: 'Move ${workout.name}',
                color: color.onFill,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The grip that drags a row of a [ReorderableListView].
class DragHandle extends StatelessWidget {
  const DragHandle({
    super.key,
    required this.index,
    required this.label,
    this.color = GymColors.muted,
  });

  final int index;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: label,
      child: SizedBox.square(
        dimension: 56,
        child: Icon(Icons.drag_handle_rounded, color: color),
      ),
    ),
  );
}
