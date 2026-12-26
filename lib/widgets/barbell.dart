import 'package:material_ui/material_ui.dart';

import '../models/plates.dart';
import '../models/session.dart';
import '../theme/gym_theme.dart';
import 'counts.dart';

/// One end of the bar with the plates to put on it.
class Barbell extends StatelessWidget {
  const Barbell({
    super.key,
    required this.kg,
    required this.color,
    this.height = 112,
    this.showNote = true,
  });

  final double kg;

  /// The color this is drawn on.
  final PlateColor color;

  /// How tall the biggest plate is. The others keep their proportions.
  final double height;

  /// Says below the bar how to load it. Screen readers always hear it.
  final bool showNote;

  /// Width and height of each plate.
  static final _sizes = {
    25.0: const Size(40, 112),
    20.0: const Size(36, 112),
    15.0: const Size(32, 96),
    10.0: const Size(30, 82),
    5.0: const Size(26, 64),
    2.5: const Size(34, 50),
    1.25: const Size(42, 40),
  };

  double get _scale => height / 112;

  @override
  Widget build(BuildContext context) {
    final load = PlateLoad.of(kg);
    final note = switch (kg) {
      < barKg => 'Lighter than a ${kgText(barKg)} kg bar',
      _ when (load.total - kg).abs() > 0.001 =>
        'Closest you can load: ${kgText(load.total)} kg',
      _ when load.perSide.isEmpty => 'Empty bar',
      _ => 'Load each side',
    };
    return Semantics(
      label: load.perSide.isEmpty
          ? note
          : '$note, ${load.perSide.map(kgText).join(', ')}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 16,
                  decoration: BoxDecoration(
                    color: Color.lerp(color.fill, color.onFill, 0.55),
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(8),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 30, right: 24),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      spacing: 4,
                      children: [
                        for (final p in load.perSide) _plate(p),
                        // The collar that keeps the plates on.
                        Container(
                          width: 14,
                          height: 40 * _scale,
                          decoration: BoxDecoration(
                            color: GymColors.ink,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showNote)
            Text(
              note,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: color.onFill,
              ),
            ),
        ],
      ),
    );
  }

  Widget _plate(double kg) => Container(
    width: _sizes[kg]!.width,
    height: _sizes[kg]!.height * _scale,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: GymColors.white,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Text(
      kgText(kg),
      textScaler: TextScaler.noScaling,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: GymColors.ink,
      ),
    ),
  );
}
