import 'package:material_ui/material_ui.dart';

import '../theme/gym_theme.dart';

class SaveFailedBanner extends StatelessWidget {
  const SaveFailedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: GymColors.ink,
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
