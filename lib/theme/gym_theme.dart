import 'package:material_ui/material_ui.dart';

abstract final class GymColors {
  static const ink = Color(0xFF17181C);
  static const chalk = Color(0xFFE9ECEF);
  static const white = Color(0xFFFFFFFF);
  static const muted = Color(0xFF565B65);
  static const steel = Color(0xFFA9AFB9);
  static const red = Color(0xFFCC3021);
  static const blue = Color(0xFF1D4FCB);
  static const yellow = Color(0xFFF6BC1F);
}

/// The color a workout wears everywhere: its plate, its slab and its log screen.
enum PlateColor {
  red(GymColors.red, GymColors.white),
  blue(GymColors.blue, GymColors.white),
  yellow(GymColors.yellow, GymColors.ink);

  const PlateColor(this.fill, this.onFill);

  final Color fill;

  /// Text color that stays readable on [fill].
  final Color onFill;
}

/// Heavy lettering for names and numbers.
TextStyle displayStyle(double size, {Color color = GymColors.ink}) => TextStyle(
  fontFamily: 'DelaGothicOne',
  fontSize: size,
  height: 1.1,
  color: color,
);

ThemeData gymTheme() {
  final base = ThemeData(
    fontFamily: 'Onest',
    scaffoldBackgroundColor: GymColors.chalk,
    colorScheme: const ColorScheme.light(
      primary: GymColors.ink,
      onPrimary: GymColors.white,
      secondary: GymColors.red,
      onSecondary: GymColors.white,
      surface: GymColors.chalk,
      onSurface: GymColors.ink,
      onSurfaceVariant: GymColors.muted,
      error: GymColors.red,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      bodyLarge: const TextStyle(
        fontFamily: 'Onest',
        fontSize: 18,
        height: 1.4,
        color: GymColors.muted,
      ),
      bodyMedium: const TextStyle(
        fontFamily: 'Onest',
        fontSize: 16,
        height: 1.4,
        color: GymColors.ink,
      ),
      titleSmall: const TextStyle(
        fontFamily: 'Onest',
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: GymColors.muted,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: GymColors.ink,
      contentTextStyle: TextStyle(
        fontFamily: 'Onest',
        fontSize: 16,
        color: GymColors.white,
      ),
    ),
  );
}
