import 'package:flutter_test/flutter_test.dart';
import 'package:khushidua/controllers/prayerSettingsController.dart';
import 'package:khushidua/helpers/prayerMethods.dart';
import 'package:prayers_times/prayers_times.dart';

/// Fajr and Isha (UTC) in Karachi on 2026-06-21, standard Asr, from the Noor
/// Jumuah app's golden table: noor-app/src/lib/prayer/__tests__/fixtures/
/// calc.json. Fajr falls on the evening of the 20th in UTC.
const _noorKarachi = {
  'karachi': ('2026-06-20T23:14Z', '2026-06-21T15:53Z'),
  'mwl': ('2026-06-20T23:14Z', '2026-06-21T15:48Z'),
  'isna': ('2026-06-20T23:31Z', '2026-06-21T15:37Z'),
  'egypt': ('2026-06-20T23:06Z', '2026-06-21T15:51Z'),
  'makkah': ('2026-06-20T23:11Z', '2026-06-21T15:54Z'),
  'dubai': ('2026-06-20T23:13Z', '2026-06-21T15:55Z'),
  'diyanet': ('2026-06-20T23:14Z', '2026-06-21T15:48Z'),
  'jakim': ('2026-06-20T23:03Z', '2026-06-21T15:53Z'),
  'kemenag': ('2026-06-20T23:03Z', '2026-06-21T15:53Z'),
  'uoif': ('2026-06-20T23:47Z', '2026-06-21T15:21Z'),
  'tehran': ('2026-06-20T23:16Z', '2026-06-21T15:32Z'),
};

/// The times as the prayer screen works them out.
PrayerTimes _karachi(DateTime date, String method, {String madhab = 'shafi'}) =>
    PrayerSettingsController.timesOn(
      date,
      at: Coordinates(24.8607, 67.0011),
      parameters: PrayerSettingsController.parametersFor(
        method,
        madhab: madhab,
      ),
      timezone: 'Asia/Karachi',
    );

void main() {
  group('each method gives Noor\'s Fajr and Isha in Karachi', () {
    for (final MapEntry(key: method, value: noorId) in kNoorMethodIds.entries) {
      test('$method ($noorId)', () {
        final times = _karachi(DateTime.utc(2026, 6, 21, 7), method);
        final (fajr, isha) = _noorKarachi[noorId]!;
        // Exact instants: the app shows these to the minute, so no seconds
        // may be left over to be cut off on screen.
        expect(
          times.fajrStartTime!.toUtc(),
          DateTime.parse(fajr),
          reason: 'Fajr',
        );
        expect(
          times.ishaStartTime!.toUtc(),
          DateTime.parse(isha),
          reason: 'Isha',
        );
      });
    }
  });

  test('offers Auto, then every Noor method in Noor\'s order', () {
    expect(PrayerSettingsController.methods.keys.first, kAutoMethod);
    expect(PrayerSettingsController.methods.values.first, 'Auto (recommended)');
    expect(
      PrayerSettingsController.methods.keys
          .skip(1)
          .map((k) => kNoorMethodIds[k]),
      [
        'karachi',
        'mwl',
        'isna',
        'egypt',
        'makkah',
        'dubai',
        'diyanet',
        'jakim',
        'kemenag',
        'uoif',
        'tehran',
      ],
    );
  });

  test('Asr has exactly two choices', () {
    expect(PrayerSettingsController.madhabs, {
      'shafi': "Standard (Shafi'i, Maliki, Hanbali)",
      'hanafi': 'Hanafi',
    });
  });

  test('Hanafi Asr is later than standard Asr', () {
    PrayerTimes at(String madhab) =>
        _karachi(DateTime.utc(2026, 12, 18, 7), 'karachi', madhab: madhab);
    expect(
      at('hanafi').asrStartTime!.isAfter(at('shafi').asrStartTime!),
      isTrue,
    );
  });

  group('Auto takes the method of the nearest preset city', () {
    test('at the preset cities themselves', () {
      for (final c in kPresetCities) {
        expect(
          resolvePrayerMethod(kAutoMethod, lat: c.lat, lng: c.lng),
          c.method,
          reason: c.id,
        );
      }
    });

    test('near them', () {
      // Surat, India: nearer Karachi than Delhi.
      expect(
        resolvePrayerMethod(kAutoMethod, lat: 21.1959, lng: 72.7933),
        'karachi',
      );
      // Manchester: Birmingham.
      expect(
        resolvePrayerMethod(kAutoMethod, lat: 53.4808, lng: -2.2426),
        'muslimWorldLeague',
      );
      // Lyon: Paris.
      expect(
        resolvePrayerMethod(kAutoMethod, lat: 45.764, lng: 4.8357),
        'uoif',
      );
      // Surabaya: Jakarta.
      expect(
        resolvePrayerMethod(kAutoMethod, lat: -7.2575, lng: 112.7521),
        'kemenag',
      );
      // Chicago: Toronto.
      expect(
        resolvePrayerMethod(kAutoMethod, lat: 41.8781, lng: -87.6298),
        'northAmerica',
      );
    });

    test('a chosen method is kept wherever the reader is', () {
      expect(
        resolvePrayerMethod('tehran', lat: 51.5072, lng: -0.1276),
        'tehran',
      );
    });
  });
}
