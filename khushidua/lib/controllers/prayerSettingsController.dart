import 'package:flutter/material.dart' show DateUtils;
import 'package:get/get.dart';
import 'package:prayers_times/prayers_times.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/hijriDate.dart';
import 'appearanceController.dart';
import '../helpers/prayerMethods.dart';

/// How prayer times are calculated: the calculation method and the juristic
/// method (madhab) for Asr. The methods are the Noor Jumuah app's (see
/// helpers/prayerMethods.dart), with "Auto" as the default. Also the adjustment to the Islamic date, which
/// sits on the same settings screen.
///
/// Changed on the Prayer Times settings screen, which opens from both the
/// prayer screen and Settings; the prayer screen listens and recalculates.
class PrayerSettingsController extends GetxController {
  static const _kMethod = 'calculationMethod';
  static const _kMadhab = 'juristicMethod';
  static const _kCardStyle = 'nextPrayerCardStyle';
  static const _kHijriOffset = 'hijriOffset';
  static const _kCountryCode = 'lastCountryCode';
  static const _kAutoMethod = 'lastAutoMethod';

  /// Readers who never picked a method, existing ones included, get Auto.
  static const String defaultMethod = kAutoMethod;
  static const String defaultMadhab = 'shafi';
  static const String defaultCardStyle = 'progress';
  static const String autoHijriOffset = 'auto';

  /// Stored value → label, in the order the picker lists them: Auto, then
  /// every method in Noor's order. The six methods the app had before keep
  /// the names it has always saved, so existing choices carry over.
  static final Map<String, String> methods = {
    kAutoMethod: 'Auto (recommended)',
    for (final e in kPrayerMethods.entries) e.key: e.value.label,
  };

  /// The two ways Asr is reckoned. The stored values are the ones the app
  /// has always saved.
  static const Map<String, String> madhabs = {
    'shafi': "Standard (Shafi'i, Maliki, Hanbali)",
    'hanafi': 'Hanafi',
  };

  /// What the next-prayer card shows under its countdown.
  static const Map<String, String> cardStyles = {
    'progress': 'Progress bar',
    'sun': 'Sun path',
  };

  /// Stored value → label for the Islamic date adjustment. "auto" picks it
  /// from the reader's country; the rest are days added to Umm al-Qura.
  static const Map<String, String> hijriOffsets = {
    autoHijriOffset: 'Automatic',
    '-2': '2 days behind',
    '-1': '1 day behind',
    '0': 'Same as Makkah',
    '1': '1 day ahead',
    '2': '2 days ahead',
  };

  String _method = defaultMethod;

  /// The reader's choice, which may be [kAutoMethod].
  String get method => _method;

  /// What Auto last resolved to where the reader was located, kept so the
  /// settings screen can name it on the next launch before the location
  /// comes back. Karachi, the app's old default, until then.
  String _autoMethod = 'karachi';
  String get autoMethod => _autoMethod;

  /// Label for the method in effect, e.g. under the prayer times. Auto's
  /// pick is marked as such.
  String get effectiveMethodLabel => _method == kAutoMethod
      ? '@method (auto)'.trParams({'method': methods[_autoMethod]!.tr})
      : methods[_method]!.tr;

  String _madhab = defaultMadhab;
  String get madhab => _madhab;

  String _cardStyle = defaultCardStyle;
  String get cardStyle => _cardStyle;

  String _hijriOffsetChoice = autoHijriOffset;
  String get hijriOffsetChoice => _hijriOffsetChoice;

  /// Where the reader was last located, kept so the automatic adjustment is
  /// right on the next launch before the location comes back.
  String? _countryCode;
  String? get countryCode => _countryCode;

  /// Days added to the Umm al-Qura date.
  int get hijriOffset => _hijriOffsetChoice == autoHijriOffset
      ? defaultHijriOffset(_countryCode)
      : int.parse(_hijriOffsetChoice);

  DateTime? _todayMaghrib;

  /// Today's Maghrib, reported by the prayer screen, so the settings preview
  /// changes date at the same moment the prayer screen does. Null once the
  /// day it was reported for has passed.
  DateTime? get todayMaghrib =>
      _todayMaghrib != null &&
          DateUtils.isSameDay(_todayMaghrib, DateTime.now())
      ? _todayMaghrib
      : null;
  set todayMaghrib(DateTime? value) => _todayMaghrib = value;

  /// Becomes true once the stored choices are read, so the prayer screen does
  /// not calculate once with the defaults and again with the real values.
  bool _loaded = false;
  bool get loaded => _loaded;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  /// Reads the choices again, after a settings import.
  Future<void> reload() => _load();

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _method = normaliseMethod(prefs.getString(_kMethod));
    _madhab = madhabs.containsKey(prefs.getString(_kMadhab))
        ? prefs.getString(_kMadhab)!
        : defaultMadhab;
    _cardStyle = cardStyles.containsKey(prefs.getString(_kCardStyle))
        ? prefs.getString(_kCardStyle)!
        : defaultCardStyle;
    _hijriOffsetChoice =
        hijriOffsets.containsKey(prefs.getString(_kHijriOffset))
        ? prefs.getString(_kHijriOffset)!
        : autoHijriOffset;
    _countryCode = prefs.getString(_kCountryCode);
    final auto = prefs.getString(_kAutoMethod);
    if (kPrayerMethods.containsKey(auto)) _autoMethod = auto!;
    _loaded = true;
    update();
  }

  /// A method that is no longer offered (Singapore was, once), or none at
  /// all, falls back to Auto rather than leaving the picker without a
  /// selection.
  static String normaliseMethod(String? stored) =>
      methods.containsKey(stored) ? stored! : defaultMethod;

  Future<void> setMethod(String value) async {
    if (!methods.containsKey(value) || value == _method) return;
    _method = value;
    update();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMethod, value);
  }

  Future<void> setMadhab(String value) async {
    if (!madhabs.containsKey(value) || value == _madhab) return;
    _madhab = value;
    update();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMadhab, value);
  }

  Future<void> setCardStyle(String value) async {
    if (!cardStyles.containsKey(value) || value == _cardStyle) return;
    _cardStyle = value;
    update();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCardStyle, value);
  }

  Future<void> setHijriOffset(String value) async {
    if (!hijriOffsets.containsKey(value) || value == _hijriOffsetChoice) return;
    _hijriOffsetChoice = value;
    update();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kHijriOffset, value);
    // A day either way can start or end Ramadan or Eid, and their themes.
    if (Get.isRegistered<AppearanceController>()) {
      await Get.find<AppearanceController>().refreshSeason();
    }
  }

  /// Records the ISO country code of the reader's location.
  Future<void> setCountryCode(String value) async {
    final code = value.toUpperCase();
    if (code.isEmpty || code == _countryCode) return;
    _countryCode = code;
    update();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCountryCode, code);
  }

  /// Records where the reader is, which decides Auto's pick. Called by the
  /// prayer screen before it works out the times.
  Future<void> setLocation(double lat, double lng) async {
    final auto = nearestPresetCity(lat, lng).method;
    if (auto == _autoMethod) return;
    _autoMethod = auto;
    update();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAutoMethod, auto);
  }

  /// Fresh parameters for the current choices at a place. A new object
  /// every call: the package's parameters are mutable.
  PrayerCalculationParameters parametersAt(double lat, double lng) =>
      parametersFor(
        resolvePrayerMethod(_method, lat: lat, lng: lng),
        madhab: _madhab,
      );

  /// The day's prayer times at a place, as the app shows them.
  ///
  /// Rounded to the nearest minute, as Noor's times and printed timetables
  /// are. The package's `precision: true` keeps the seconds instead, and the
  /// times were shown cut down to the minute, up to a minute early.
  static PrayerTimes timesOn(
    DateTime date, {
    required Coordinates at,
    required PrayerCalculationParameters parameters,
    required String timezone,
  }) => PrayerTimes(
    coordinates: at,
    calculationParameters: parameters,
    precision: false,
    locationName: timezone,
    dateTime: date,
  );

  /// Parameters for a stored method value (not Auto) and madhab.
  ///
  /// Fajr and Isha come from the method's angles, as in Noor. Methods the
  /// package also has start from its preset, so they keep the small
  /// Dhuhr/Maghrib adjustments the app has always applied. Fajr and Isha
  /// are capped to a portion of the night where twilight never ends (angle
  /// / 60 of it), Noor's high-latitude rule.
  static PrayerCalculationParameters parametersFor(
    String method, {
    required String madhab,
  }) {
    final m = kPrayerMethods[method] ?? kPrayerMethods['karachi']!;
    final params = switch (method) {
      'egyptian' => PrayerCalculationMethod.egyptian(),
      'ummAlQura' => PrayerCalculationMethod.ummAlQura(),
      'northAmerica' => PrayerCalculationMethod.northAmerica(),
      'muslimWorldLeague' => PrayerCalculationMethod.muslimWorldLeague(),
      'turkey' => PrayerCalculationMethod.turkey(),
      'dubai' => PrayerCalculationMethod.dubai(),
      'tehran' => PrayerCalculationMethod.tehran(),
      'karachi' => PrayerCalculationMethod.karachi(),
      _ => PrayerCalculationParameters(method, m.fajrAngle, 0),
    };
    params
      ..fajrAngle = m.fajrAngle
      ..ishaAngle = m.ishaAngle ?? 0
      ..ishaInterval = m.ishaMinutes ?? 0
      ..maghribAngle = m.maghribAngle
      ..highLatitudeRule = HighLatitudeRule.twilightAngle
      ..madhab = madhab == 'hanafi' ? PrayerMadhab.hanafi : PrayerMadhab.shafi;
    return params;
  }
}
