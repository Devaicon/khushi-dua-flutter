import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'colors.dart';

/// Fonts for Arabic-script text. The families are declared in pubspec.yaml.
///
/// All Arabic text uses Noor-e-Huda ([arabic]) and all Urdu text uses
/// Jameel Noori Nastaleeq ([urdu]). The whole interface switches to one of
/// them when the app language is Arabic or Urdu (see buildAppTheme), and
/// text that is Arabic whatever the language, like a dua, names [arabic]
/// itself.
abstract final class AppFonts {
  static const String arabic = 'arabic';
  static const String urdu = 'urdu';

  /// The interface fonts of Noor's skins, for languages in Latin or
  /// Cyrillic script: Nunito on the rounded skins, Hanken Grotesk on the
  /// others, which head with EB Garamond. Chinese and Japanese use them
  /// too, for their Latin letters and digits; their own characters come
  /// from the system font, as in Noor.
  static const String nunito = 'nunito';
  static const String hanken = 'hanken';
  static const String garamond = 'garamond';

  /// The interface font for the skin on screen.
  static String get ui => AppPalette.rounded ? nunito : hanken;

  /// The heading face for the app's language and skin, or null where
  /// headings use the interface font (rounded skins, and languages with a
  /// font of their own).
  static String? get display =>
      current == hanken ? garamond : null;

  /// Languages whose script Nunito lacks. They keep the system font, which
  /// draws Latin and their own script in one matching face.
  static const Set<String> _systemFontLanguages = {
    'Bengali',
    'Gujarati',
    'Hindi',
    'Marathi',
    'Punjabi',
    'Sindhi',
    'Tamil',
    'Telugu',
  };

  /// Noto Naskh Arabic, for the few characters [arabic] and [urdu] lack
  /// (digits, alef wasla, tatweel in Urdu), so they never come from
  /// whatever font the device happens to have.
  static const String naskh = 'naskh';
  static const List<String> fallback = [naskh];

  /// KFGQPC HAFS Uthmanic Script, the Madinah mushaf's script.
  static const String hafs = 'hafs';

  /// The reader's choice of script for duas and other Arabic text, set in
  /// Settings and kept by ThemeController: [indoPak] (Noor-e-Huda, the
  /// style read in South Asia) or [madani] (KFGQPC Uthmanic Hafs, the
  /// style of Arab-printed mushafs).
  static const String indoPak = 'indopak';
  static const String madani = 'arabic';
  static const Map<String, String> scripts = {
    indoPak: 'Indo-Pak',
    madani: 'Arabic',
  };
  static String script = indoPak;

  /// The family for duas and other text that is Arabic whatever the app
  /// language, in the reader's chosen script.
  static String get quran => script == madani ? hafs : arabic;

  /// [text] as a span drawable in [quran]; give it the style that names
  /// [quran], through Text.rich.
  ///
  /// The duas are typed with Urdu letter forms (ی ہ ھ ک), which Noor-e-Huda
  /// draws but KFGQPC Hafs, an Arabic-only font, maps to a dotted-circle
  /// placeholder. Since the font claims those characters, Flutter never falls
  /// back past it, so under Hafs they become their Arabic equivalents, and
  /// whatever else it only has a placeholder for (، ؟ ۔, Urdu digits) is
  /// drawn in [naskh].
  static TextSpan quranSpan(String text) {
    if (script != madani) return TextSpan(text: text);
    final arabic = toArabicLetters(text);
    final spans = <TextSpan>[];
    var start = 0;
    for (final m in _hafsPlaceholders.allMatches(arabic)) {
      if (m.start > start) {
        spans.add(TextSpan(text: arabic.substring(start, m.start)));
      }
      spans.add(
        TextSpan(
          text: m[0],
          style: const TextStyle(fontFamily: naskh),
        ),
      );
      start = m.end;
    }
    if (spans.isEmpty) return TextSpan(text: arabic);
    if (start < arabic.length) spans.add(TextSpan(text: arabic.substring(start)));
    return TextSpan(children: spans);
  }

  /// Characters KFGQPC Hafs maps to a dotted-circle placeholder rather than
  /// a real glyph, after [toArabicLetters] (found by comparing outlines).
  static final RegExp _hafsPlaceholders = RegExp(
    '[؀-ؠػ-ؿ٘-ٟٝ٪-٭ٯ'
    'ٲ-ەۣ۟۫ۮ-ۿ]+',
  );

  static const String _yeh = 'ي', _alefMaksura = 'ى';

  /// Urdu letter forms → Arabic: ہ ھ ۂ ۀ → ه, ک ڪ → ك, ۃ → ة, ۓ → ئ, and
  /// ی ے → ي, or ى (alef maksura) at the end of a word read as a long a:
  /// after a fatha, fathatan or standing alef (عَلٰی، هُدًی), or carrying the
  /// standing alef itself.
  static String toArabicLetters(String text) {
    final out = StringBuffer();
    final chars = text.runes.toList();
    for (var i = 0; i < chars.length; i++) {
      final c = chars[i];
      switch (c) {
        case 0x06C1 || 0x06BE: // ہ ھ
          out.write('ه');
        case 0x06C2 || 0x06C0: // ۂ ۀ
          out.write('هٔ');
        case 0x06A9 || 0x06AA: // ک ڪ
          out.write('ك');
        case 0x06C3: // ۃ
          out.write('ة');
        case 0x06D3: // ۓ
          out.write('ئ');
        case 0x06CC || 0x06D2: // ی ے
          out.write(_isAlefMaksura(chars, i) ? _alefMaksura : _yeh);
        default:
          out.writeCharCode(c);
      }
    }
    return out.toString();
  }

  static bool _isMark(int c) =>
      (c >= 0x064B && c <= 0x065F) ||
      c == 0x0670 ||
      (c >= 0x06D6 && c <= 0x06ED);

  static bool _isAlefMaksura(List<int> chars, int i) {
    // Its own marks, and whether a letter follows them in the same word.
    var j = i + 1;
    var ownStandingAlef = false;
    while (j < chars.length && _isMark(chars[j])) {
      if (chars[j] == 0x0670) ownStandingAlef = true;
      j++;
    }
    final endsWord = j >= chars.length || !_isArabicLetter(chars[j]);
    if (!endsWord) return false;
    if (ownStandingAlef) return true;
    if (j > i + 1) return false; // A vowel or sukun of its own: a real yeh.
    // The marks on the letter before it.
    for (var k = i - 1; k >= 0 && _isMark(chars[k]); k--) {
      if (chars[k] == 0x064E || chars[k] == 0x064B || chars[k] == 0x0670) {
        return true;
      }
    }
    return false;
  }

  static bool _isArabicLetter(int c) =>
      (c >= 0x0620 && c <= 0x064A) ||
      (c >= 0x066E && c <= 0x06D3) ||
      c == 0x06D5;

  /// Smallest line height, as a multiple of font size, that keeps a line's
  /// tallest marks and deepest tails off the lines around it. Measured on
  /// the app's own strings: Nastaleeq stacks rise 1.22em over a 0.96em
  /// ascent, so the font's natural 1.4 lines collide; Noor-e-Huda's
  /// harakat reach 1.37em above and 0.6em below.
  static const double urduMinHeight = 1.8;
  static const double arabicMinHeight = 2.0;

  /// The family for text in [language] (a name such as 'Urdu', as stored in
  /// UserController.selectedLanguage), or null for the system font.
  static String? forLanguage(String? language) => switch (language) {
    'Urdu' => urdu,
    'Arabic' => arabic,
    _ when _systemFontLanguages.contains(language) => null,
    _ => ui,
  };

  /// The family for the app's current language, or null for the system font.
  static String? get current => forLanguage(Get.locale?.languageCode);

  static double? minHeightOf(String? family) => switch (family) {
    urdu => urduMinHeight,
    arabic => arabicMinHeight,
    _ => null,
  };

  /// [height] raised to what [family] (default: the current language's
  /// font) needs, for text styles that set their own line height.
  static double? height(double? height, {String? family}) {
    final min = minHeightOf(family ?? current);
    if (min == null) return height;
    return math.max(height ?? 0, min);
  }

  /// [theme] with every style's line height raised to what [family] needs.
  static TextTheme raiseHeights(TextTheme theme, String family) {
    TextStyle? raise(TextStyle? s) =>
        s?.copyWith(height: height(s.height, family: family));
    return theme.copyWith(
      displayLarge: raise(theme.displayLarge),
      displayMedium: raise(theme.displayMedium),
      displaySmall: raise(theme.displaySmall),
      headlineLarge: raise(theme.headlineLarge),
      headlineMedium: raise(theme.headlineMedium),
      headlineSmall: raise(theme.headlineSmall),
      titleLarge: raise(theme.titleLarge),
      titleMedium: raise(theme.titleMedium),
      titleSmall: raise(theme.titleSmall),
      bodyLarge: raise(theme.bodyLarge),
      bodyMedium: raise(theme.bodyMedium),
      bodySmall: raise(theme.bodySmall),
      labelLarge: raise(theme.labelLarge),
      labelMedium: raise(theme.labelMedium),
      labelSmall: raise(theme.labelSmall),
    );
  }
}
