import 'package:flutter_test/flutter_test.dart';
import 'package:khushidua/helpers/tahajjud.dart';

void main() {
  test('opens at the start of the last third of the night', () {
    final w = tahajjudWindow(
      maghrib: DateTime(2026, 12, 10, 17, 30),
      fajr: DateTime(2026, 12, 11, 5, 30),
    )!;
    // A 12-hour night: the last third starts 4 hours before Fajr.
    expect(w.start, DateTime(2026, 12, 11, 1, 30));
    expect(w.end, DateTime(2026, 12, 11, 5, 30));
  });

  test('follows the length of the night', () {
    final w = tahajjudWindow(
      maghrib: DateTime(2026, 6, 20, 19, 30),
      fajr: DateTime(2026, 6, 21, 3, 30),
    )!;
    expect(w.start, DateTime(2026, 6, 21, 0, 50));
  });

  test('null when a time is missing or out of order', () {
    expect(tahajjudWindow(maghrib: null, fajr: DateTime(2026)), isNull);
    expect(
        tahajjudWindow(
            maghrib: DateTime(2026, 1, 2), fajr: DateTime(2026, 1, 1)),
        isNull);
  });
}
