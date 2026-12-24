import 'package:material_ui/material_ui.dart';

import '../account_scope.dart';
import '../data/cloud.dart';
import '../theme/gym_theme.dart';

/// Signs in with Google. Says below the button why it didn't work.
class GoogleButton extends StatefulWidget {
  const GoogleButton({super.key, this.onSignedIn});

  final VoidCallback? onSignedIn;

  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  bool _busy = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (await AccountScope.of(context).signIn()) widget.onSignedIn?.call();
    } on SignInException catch (e) {
      _error = e.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton(
        style: secondaryButtonStyle(),
        onPressed: _busy ? null : _signIn,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 12,
          children: [
            const CustomPaint(size: Size.square(20), painter: _GoogleLogo()),
            Flexible(
              child: Text(_busy ? 'Signing in…' : 'Continue with Google'),
            ),
          ],
        ),
      ),
      if (_error case final error?)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: const TextStyle(fontSize: 16, color: GymColors.redText),
            ),
          ),
        ),
    ],
  );
}

/// Google's four-color "G", which its sign-in rules ask for.
class _GoogleLogo extends CustomPainter {
  const _GoogleLogo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    void draw(int color, void Function(Path p) shape) {
      final path = Path();
      shape(path);
      canvas.drawPath(path..close(), Paint()..color = Color(color));
    }

    draw(
      0xFFEA4335,
      (p) => p
        ..moveTo(24, 9.5)
        ..relativeCubicTo(3.54, 0, 6.71, 1.22, 9.21, 3.6)
        ..relativeLineTo(6.85, -6.85)
        ..cubicTo(35.9, 2.38, 30.47, 0, 24, 0)
        ..cubicTo(14.62, 0, 6.51, 5.38, 2.56, 13.22)
        ..relativeLineTo(7.98, 6.19)
        ..cubicTo(12.43, 13.72, 17.74, 9.5, 24, 9.5),
    );
    draw(
      0xFF4285F4,
      (p) => p
        ..moveTo(46.98, 24.55)
        ..relativeCubicTo(0, -1.57, -.15, -3.09, -.38, -4.55)
        ..lineTo(24, 20)
        ..relativeLineTo(0, 9.02)
        ..relativeLineTo(12.94, 0)
        ..relativeCubicTo(-.58, 2.96, -2.26, 5.48, -4.78, 7.18)
        ..relativeLineTo(7.73, 6)
        ..relativeCubicTo(4.51, -4.18, 7.09, -10.36, 7.09, -17.65),
    );
    draw(
      0xFFFBBC05,
      (p) => p
        ..moveTo(10.53, 28.59)
        ..relativeCubicTo(-.48, -1.45, -.76, -2.99, -.76, -4.59)
        ..relativeCubicTo(0, -1.6, .27, -3.14, .76, -4.59)
        ..relativeLineTo(-7.98, -6.19)
        ..cubicTo(.92, 16.46, 0, 20.12, 0, 24)
        ..relativeCubicTo(0, 3.88, .92, 7.54, 2.56, 10.78)
        ..relativeLineTo(7.97, -6.19),
    );
    draw(
      0xFF34A853,
      (p) => p
        ..moveTo(24, 48)
        ..relativeCubicTo(6.48, 0, 11.93, -2.13, 15.89, -5.81)
        ..relativeLineTo(-7.73, -6)
        ..relativeCubicTo(-2.15, 1.45, -4.92, 2.3, -8.16, 2.3)
        ..relativeCubicTo(-6.26, 0, -11.57, -4.22, -13.47, -9.91)
        ..relativeLineTo(-7.98, 6.19)
        ..cubicTo(6.51, 42.62, 14.62, 48, 24, 48),
    );
  }

  @override
  bool shouldRepaint(_GoogleLogo old) => false;
}
