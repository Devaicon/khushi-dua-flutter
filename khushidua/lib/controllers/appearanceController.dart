import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/colors.dart';
import '../helpers/hijriDate.dart';

/// The Ramadan and Eid seasons that the festive themes follow.
enum Season { ramadan, eid }

/// The colour theme, as in the Noor Jumuah app's Settings → Look: one of
/// its skins (see [AppPalette.pickable]), a High contrast switch, and
/// festive themes that show the Ramadan look through Ramadan and the Eid
/// look on the two Eids.
///
/// The colour tokens in colors.dart and theme.dart read
/// [AppPalette.current] directly, so screens need no context to pick a
/// colour. When the skin changes every widget is rebuilt and repainted
/// once, which is what a theme change needs and is rare enough not to
/// matter.
class AppearanceController extends GetxController with WidgetsBindingObserver {
  static const String kTheme = 'theme';
  static const String kHighContrast = 'highContrast';
  static const String kFestive = 'festiveThemes';

  /// The light / dark / system setting this replaced, read once to choose
  /// a theme for readers who had it.
  static const String _kOldMode = 'appearance';

  static String _savedTheme = AppPalette.defaultSkin;
  static bool _savedContrast = false;
  static bool _savedFestive = true;

  /// Read before runApp, so the first frame is already in the right theme.
  static Future<void> loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _readFrom(prefs, platformIsDark: _platformIsDark);
      AppPalette.skin = effectiveSkin(
        theme: _savedTheme,
        highContrast: _savedContrast,
        festive: _savedFestive,
        season: _seasonNow(prefs),
      );
    } catch (_) {
      // A broken preferences store must not stop the app from launching.
    }
  }

  static void _readFrom(
    SharedPreferences prefs, {
    required bool platformIsDark,
  }) {
    _savedTheme = themeFromPrefs(
      theme: prefs.getString(kTheme),
      oldMode: prefs.getString(_kOldMode),
      platformIsDark: platformIsDark,
    );
    _savedContrast = prefs.getBool(kHighContrast) ?? false;
    _savedFestive = prefs.getBool(kFestive) ?? true;
  }

  static bool get _platformIsDark =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
      Brightness.dark;

  /// The stored theme, or for a reader from before themes, the one closest
  /// to the old setting: Night for dark (or for "system" on a phone in
  /// dark mode), otherwise the default.
  static String themeFromPrefs({
    required String? theme,
    required String? oldMode,
    required bool platformIsDark,
  }) {
    if (AppPalette.pickable.containsKey(theme)) return theme!;
    final dark = oldMode == 'dark' || (oldMode == 'system' && platformIsDark);
    return dark ? 'night' : AppPalette.defaultSkin;
  }

  /// The skin on screen, as Noor resolves it: High contrast wins; then,
  /// with festive themes on, Ramadan's look all Ramadan and Eid's on Eid
  /// (the dark Ramadan look for readers on Night).
  static String effectiveSkin({
    required String theme,
    required bool highContrast,
    required bool festive,
    required Season? season,
  }) {
    if (highContrast) return 'contrast';
    if (!festive || season == null) return theme;
    if (season == Season.ramadan) return 'ramadan';
    return theme == 'night' ? 'ramadan' : 'eid';
  }

  /// The festive season on a Hijri date: all of Ramadan, 1–3 Shawwal (Eid
  /// al-Fitr) and 10–13 Dhul Hijjah (Eid al-Adha), as in Noor.
  static Season? seasonOn(int hijriMonth, int hijriDay) {
    if (hijriMonth == 9) return Season.ramadan;
    if (hijriMonth == 10 && hijriDay <= 3) return Season.eid;
    if (hijriMonth == 12 && hijriDay >= 10 && hijriDay <= 13) {
      return Season.eid;
    }
    return null;
  }

  /// Today's season, with the reader's Islamic date adjustment (the same
  /// one the prayer screen shows, from its settings).
  static Season? _seasonNow(SharedPreferences prefs) {
    final choice = prefs.getString('hijriOffset');
    final offset =
        int.tryParse(choice ?? '') ??
        defaultHijriOffset(prefs.getString('lastCountryCode'));
    final h = hijriDateFor(DateTime.now(), offsetDays: offset);
    return seasonOn(h.hMonth, h.hDay);
  }

  String _theme = _savedTheme;

  /// The reader's chosen theme, one of [AppPalette.pickable].
  String get theme => _theme;

  bool _highContrast = _savedContrast;
  bool get highContrast => _highContrast;

  bool _festive = _savedFestive;
  bool get festive => _festive;

  bool get isDark => AppPalette.isDark;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Ramadan or Eid may have begun since the app was last on screen.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _apply();
  }

  /// Picks up choices written to preferences behind the controller's back,
  /// by a settings import.
  Future<void> reload() async {
    final prefs = await SharedPreferences.getInstance();
    _readFrom(prefs, platformIsDark: _platformIsDark);
    _theme = _savedTheme;
    _highContrast = _savedContrast;
    _festive = _savedFestive;
    await _apply();
  }

  Future<void> setTheme(String value) async {
    if (!AppPalette.pickable.containsKey(value) || value == _theme) return;
    _theme = value;
    await _apply();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kTheme, value);
  }

  Future<void> setHighContrast(bool value) async {
    if (value == _highContrast) return;
    _highContrast = value;
    await _apply();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kHighContrast, value);
  }

  Future<void> setFestive(bool value) async {
    if (value == _festive) return;
    _festive = value;
    await _apply();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kFestive, value);
  }

  /// Also re-read when the Islamic date adjustment changes, which can move
  /// the season by a day.
  Future<void> refreshSeason() => _apply();

  Future<void> _apply() async {
    final prefs = await SharedPreferences.getInstance();
    final skin = effectiveSkin(
      theme: _theme,
      highContrast: _highContrast,
      festive: _festive,
      season: _seasonNow(prefs),
    );
    if (skin == AppPalette.skin) {
      update();
      return;
    }
    AppPalette.skin = skin;
    // The app's theme, then everything that read a token directly.
    update();
    WidgetsBinding.instance.addPostFrameCallback((_) => Get.forceAppUpdate());
  }
}
