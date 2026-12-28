import 'package:flutter/material.dart';

import 'theme.dart' show ColorShade, kBodyWhiteTextContrast;

/// The skins of the Noor Jumuah app (noor-app/src/theme/palettes), so the
/// two Learning Souls apps share one design system. Chosen in Settings →
/// Theme; see AppearanceController.
///
/// Every token reads [AppPalette.current], so screens need no context to
/// pick a colour. Changing the skin rebuilds the whole app.
abstract final class AppPalette {
  /// Skins a reader can pick, in the order the picker lists them, with
  /// their names. High contrast is a switch of its own, and Eid is only
  /// ever shown on Eid, so neither is listed.
  static const Map<String, String> pickable = {
    'green': 'Masjid Green',
    'light': 'Daylight',
    'blue': 'Ocean Blue',
    'pink': 'Rose Garden',
    'desert': 'Desert Dunes',
    'sepia': 'Sepia Reading',
    'night': 'Night',
    'ramadan': 'Ramadan Lantern',
  };

  /// The default: Khushii Dua's own blue.
  static const String defaultSkin = 'blue';

  static const Map<String, Palette> all = {
    'green': _green,
    'light': _light,
    'blue': _blue,
    'pink': _pink,
    'desert': _desert,
    'sepia': _sepia,
    'night': _night,
    'ramadan': _ramadan,
    'contrast': _contrast,
    'eid': _eid,
  };

  /// The skin on screen, after High contrast and the festive looks.
  static String skin = defaultSkin;

  static Palette get current => all[skin] ?? _blue;
  static bool get isDark => current.dark;
  static bool get rounded => current.rounded;
}

/// Colour roles of the skin on screen.
abstract final class AppColors {
  /// The page behind everything.
  static Color get bg => AppPalette.current.bg;

  /// Cards and grouped lists.
  static Color get surface => AppPalette.current.surface;

  /// A step up from [surface]: fields, tracks, pressed rows.
  static Color get surface2 => AppPalette.current.surface2;

  /// Hairline dividers and outlines.
  static Color get line => AppPalette.current.line;

  /// Main text.
  static Color get ink => AppPalette.current.ink;

  /// Secondary text.
  static Color get ink2 => AppPalette.current.ink2;

  /// Quiet text: captions, hints.
  static Color get ink3 => AppPalette.current.ink3;

  /// The brand colour as Noor fills with it. Fills with white text on them use [brandFill], which is this deepened where white would not read on it.
  static Color get primary => AppPalette.current.primary;

  /// Text on [primary] as Noor draws it.
  static Color get onPrimary => AppPalette.current.onPrimary;

  /// A light fill of the brand colour, for chips and selected rows.
  static Color get primarySoft => AppPalette.current.primarySoft;

  /// The brand colour as text and icons on the page.
  static Color get primaryInk => AppPalette.current.primaryInk;

  /// The second colour, for warm highlights.
  static Color get accent => AppPalette.current.accent;

  /// Text on [accent].
  static Color get onAccent => AppPalette.current.onAccent;

  /// A light fill of [accent].
  static Color get accentSoft => AppPalette.current.accentSoft;

  /// [accent] as text and icons on the page.
  static Color get accentInk => AppPalette.current.accentInk;

  /// The one hero block per screen (the next-prayer card).
  static Color get hero => AppPalette.current.hero;

  /// Text on [hero].
  static Color get onHero => AppPalette.current.onHero;

  /// Quieter text on [hero].
  static Color get onHero2 => AppPalette.current.onHero2;

  /// On the hero: progress and the sun on its path.
  static Color get sun => AppPalette.current.sun;

  /// Success.
  static Color get good => AppPalette.current.good;

  /// A light fill of [good].
  static Color get goodSoft => AppPalette.current.goodSoft;

  /// Warning.
  static Color get warn => AppPalette.current.warn;

  /// A light fill of [warn].
  static Color get warnSoft => AppPalette.current.warnSoft;

  /// Error.
  static Color get bad => AppPalette.current.bad;

  /// A light fill of [bad].
  static Color get badSoft => AppPalette.current.badSoft;

  /// Behind bottom sheets and dialogs.
  static Color get scrim => AppPalette.current.scrim;
}

/// The colours of one skin, Noor's role names.
class Palette {
  const Palette({
    required this.dark,
    required this.rounded,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.line,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.primaryInk,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.accentInk,
    required this.hero,
    required this.onHero,
    required this.onHero2,
    required this.sun,
    required this.good,
    required this.goodSoft,
    required this.warn,
    required this.warnSoft,
    required this.bad,
    required this.badSoft,
    required this.scrim,
  });

  /// A dark page.
  final bool dark;

  /// Noor's rounded look (Ocean Blue, Rose Garden): Nunito throughout and
  /// softer corners. The others use Hanken Grotesk with EB Garamond
  /// headings.
  final bool rounded;

  /// The page behind everything.
  final Color bg;

  /// Cards and grouped lists.
  final Color surface;

  /// A step up from [surface]: fields, tracks, pressed rows.
  final Color surface2;

  /// Hairline dividers and outlines.
  final Color line;

  /// Main text.
  final Color ink;

  /// Secondary text.
  final Color ink2;

  /// Quiet text: captions, hints.
  final Color ink3;

  /// The brand colour as Noor fills with it. Fills with white text on them use [brandFill], which is this deepened where white would not read on it.
  final Color primary;

  /// Text on [primary] as Noor draws it.
  final Color onPrimary;

  /// A light fill of the brand colour, for chips and selected rows.
  final Color primarySoft;

  /// The brand colour as text and icons on the page.
  final Color primaryInk;

  /// The second colour, for warm highlights.
  final Color accent;

  /// Text on [accent].
  final Color onAccent;

  /// A light fill of [accent].
  final Color accentSoft;

  /// [accent] as text and icons on the page.
  final Color accentInk;

  /// The one hero block per screen (the next-prayer card).
  final Color hero;

  /// Text on [hero].
  final Color onHero;

  /// Quieter text on [hero].
  final Color onHero2;

  /// On the hero: progress and the sun on its path.
  final Color sun;

  /// Success.
  final Color good;

  /// A light fill of [good].
  final Color goodSoft;

  /// Warning.
  final Color warn;

  /// A light fill of [warn].
  final Color warnSoft;

  /// Error.
  final Color bad;

  /// A light fill of [bad].
  final Color badSoft;

  /// Behind bottom sheets and dialogs.
  final Color scrim;
}

const _green = Palette(
  dark: false,
  rounded: false,
  bg: Color(0xFFF4EFE4),
  surface: Color(0xFFFFFDF7),
  surface2: Color(0xFFECE5D6),
  line: Color(0xFFE2D8C4),
  ink: Color(0xFF1B2620),
  ink2: Color(0xFF4A564E),
  ink3: Color(0xFF5F6963),
  primary: Color(0xFF1C5A45),
  onPrimary: Color(0xFFFFFFFF),
  primarySoft: Color(0xFFE0EBE3),
  primaryInk: Color(0xFF1C5A45),
  accent: Color(0xFF86672A),
  onAccent: Color(0xFFFFFFFF),
  accentSoft: Color(0xFFF1E7CF),
  accentInk: Color(0xFF7A5C22),
  hero: Color(0xFF1C5A45),
  onHero: Color(0xFFF8F2E2),
  onHero2: Color(0xFFCFDCCF),
  sun: Color(0xFFE2C47E),
  good: Color(0xFF1B6E45),
  goodSoft: Color(0xFFDCF0E4),
  warn: Color(0xFF9A5800),
  warnSoft: Color(0xFFFBEBD3),
  bad: Color(0xFFB3261E),
  badSoft: Color(0xFFF9DEDC),
  scrim: Color(0x6B141814),
);

const _light = Palette(
  dark: false,
  rounded: false,
  bg: Color(0xFFFAFAF7),
  surface: Color(0xFFFFFFFF),
  surface2: Color(0xFFF0F0EB),
  line: Color(0xFFE6E5DF),
  ink: Color(0xFF17191C),
  ink2: Color(0xFF474B52),
  ink3: Color(0xFF5C6169),
  primary: Color(0xFF14594A),
  onPrimary: Color(0xFFFFFFFF),
  primarySoft: Color(0xFFE2EEEA),
  primaryInk: Color(0xFF14594A),
  accent: Color(0xFF8C6420),
  onAccent: Color(0xFFFFFFFF),
  accentSoft: Color(0xFFF5ECD9),
  accentInk: Color(0xFF7A5718),
  hero: Color(0xFF14594A),
  onHero: Color(0xFFF7F3E8),
  onHero2: Color(0xFFCADBD4),
  sun: Color(0xFFE6C887),
  good: Color(0xFF1B6E45),
  goodSoft: Color(0xFFDCF0E4),
  warn: Color(0xFF9A5800),
  warnSoft: Color(0xFFFBEBD3),
  bad: Color(0xFFB3261E),
  badSoft: Color(0xFFF9DEDC),
  scrim: Color(0x6B141814),
);

const _blue = Palette(
  dark: false,
  rounded: true,
  bg: Color(0xFFEEF5FF),
  surface: Color(0xFFFFFFFF),
  surface2: Color(0xFFDCE9FB),
  line: Color(0xFFD1E0F4),
  ink: Color(0xFF12223A),
  ink2: Color(0xFF3A4F6E),
  ink3: Color(0xFF55698A),
  primary: Color(0xFF2763C6),
  onPrimary: Color(0xFFFFFFFF),
  primarySoft: Color(0xFFD9E7FB),
  primaryInk: Color(0xFF1F55AD),
  accent: Color(0xFFC98A1E),
  onAccent: Color(0xFF1E1300),
  accentSoft: Color(0xFFFBEBCF),
  accentInk: Color(0xFF8A5A0C),
  hero: Color(0xFFCFE2FB),
  onHero: Color(0xFF0F2752),
  onHero2: Color(0xFF3A527A),
  sun: Color(0xFF2763C6),
  good: Color(0xFF1B6E45),
  goodSoft: Color(0xFFDCF0E4),
  warn: Color(0xFF9A5800),
  warnSoft: Color(0xFFFBEBD3),
  bad: Color(0xFFB3261E),
  badSoft: Color(0xFFF9DEDC),
  scrim: Color(0x6B141814),
);

const _pink = Palette(
  dark: false,
  rounded: true,
  bg: Color(0xFFFFF2F6),
  surface: Color(0xFFFFFFFF),
  surface2: Color(0xFFFCE3EB),
  line: Color(0xFFF6D5DF),
  ink: Color(0xFF3B1C2A),
  ink2: Color(0xFF6A4253),
  ink3: Color(0xFF7E5767),
  primary: Color(0xFFB93A72),
  onPrimary: Color(0xFFFFFFFF),
  primarySoft: Color(0xFFFBDDE8),
  primaryInk: Color(0xFFA2305F),
  accent: Color(0xFFB04672),
  onAccent: Color(0xFFFFFFFF),
  accentSoft: Color(0xFFFBE3EC),
  accentInk: Color(0xFF9C2F5C),
  hero: Color(0xFFF8CFDD),
  onHero: Color(0xFF3E1427),
  onHero2: Color(0xFF6E3A52),
  sun: Color(0xFFB93A72),
  good: Color(0xFF1B6E45),
  goodSoft: Color(0xFFDCF0E4),
  warn: Color(0xFF9A5800),
  warnSoft: Color(0xFFFBEBD3),
  bad: Color(0xFFB3261E),
  badSoft: Color(0xFFF9DEDC),
  scrim: Color(0x6B141814),
);

const _desert = Palette(
  dark: false,
  rounded: false,
  bg: Color(0xFFF3E8D6),
  surface: Color(0xFFFFF9EF),
  surface2: Color(0xFFEADBC3),
  line: Color(0xFFE0CFB2),
  ink: Color(0xFF2E2014),
  ink2: Color(0xFF5B4632),
  ink3: Color(0xFF6E5944),
  primary: Color(0xFFA4532C),
  onPrimary: Color(0xFFFFFFFF),
  primarySoft: Color(0xFFF2DCCB),
  primaryInk: Color(0xFF8A4322),
  accent: Color(0xFF2F6E69),
  onAccent: Color(0xFFFFFFFF),
  accentSoft: Color(0xFFD5E8E4),
  accentInk: Color(0xFF255A56),
  hero: Color(0xFF7A3E1F),
  onHero: Color(0xFFFBEFDF),
  onHero2: Color(0xFFE9CFB4),
  sun: Color(0xFFE8C08A),
  good: Color(0xFF1B6E45),
  goodSoft: Color(0xFFDCF0E4),
  warn: Color(0xFF9A5800),
  warnSoft: Color(0xFFFBEBD3),
  bad: Color(0xFFB3261E),
  badSoft: Color(0xFFF9DEDC),
  scrim: Color(0x6B141814),
);

const _sepia = Palette(
  dark: false,
  rounded: false,
  bg: Color(0xFFE9DDC4),
  surface: Color(0xFFF3E9D3),
  surface2: Color(0xFFE0D1B3),
  line: Color(0xFFD5C3A0),
  ink: Color(0xFF3A2D1C),
  ink2: Color(0xFF5C4A33),
  ink3: Color(0xFF64523B),
  primary: Color(0xFF6E4A1E),
  onPrimary: Color(0xFFFFF8EA),
  primarySoft: Color(0xFFE3D2AE),
  primaryInk: Color(0xFF6E4A1E),
  accent: Color(0xFF8E6A2B),
  onAccent: Color(0xFFFFF8EA),
  accentSoft: Color(0xFFE6D6B2),
  accentInk: Color(0xFF6E4F1C),
  hero: Color(0xFF5E3F1C),
  onHero: Color(0xFFFBF1DC),
  onHero2: Color(0xFFE4D3B0),
  sun: Color(0xFFEBCB86),
  good: Color(0xFF1B6E45),
  goodSoft: Color(0xFFDCF0E4),
  warn: Color(0xFF9A5800),
  warnSoft: Color(0xFFFBEBD3),
  bad: Color(0xFFB3261E),
  badSoft: Color(0xFFF9DEDC),
  scrim: Color(0x6B141814),
);

const _night = Palette(
  dark: true,
  rounded: false,
  bg: Color(0xFF0F1512),
  surface: Color(0xFF161F1B),
  surface2: Color(0xFF1E2924),
  line: Color(0xFF26322C),
  ink: Color(0xFFECE6D7),
  ink2: Color(0xFFB8B5A8),
  ink3: Color(0xFF9A998E),
  primary: Color(0xFF7CC4A2),
  onPrimary: Color(0xFF0A1510),
  primarySoft: Color(0xFF1A3328),
  primaryInk: Color(0xFF8FD3B3),
  accent: Color(0xFFCDAA62),
  onAccent: Color(0xFF1A1405),
  accentSoft: Color(0xFF2E2716),
  accentInk: Color(0xFFD9B86C),
  hero: Color(0xFF173E31),
  onHero: Color(0xFFF2EAD8),
  onHero2: Color(0xFFC6C0AE),
  sun: Color(0xFFD9B86C),
  good: Color(0xFF5CCB8E),
  goodSoft: Color(0xFF163526),
  warn: Color(0xFFF0B25A),
  warnSoft: Color(0xFF3A2A12),
  bad: Color(0xFFFF8A80),
  badSoft: Color(0xFF3D1A18),
  scrim: Color(0x6B141814),
);

const _ramadan = Palette(
  dark: true,
  rounded: false,
  bg: Color(0xFF0E1222),
  surface: Color(0xFF151A2E),
  surface2: Color(0xFF1E2540),
  line: Color(0xFF262D48),
  ink: Color(0xFFEEEBDF),
  ink2: Color(0xFFBDBBAF),
  ink3: Color(0xFF9C9A8F),
  primary: Color(0xFFE9B54F),
  onPrimary: Color(0xFF1D1405),
  primarySoft: Color(0xFF3A3020),
  primaryInk: Color(0xFFF0C66E),
  accent: Color(0xFF7FD0CB),
  onAccent: Color(0xFF04191A),
  accentSoft: Color(0xFF173638),
  accentInk: Color(0xFF8FD9D4),
  hero: Color(0xFF1C2347),
  onHero: Color(0xFFF6EEDB),
  onHero2: Color(0xFFC9C3B0),
  sun: Color(0xFFE9B54F),
  good: Color(0xFF6FD3A0),
  goodSoft: Color(0xFF15352A),
  warn: Color(0xFFF3B65F),
  warnSoft: Color(0xFF3A2C14),
  bad: Color(0xFFFF8F86),
  badSoft: Color(0xFF3E1C1C),
  scrim: Color(0x6B141814),
);

const _contrast = Palette(
  dark: false,
  rounded: false,
  bg: Color(0xFFFFFFFF),
  surface: Color(0xFFFFFFFF),
  surface2: Color(0xFFEFEFEF),
  line: Color(0xFF000000),
  ink: Color(0xFF000000),
  ink2: Color(0xFF141414),
  ink3: Color(0xFF2B2B2B),
  primary: Color(0xFF00513D),
  onPrimary: Color(0xFFFFFFFF),
  primarySoft: Color(0xFFE3F2EC),
  primaryInk: Color(0xFF00402F),
  accent: Color(0xFF7A4A00),
  onAccent: Color(0xFFFFFFFF),
  accentSoft: Color(0xFFFFF0D6),
  accentInk: Color(0xFF5C3700),
  hero: Color(0xFF000000),
  onHero: Color(0xFFFFFFFF),
  onHero2: Color(0xFFE6E6E6),
  sun: Color(0xFFFFFFFF),
  good: Color(0xFF0B5D2E),
  goodSoft: Color(0xFFDCF0E4),
  warn: Color(0xFF7A4100),
  warnSoft: Color(0xFFFBEBD3),
  bad: Color(0xFF8E0D07),
  badSoft: Color(0xFFF9DEDC),
  scrim: Color(0x6B141814),
);

const _eid = Palette(
  dark: false,
  rounded: false,
  bg: Color(0xFFF3F6EF),
  surface: Color(0xFFFFFFFF),
  surface2: Color(0xFFE6EEE2),
  line: Color(0xFFD6E2D4),
  ink: Color(0xFF14261C),
  ink2: Color(0xFF3F5547),
  ink3: Color(0xFF56695D),
  primary: Color(0xFF0F6B47),
  onPrimary: Color(0xFFFFFFFF),
  primarySoft: Color(0xFFDDEFE3),
  primaryInk: Color(0xFF0D5E3E),
  accent: Color(0xFFC9962B),
  onAccent: Color(0xFF1E1404),
  accentSoft: Color(0xFFF6E9C8),
  accentInk: Color(0xFF7E5A12),
  hero: Color(0xFF0C4A33),
  onHero: Color(0xFFFBF4DF),
  onHero2: Color(0xFFD2E3D4),
  sun: Color(0xFFF2C84B),
  good: Color(0xFF1B6E45),
  goodSoft: Color(0xFFDCF0E4),
  warn: Color(0xFF9A5800),
  warnSoft: Color(0xFFFBEBD3),
  bad: Color(0xFFB3261E),
  badSoft: Color(0xFFF9DEDC),
  scrim: Color(0x6B141814),
);

/// Quiet icons and hints.
Color get rhint => AppColors.ink3;

/// Body text on the page.
Color get rtext => AppColors.ink;

/// The brand colour, as a seed for cards.
Color get kBrand => AppColors.primary;

/// The brand colour for fills with white text on them: cards, buttons,
/// selected pills, badges. [AppColors.primary] itself, unless it is too
/// light for white text (Night's mint, Ramadan's gold).
///
/// Dark skins have light primaries (mint, gold), so their fills are deepened
/// further, until small white text on them reads too.
Color get brandFill => AppPalette.isDark
    ? AppColors.primary.darkenedForWhite(kBodyWhiteTextContrast)
    : AppColors.primary.seedForWhiteText;

/// The brand colour as ink: text and icons on the page.
Color get rbluedark => AppColors.primaryInk;
