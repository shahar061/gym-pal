import 'package:material_ui/material_ui.dart';

import 'data/program_controller.dart';
import 'program_scope.dart';
import 'screens/history_screen.dart';
import 'screens/program_screen.dart';
import 'screens/today_screen.dart';
import 'theme/gym_theme.dart';
import 'widgets/message_view.dart';
import 'widgets/pill_nav.dart';

class GymPalApp extends StatefulWidget {
  const GymPalApp({super.key, required this.load});

  /// Opens the saved program. Called again if the user retries.
  final Future<ProgramController> Function() load;

  @override
  State<GymPalApp> createState() => _GymPalAppState();
}

class _GymPalAppState extends State<GymPalApp> {
  late Future<ProgramController> _loading = widget.load();

  void _retry() => setState(() {
    _loading = widget.load();
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loading,
      builder: (context, snapshot) {
        final controller = snapshot.data;
        if (controller != null) {
          return ProgramScope(
            controller: controller,
            child: _app(const HomeShell()),
          );
        }
        final failed =
            snapshot.hasError &&
            snapshot.connectionState == ConnectionState.done;
        return _app(
          Scaffold(
            body: failed
                ? MessageView(
                    title: 'Your program didn’t open',
                    message:
                        'It is still saved on this phone. Try again, or close '
                        'the app and reopen it.',
                    actions: [
                      FilledButton(
                        onPressed: _retry,
                        child: const Text('Try again'),
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _app(Widget home) => MaterialApp(
    title: 'Gym pal',
    debugShowCheckedModeBanner: false,
    theme: gymTheme(),
    home: home,
  );
}

/// Holds the three main tabs and keeps each one's state while you switch.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _programTab = 1;

  int _tab = 0;

  void _open(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final controller = ProgramScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (controller.saveFailed) const _SaveFailedBanner(),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  TodayScreen(
                    program: controller.program,
                    onOpenProgram: () => _open(_programTab),
                  ),
                  const ProgramScreen(),
                  HistoryScreen(month: DateTime.now(), sessions: const []),
                ],
              ),
            ),
            PillNav(
              labels: const ['Today', 'Program', 'History'],
              selected: _tab,
              onSelected: _open,
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveFailedBanner extends StatelessWidget {
  const _SaveFailedBanner();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: GymColors.red,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: const Text(
          'Your last change isn’t saved. Check that your phone has free '
          'space, then make any change to try again.',
          style: TextStyle(fontSize: 16, color: GymColors.white),
        ),
      ),
    );
  }
}
