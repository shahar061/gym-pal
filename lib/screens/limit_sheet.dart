import 'package:material_ui/material_ui.dart';

import '../data/pro_controller.dart';
import '../pro_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/form_sheet.dart';
import 'paywall_screen.dart';

/// What is free, and what Pro adds to it.
enum ProLimit {
  programs(
    'One program is free',
    'With Pro you can keep as many as you like and switch between them. '
        'Nothing you made is deleted.',
  ),
  workouts(
    '${ProController.freeWorkouts} workouts are free',
    'With Pro a program can have as many as you like. Your program stays as '
        'it is.',
  ),
  exercises(
    '${ProController.freeExercises} of your own are free',
    'With Pro you can create as many exercises as you like. The ones you have '
        'stay, and so does everything in the pool.',
  ),
  charts(
    '${ProController.freeMonths} months are free',
    'With Pro your charts and muscle weeks go back to your first workout. '
        'Every workout stays in your calendar either way.',
  );

  const ProLimit(this.title, this.text);

  final String title;
  final String text;
}

/// Says that a free limit was reached. Returns true when Pro is on afterwards.
Future<bool> showLimit(BuildContext context, ProLimit limit) async {
  final see = await showFormSheet<bool>(
    context,
    Builder(
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(limit.title, style: displayStyle(28)),
          const SizedBox(height: 10),
          Text(limit.text, style: Theme.of(sheet).textTheme.bodyLarge),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(sheet).pop(true),
            child: const Text('See Gym Pal Pro'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(sheet).pop(),
            child: const Text('Not now'),
          ),
        ],
      ),
    ),
  );
  if (see != true || !context.mounted) return false;
  await PaywallScreen.open(context);
  return context.mounted && !ProScope.of(context).limited;
}
