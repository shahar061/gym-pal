import 'session.dart';

/// The plates to put on each side of a [barKg] bar, heaviest first.
class PlateLoad {
  const PlateLoad(this.perSide, this.total);

  factory PlateLoad.of(double kg) {
    // Grams, because adding up decimals is not exact.
    var left = ((kg - barKg) * 1000).round() ~/ 2;
    final perSide = <double>[];
    for (final plate in plateSizes) {
      final grams = (plate * 1000).round();
      while (left >= grams) {
        perSide.add(plate);
        left -= grams;
      }
    }
    return PlateLoad(
      perSide,
      barKg + 2 * perSide.fold<double>(0, (sum, p) => sum + p),
    );
  }

  static const plateSizes = [25.0, 20.0, 15.0, 10.0, 5.0, 2.5, 1.25];

  final List<double> perSide;

  /// What the bar weighs with these plates. Less than asked for when the
  /// plates can't make the exact weight.
  final double total;
}
