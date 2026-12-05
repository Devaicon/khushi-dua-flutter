import 'package:get/get.dart';
import 'package:khushidua/constants/fonts.dart';
import 'package:khushidua/controllers/categoryController.dart';
import 'package:khushidua/controllers/duaController.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  static const String _kAgeGroup = 'selectedAgeGroup';
  static const String kArabicScript = 'arabicScript';

  /// The age group chosen last session. Read in main() before the first frame
  /// so the home screen opens on it instead of flashing Little Kids first.
  static int _savedAgeGroup = 0;

  static Future<void> loadSavedAgeGroup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _savedAgeGroup = (prefs.getInt(_kAgeGroup) ?? 0).clamp(0, 2);
      AppFonts.script = _validScript(prefs.getString(kArabicScript));
    } catch (_) {
      // A broken preferences store must not stop the app from launching.
    }
  }

  static String _validScript(String? value) =>
      AppFonts.scripts.containsKey(value) ? value! : AppFonts.indoPak;

  int _selectedAgeGroup = _savedAgeGroup;

  /// Indo-Pak or Arabic, for dua text; see [AppFonts.script].
  String get arabicScript => AppFonts.script;

  Future<void> setArabicScript(String value) async {
    if (!AppFonts.scripts.containsKey(value) || value == AppFonts.script) {
      return;
    }
    AppFonts.script = value;
    update();
    // Arabic text outside a ThemeController builder (prayer names) too.
    Get.forceAppUpdate();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kArabicScript, value);
  }

  int get selectedAgeGroup => _selectedAgeGroup;

  double _textSize = 20;
  double get textSize => _textSize;

  bool _showTranslation = true;
  bool get showTranslation => _showTranslation;

  bool _showTransliteration = false;
  bool get showTransliteration => _showTransliteration;

  setShowTransliteration(bool value) {
    _showTransliteration = value;
    update();
  }

  setShowTranslation(bool value) {
    _showTranslation = value;
    update();
  }

  setTextSize(double value) {
    _textSize = value;
    update();
  }

  /// Picks up the age group from preferences, after a settings import.
  Future<void> reload() async {
    final prefs = await SharedPreferences.getInstance();
    setSelectedAgeGroup((prefs.getInt(_kAgeGroup) ?? 0).clamp(0, 2));
    final script = _validScript(prefs.getString(kArabicScript));
    if (script != AppFonts.script) {
      AppFonts.script = script;
      update();
      Get.forceAppUpdate();
    }
  }

  setSelectedAgeGroup(int value) {
    _selectedAgeGroup = value;
    SharedPreferences.getInstance().then((p) => p.setInt(_kAgeGroup, value));
    try {
      Get.find<CategoryController>().refreshAll();
      Get.find<DuaController>().refreshFilteredDuas();
    } catch (e) {
      // Ignored if controllers not yet registered during first setup
    }
    update();
  }
}
