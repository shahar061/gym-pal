import 'package:material_ui/material_ui.dart';

import '../account_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/google_button.dart';
import '../widgets/plate.dart';

/// The first screen of a new phone.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          // Shorter screens get smaller plates, so they stay above the words.
          final scale = (box.maxHeight / 844).clamp(0.45, 1.0);
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    right: -160 * scale,
                    top: -110 * scale,
                    child: Plate(color: PlateColor.yellow, size: 420 * scale),
                  ),
                  Positioned(
                    left: -90 * scale,
                    top: 60 * scale,
                    child: Plate(color: PlateColor.blue, size: 300 * scale),
                  ),
                  Positioned(
                    right: 10 * scale,
                    top: 250 * scale,
                    child: Plate(color: PlateColor.red, size: 230 * scale),
                  ),
                  SafeArea(
                    child: Container(
                      alignment: Alignment.bottomLeft,
                      constraints: BoxConstraints(
                        minHeight:
                            box.maxHeight -
                            MediaQuery.paddingOf(context).vertical,
                      ),
                      padding: EdgeInsets.fromLTRB(24, 450 * scale, 24, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text('Gym pal', style: displayStyle(64)),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Build your program. Log every set. Sign in to back '
                            'it all up.',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 24),
                          const GoogleButton(),
                          const SizedBox(height: 4),
                          TextButton(
                            onPressed: AccountScope.of(context).skipSignIn,
                            child: const Text('Not now'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
