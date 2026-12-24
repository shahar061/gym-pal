import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/gym_theme.dart';

/// The top of a screen about one workout, in that workout's color.
class ColorHeader extends StatelessWidget {
  const ColorHeader({
    super.key,
    required this.color,
    required this.title,
    required this.corner,
    this.subtitle,
  });

  final PlateColor color;
  final String title;
  final String? subtitle;

  /// A button in the top right corner.
  final Widget corner;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: color.onFill == GymColors.white
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    child: ColoredBox(
      color: color.fill,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackButton(color: color.onFill),
                  corner,
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    title.length > 10 ? 34 : 56,
                    color: color.onFill,
                  ),
                ),
              ),
              if (subtitle case final subtitle?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: color.onFill,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
