import 'package:material_ui/material_ui.dart';

abstract final class GymColors {
  static const ink = Color(0xFF17181C);
  static const chalk = Color(0xFFE9ECEF);
  static const white = Color(0xFFFFFFFF);
  static const muted = Color(0xFF565B65);
  static const steel = Color(0xFFA9AFB9);
  static const red = Color(0xFFCC3021);

  /// Red dark enough for small text on [chalk].
  static const redText = Color(0xFFB3261A);
  static const blue = Color(0xFF1D4FCB);
  static const yellow = Color(0xFFF6BC1F);
  static const green = Color(0xFF1B7A47);
}

/// The color a workout wears everywhere: its plate, its slab and its log screen.
enum PlateColor {
  red('Red', GymColors.red, GymColors.white),
  blue('Blue', GymColors.blue, GymColors.white),
  yellow('Yellow', GymColors.yellow, GymColors.ink),
  green('Green', GymColors.green, GymColors.white);

  const PlateColor(this.label, this.fill, this.onFill);

  final String label;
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

/// White version of the main button, for the second choice on a screen.
ButtonStyle secondaryButtonStyle() => FilledButton.styleFrom(
  backgroundColor: GymColors.white,
  foregroundColor: GymColors.ink,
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
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GymColors.ink,
        foregroundColor: GymColors.white,
        minimumSize: const Size(48, 60),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Onest',
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: GymColors.ink,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(
          fontFamily: 'Onest',
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: GymColors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      hintStyle: TextStyle(color: GymColors.muted),
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: GymColors.blue, width: 3),
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: GymColors.chalk,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: GymColors.steel,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: GymColors.white,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: GymColors.ink,
      actionTextColor: GymColors.yellow,
      contentTextStyle: TextStyle(
        fontFamily: 'Onest',
        fontSize: 16,
        color: GymColors.white,
      ),
    ),
  );
}
