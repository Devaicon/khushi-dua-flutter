import 'package:flutter_test/flutter_test.dart';
import 'package:khushidua/controllers/prayerSettingsController.dart';

void main() {
  test('keeps a stored method that is still offered', () {
    expect(PrayerSettingsController.normaliseMethod('turkey'), 'turkey');
    expect(PrayerSettingsController.normaliseMethod('jakim'), 'jakim');
  });

  test(
    'no stored method, as for existing readers who never chose one, is Auto',
    () {
      expect(PrayerSettingsController.normaliseMethod(null), 'auto');
    },
  );

  test('a method no longer offered falls back to Auto', () {
    expect(PrayerSettingsController.normaliseMethod('singapore'), 'auto');
  });
}
