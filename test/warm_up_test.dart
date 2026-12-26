import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/models/warm_up.dart';

void main() {
  test('warm-ups build up to the weight in quick to load steps', () {
    String sets(double kg) =>
        warmUpFor(kg).map((s) => '${s.kg.round()} x ${s.reps}').join(', ');
    expect(sets(82.5), '20 x 10, 40 x 5, 60 x 3');
    expect(sets(140), '20 x 10, 70 x 5, 110 x 3');
    expect(sets(60), '20 x 10, 30 x 5, 50 x 3');
    // Light lifts need fewer, and an empty bar none.
    expect(sets(40), '20 x 10, 30 x 3');
    expect(sets(30), '20 x 10');
    expect(sets(27.5), '');
    expect(sets(20), '');
    expect(sets(0), '');
  });
}
