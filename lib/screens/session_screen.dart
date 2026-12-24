import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/session_controller.dart';
import '../models/session.dart';
import '../program_scope.dart';
import '../session_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/color_header.dart';
import '../widgets/counts.dart';
import '../widgets/dates.dart';
import '../widgets/history_loader.dart';
import 'exercise_screen.dart';
import 'set_form.dart';

/// A finished workout, set by set. Tapping a set corrects it.
class SessionScreen extends StatelessWidget {
  const SessionScreen({super.key, required this.sessionId});

  final String sessionId;

  static void open(BuildContext context, String sessionId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SessionScreen(sessionId: sessionId),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: HistoryLoader<Session?>(
      load: (sessions) => sessions.finished(sessionId),
      builder: (context, session) => session == null
          // Deleted: this screen is already on its way out.
          ? const SizedBox.expand()
          : _workout(context, session),
    ),
  );

  Widget _workout(BuildContext context, Session session) {
    final sessions = SessionScope.of(context);
    final minutes = math.max(1, session.summary.length.inMinutes);
    return Column(
      children: [
        ColorHeader(
          color: session.color,
          title: session.workoutName,
          subtitle:
              '${dateText(session.start)}, $minutes min, '
              '${count(session.loggedCount, 'set')}',
          corner: IconButton(
            tooltip: 'Delete workout',
            onPressed: () => _delete(context, sessions, session),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: session.color.onFill,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              24,
              12,
              24,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              for (final e in session.exercises)
                _Exercise(
                  exercise: e,
                  onEditSet: (i) => _editSet(context, sessions, session, e, i),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editSet(
    BuildContext context,
    SessionController sessions,
    Session session,
    SessionExercise exercise,
    int i,
  ) async {
    void save(List<LoggedSet> logged) => sessions.updateFinished(
      session.copyWith(
        exercises: [
          for (final e in session.exercises)
            e.id == exercise.id ? e.withLogged(logged) : e,
        ],
      ),
    );
    final set = exercise.logged[i];
    final edited = await showSetForm(
      context,
      title: 'Set ${i + 1}',
      submitLabel: 'Save set',
      initial: (kg: set.kg, reps: set.reps),
      onDelete: () => save([...exercise.logged]..removeAt(i)),
    );
    if (edited == null) return;
    save(
      [...exercise.logged]
        ..[i] = LoggedSet(kg: edited.kg, reps: edited.reps, at: set.at),
    );
  }

  void _delete(
    BuildContext context,
    SessionController sessions,
    Session session,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    sessions.deleteFinished(session.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${session.workoutName} deleted'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => sessions.updateFinished(session),
          ),
        ),
      );
  }
}

class _Exercise extends StatelessWidget {
  const _Exercise({required this.exercise, required this.onEditSet});

  final SessionExercise exercise;
  final ValueChanged<int> onEditSet;

  @override
  Widget build(BuildContext context) {
    final sets = exercise.logged;
    final name = Text(
      ProgramScope.of(context).nameOf(exercise.exerciseId) ?? exercise.name,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sets.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: name,
            ),
            Text('Skipped', style: Theme.of(context).textTheme.titleSmall),
          ] else ...[
            Semantics(
              button: true,
              child: InkWell(
                onTap: () => ExerciseScreen.open(context, exercise.exerciseId),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Expanded(child: name),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: GymColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, set) in sets.indexed)
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: GymColors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => onEditSet(i),
                    child: Text(
                      shortSetText(set),
                      semanticsLabel:
                          'Set ${i + 1}, ${setText(set.kg, set.reps)}',
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
