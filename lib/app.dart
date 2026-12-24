import 'package:material_ui/material_ui.dart';

import 'data/starter_program.dart';
import 'screens/history_screen.dart';
import 'screens/program_screen.dart';
import 'screens/today_screen.dart';
import 'theme/gym_theme.dart';
import 'widgets/pill_nav.dart';

class GymPalApp extends StatelessWidget {
  const GymPalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gym pal',
      debugShowCheckedModeBanner: false,
      theme: gymTheme(),
      home: const HomeShell(),
    );
  }
}

/// Holds the three main tabs and keeps each one's state while you switch.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  const TodayScreen(program: starterProgram),
                  const ProgramScreen(program: starterProgram),
                  HistoryScreen(month: DateTime.now(), sessions: const []),
                ],
              ),
            ),
            PillNav(
              labels: const ['Today', 'Program', 'History'],
              selected: _tab,
              onSelected: (tab) => setState(() => _tab = tab),
            ),
          ],
        ),
      ),
    );
  }
}
