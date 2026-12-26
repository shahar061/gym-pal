import 'package:material_ui/material_ui.dart';

import 'account_scope.dart';
import 'data/account_controller.dart';
import 'data/pro_controller.dart';
import 'data/program_controller.dart';
import 'data/session_controller.dart';
import 'models/program.dart';
import 'pro_scope.dart';
import 'program_scope.dart';
import 'screens/account_sheet.dart';
import 'screens/history_screen.dart';
import 'screens/program_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/today_screen.dart';
import 'screens/train_screen.dart';
import 'session_scope.dart';
import 'theme/gym_theme.dart';
import 'widgets/message_view.dart';
import 'widgets/pill_nav.dart';
import 'widgets/save_failed_banner.dart';

/// Everything the app reads from storage when it opens.
typedef GymData = ({
  ProgramController program,
  SessionController sessions,
  AccountController account,
  ProController pro,
});

class GymPalApp extends StatefulWidget {
  const GymPalApp({super.key, required this.load});

  /// Opens what is saved. Called again if the user retries.
  final Future<GymData> Function() load;

  @override
  State<GymPalApp> createState() => _GymPalAppState();
}

class _GymPalAppState extends State<GymPalApp> {
  late Future<GymData> _loading = widget.load();

  void _retry() => setState(() {
    _loading = widget.load();
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loading,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data != null) {
          return ProgramScope(
            controller: data.program,
            child: SessionScope(
              controller: data.sessions,
              child: AccountScope(
                controller: data.account,
                child: ProScope(
                  controller: data.pro,
                  child: _app(const _Home()),
                ),
              ),
            ),
          );
        }
        final failed =
            snapshot.hasError &&
            snapshot.connectionState == ConnectionState.done;
        return _app(
          Scaffold(
            body: failed
                ? MessageView(
                    title: 'Gym pal didn’t open',
                    message:
                        'Your program and workouts are still saved on this '
                        'phone. Try again, or close the app and reopen it.',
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

/// The sign-in screen on the first start, and the tabs after that.
class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => AccountScope.of(context).askToSignIn
      ? const SignInScreen()
      : const HomeShell();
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
  late final AppLifecycleListener _lifecycle;
  ProgramChoice? _asked;

  @override
  void initState() {
    super.initState();
    // Another phone may have changed something meanwhile.
    _lifecycle = AppLifecycleListener(
      onResume: () => AccountScope.of(context).sync(),
    );
    // Closed in the middle of a workout: go straight back to it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && SessionScope.of(context).active != null) _train();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final choice = AccountScope.of(context).choice;
    if (choice == null || choice == _asked) return;
    _asked = choice;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showProgramChoice(context, choice);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _train() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const TrainScreen()));

  Future<void> _start(Workout workout) async {
    final sessions = SessionScope.of(context);
    if (sessions.active != null) return _train();
    await sessions.start(workout);
    if (mounted) _train();
  }

  void _open(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final controller = ProgramScope.of(context);
    final sessions = SessionScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (controller.saveFailed || sessions.saveFailed)
              const SaveFailedBanner(),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  TodayScreen(
                    program: controller.program,
                    sessions: sessions,
                    onStart: _start,
                    onResume: _train,
                    onOpenProgram: () => _open(_programTab),
                    corner: AccountScope.of(context).available
                        ? const AccountButton()
                        : null,
                  ),
                  const ProgramScreen(),
                  HistoryScreen(
                    today: DateTime.now(),
                    sessions: sessions.history,
                  ),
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
