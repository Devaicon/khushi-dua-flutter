/// The prayer-time calculation methods, the same set the Noor Jumuah app
/// offers (its src/lib/prayer/methods.ts and assets/data/methods.json), and
/// its "auto" choice, which takes the method of the nearest of its preset
/// cities (src/data/static.ts, nearestCity).
///
/// Kept free of Flutter and plugin imports so it can be unit tested.
library;

import 'dart:math' as math;

/// Twilight angles of one method. Isha is either an angle or, for Umm
/// al-Qura, a fixed number of minutes after Maghrib.
class PrayerMethod {
  const PrayerMethod({
    required this.label,
    required this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutes,
    this.maghribAngle,
  });

  /// English name, also the translation key.
  final String label;
  final double fajrAngle;
  final double? ishaAngle;
  final double? ishaMinutes;

  /// Tehran only: Maghrib when the sun is this far below the horizon,
  /// rather than at sunset.
  final double? maghribAngle;
}

/// The stored value for "Auto (recommended)", the default.
const String kAutoMethod = 'auto';

/// Stored value → method, in the order the picker lists them (Noor's order).
/// The first six keep the names the app has always saved, so existing
/// choices and settings backups carry over.
const Map<String, PrayerMethod> kPrayerMethods = {
  'karachi': PrayerMethod(
    label: 'University of Islamic Sciences, Karachi',
    fajrAngle: 18,
    ishaAngle: 18,
  ),
  'muslimWorldLeague': PrayerMethod(
    label: 'Muslim World League',
    fajrAngle: 18,
    ishaAngle: 17,
  ),
  'northAmerica': PrayerMethod(
    label: 'Islamic Society of North America',
    fajrAngle: 15,
    ishaAngle: 15,
  ),
  'egyptian': PrayerMethod(
    label: 'Egyptian General Authority of Survey',
    fajrAngle: 19.5,
    ishaAngle: 17.5,
  ),
  'ummAlQura': PrayerMethod(
    label: 'Umm al-Qura University, Makkah',
    fajrAngle: 18.5,
    ishaMinutes: 90,
  ),
  'dubai': PrayerMethod(
    label: 'Dubai, United Arab Emirates',
    fajrAngle: 18.2,
    ishaAngle: 18.2,
  ),
  'turkey': PrayerMethod(
    label: 'Presidency of Religious Affairs, Turkey',
    fajrAngle: 18,
    ishaAngle: 17,
  ),
  'jakim': PrayerMethod(label: 'JAKIM, Malaysia', fajrAngle: 20, ishaAngle: 18),
  'kemenag': PrayerMethod(
    label: 'Kemenag, Indonesia',
    fajrAngle: 20,
    ishaAngle: 18,
  ),
  'uoif': PrayerMethod(label: 'UOIF, France', fajrAngle: 12, ishaAngle: 12),
  'tehran': PrayerMethod(
    label: 'Institute of Geophysics, Tehran',
    fajrAngle: 17.7,
    ishaAngle: 14,
    maghribAngle: 4.5,
  ),
};

/// Noor's id for each stored value, for comparing with Noor's data.
const Map<String, String> kNoorMethodIds = {
  'karachi': 'karachi',
  'muslimWorldLeague': 'mwl',
  'northAmerica': 'isna',
  'egyptian': 'egypt',
  'ummAlQura': 'makkah',
  'dubai': 'dubai',
  'turkey': 'diyanet',
  'jakim': 'jakim',
  'kemenag': 'kemenag',
  'uoif': 'uoif',
  'tehran': 'tehran',
};

/// Noor's preset cities and the method usual there (its cities.json).
const List<({String id, double lat, double lng, String method})> kPresetCities =
    [
      (id: 'karachi', lat: 24.8607, lng: 67.0011, method: 'karachi'),
      (id: 'lahore', lat: 31.5204, lng: 74.3587, method: 'karachi'),
      (id: 'islamabad', lat: 33.6844, lng: 73.0479, method: 'karachi'),
      (id: 'peshawar', lat: 34.0151, lng: 71.5249, method: 'karachi'),
      (id: 'makkah', lat: 21.4225, lng: 39.8262, method: 'ummAlQura'),
      (id: 'madinah', lat: 24.4672, lng: 39.6111, method: 'ummAlQura'),
      (id: 'riyadh', lat: 24.7136, lng: 46.6753, method: 'ummAlQura'),
      (id: 'dubai', lat: 25.2048, lng: 55.2708, method: 'dubai'),
      (id: 'doha', lat: 25.2854, lng: 51.531, method: 'ummAlQura'),
      (id: 'london', lat: 51.5072, lng: -0.1276, method: 'muslimWorldLeague'),
      (
        id: 'birmingham',
        lat: 52.4862,
        lng: -1.8904,
        method: 'muslimWorldLeague',
      ),
      (id: 'newyork', lat: 40.7128, lng: -74.006, method: 'northAmerica'),
      (id: 'toronto', lat: 43.6532, lng: -79.3832, method: 'northAmerica'),
      (id: 'jakarta', lat: -6.2088, lng: 106.8456, method: 'kemenag'),
      (id: 'kualalumpur', lat: 3.139, lng: 101.6869, method: 'jakim'),
      (id: 'dhaka', lat: 23.8103, lng: 90.4125, method: 'karachi'),
      (id: 'delhi', lat: 28.6139, lng: 77.209, method: 'karachi'),
      (id: 'istanbul', lat: 41.0082, lng: 28.9784, method: 'turkey'),
      (id: 'cairo', lat: 30.0444, lng: 31.2357, method: 'egyptian'),
      (id: 'paris', lat: 48.8566, lng: 2.3522, method: 'uoif'),
      (id: 'tehran', lat: 35.6892, lng: 51.389, method: 'tehran'),
      (id: 'kano', lat: 12.0022, lng: 8.592, method: 'muslimWorldLeague'),
    ];

/// The preset city nearest to a position, measured as Noor does: degrees,
/// with longitude shortened by the cosine of the latitude. Ties go to the
/// earlier city.
({String id, double lat, double lng, String method}) nearestPresetCity(
  double lat,
  double lng,
) {
  double distance(({String id, double lat, double lng, String method}) c) {
    final dLat = c.lat - lat;
    final dLng = (c.lng - lng) * _cos(lat);
    return dLat * dLat + dLng * dLng;
  }

  var best = kPresetCities.first;
  for (final c in kPresetCities) {
    if (distance(c) < distance(best)) best = c;
  }
  return best;
}

/// The method in effect: the chosen one, or for "auto" the usual method of
/// the nearest preset city.
String resolvePrayerMethod(
  String choice, {
  required double lat,
  required double lng,
}) {
  if (choice != kAutoMethod && kPrayerMethods.containsKey(choice)) {
    return choice;
  }
  return nearestPresetCity(lat, lng).method;
}

double _cos(double degrees) => math.cos(degrees * math.pi / 180);
