import 'package:material_ui/material_ui.dart';

import '../models/program.dart';
import '../theme/gym_theme.dart';
import '../widgets/loaded_bar.dart';

class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key, required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(program.name, style: displayStyle(38)),
          const SizedBox(height: 10),
          Text(
            'Runs in this order, then repeats',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 26),
          LoadedBar(workouts: program.workouts),
        ],
      ),
    );
  }
}
