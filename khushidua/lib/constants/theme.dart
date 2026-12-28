/// The app's single source of visual truth.
///
/// Before this file every screen invented its own padding, radius, shadow and
/// colour, which is what made the app read as a collection of prototypes
/// rather than one product. Nothing outside here should hardcode those values.
library;

import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colors.dart';
import 'fonts.dart';

/// Spacing scale. Every gap, padding and margin picks one of these. The
/// Noor Jumuah app's values (src/theme/tokens.ts), which are 15/16 of the
/// ones this app had, so each step stands where it did.
abstract final class AppSpace {
  /// Between a title and the line under it.
  static const double text = 5;
  static const double xs = 3.75;
  static const double sm = 7.5;
  static const double md = 11.25;
  static const double lg = 15;
  static const double xl = 22.5;
  static const double xxl = 30;
}

/// Corner radii, as Noor's skins set them. [sm] for tiles and controls
/// inside a card, [card] for cards and groups, [lg] for hero blocks,
/// [sheet] for bottom sheets. The rounded skins (Ocean Blue, Rose Garden)
/// soften [card] and [lg].
abstract final class AppRadius {
  static const double sm = 10;
  static double get card => AppPalette.rounded ? 22 : 14;
  static double get lg => AppPalette.rounded ? 26 : 18;
  static const double sheet = 26;
  static const double pill = 999;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get cardAll => BorderRadius.circular(card);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get pillAll => BorderRadius.circular(pill);
}

/// Noor's soft two-layer shadow: a tight contact shadow and a wide, faint
/// one. Stronger on the dark page, where a faint shadow would not show.
abstract final class AppElevation {
  static List<BoxShadow> get card => AppPalette.isDark
      ? const [
          BoxShadow(
            color: Color(0x4D000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x0F0A281E),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x0F0A281E),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ];

  /// For surfaces that float over content (the navbar), cast upwards.
  static List<BoxShadow> get raised => [
    BoxShadow(
      color: const Color(
        0xff14140A,
      ).withValues(alpha: AppPalette.isDark ? 0.4 : 0.12),
      blurRadius: 24,
      offset: const Offset(0, -4),
    ),
  ];
}

/// Motion durations and easing, Noor's.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration sheet = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 320);

  static const Curve curve = Cubic(0.2, 0.8, 0.2, 1);
}

/// Text colours.
abstract final class AppText {
  /// On a brand-filled card ([cardDecoration]).
  static const Color onSurface = Colors.white;
  static Color get onSurfaceMuted => Colors.white.withValues(alpha: 0.78);

  /// On the hero block ([heroDecoration]).
  static Color get onHero => AppColors.onHero;
  static Color get onHeroMuted => AppColors.onHero2;

  /// On the page and on plain cards.
  static Color get onPage => rbluedark;
  static Color get onPageMuted => AppColors.ink3;
}

/// Page and card colours, from [AppColors].
abstract final class AppSurface {
  static Color get page => AppColors.bg;
  static Color get card => AppColors.surface;

  /// A step up from [card], for fields and pressed states on a card.
  static Color get raised => AppColors.surface2;

  /// Hairline dividers and outlines.
  static Color get line => AppColors.line;
}

extension ColorShade on Color {
  /// Darkens by [amount] (0–1) in HSL, clamped so a near-black colour does not
  /// collapse to pure black.
  Color darkenBy(double amount) {
    final hsl = HSLColor.fromColor(this);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.08, 1.0))
        .toColor();
  }

  /// Lightens by [amount] (0–1) in HSL.
  Color lightenBy(double amount) {
    final hsl = HSLColor.fromColor(this);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 0.95))
        .toColor();
  }

  /// A deep shade of this colour, for text and icons drawn on a light tint
  /// of it. Light seeds such as the pastel blues would be unreadable as-is.
  /// In dark mode the tint sits on a dark card, so the ink turns pale.
  Color get ink {
    final hsl = HSLColor.fromColor(this);
    if (AppPalette.isDark) {
      return hsl.withLightness(hsl.lightness.clamp(0.74, 1.0)).toColor();
    }
    return hsl.withLightness(hsl.lightness.clamp(0.0, 0.36)).toColor();
  }

  /// [ink] as it is on the light theme, for text on a surface that stays
  /// white in both themes.
  Color get inkOnWhite {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness(hsl.lightness.clamp(0.0, 0.36)).toColor();
  }

  /// Pulls a colour down until white text sits legibly on it.
  ///
  /// The home palette carries some very light seeds (amber, orange, cyan,
  /// light green); left alone they would render white text unreadable.
  /// Darkening at the token level keeps every call site free of special cases.
  ///
  /// Measured by luminance, not HSL lightness: the old rule capped lightness
  /// at 0.55, but a yellow at 0.55 is still nearly as bright as white (about
  /// 1.2:1), so tile labels on it could not be read. Now the lightness is
  /// lowered only as far as it takes white text to reach
  /// [kMinWhiteTextContrast], so hue and saturation are kept and colours
  /// that already pass are left alone.
  Color get seedForWhiteText => darkenedForWhite(kMinWhiteTextContrast);

  /// This colour, darkened only as far as white text on it reaches [ratio].
  Color darkenedForWhite(double ratio) {
    if (contrastWithWhite >= ratio) return this;
    final hsl = HSLColor.fromColor(this);
    double lo = 0, hi = hsl.lightness;
    for (var i = 0; i < 16; i++) {
      final mid = (lo + hi) / 2;
      if (hsl.withLightness(mid).toColor().contrastWithWhite >= ratio) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return hsl.withLightness(lo).toColor();
  }

  /// WCAG contrast ratio of white text on this colour.
  double get contrastWithWhite => 1.05 / (computeLuminance() + 0.05);
}

/// The least contrast white text may have on a coloured card or tile: the
/// WCAG level for bold and large text, which tile and card labels are.
const double kMinWhiteTextContrast = 3.0;

/// White body text on a fill: WCAG AA for normal text.
const double kBodyWhiteTextContrast = 4.5;

/// Flat fills. Noor draws flat surfaces with one hero block per screen and
/// no gradient cards, so neither does this app any more.
abstract final class AppFill {
  /// [seed], darkened only as far as white text on it needs.
  static Color forSeed(Color seed) => seed.seedForWhiteText;

  /// A neutral surface for unselected states.
  static Color get neutral => AppSurface.card;
}

/// The home screen's category tiles, by age group
/// (0 little kids, 1 older kids, 2 grown ups).
///
/// Little kids get coloured tiles, alternating Noor's soft brand blue and
/// soft gold; older kids and grown ups plain cards with a hairline. Both
/// with ink text: Noor puts no white text on light fills.
abstract final class CategoryPalette {
  static bool isVivid(int ageGroup) => ageGroup == 0;

  static BoxDecoration tileDecoration(int index, int ageGroup) {
    if (isVivid(ageGroup)) {
      return BoxDecoration(
        color: index.isEven ? AppColors.primarySoft : AppColors.accentSoft,
        borderRadius: AppRadius.cardAll,
      );
    }
    return BoxDecoration(
      color: AppSurface.card,
      borderRadius: AppRadius.cardAll,
      border: Border.all(color: AppSurface.line),
    );
  }

  /// Label and fallback-icon colour for a tile.
  static Color contentColor(int index, int ageGroup) {
    if (!isVivid(ageGroup)) return rtext;
    return index.isEven ? AppColors.primaryInk : AppColors.accentInk;
  }
}

/// A card filled with a colour, white text on it: the brand cards.
BoxDecoration cardDecoration(Color seed, {double? radius}) => BoxDecoration(
  color: AppFill.forSeed(seed),
  borderRadius: BorderRadius.circular(radius ?? AppRadius.card),
);

/// The screen's one hero block (the next-prayer card), with
/// [AppText.onHero] text on it.
BoxDecoration heroDecoration({double? radius}) => BoxDecoration(
  color: AppColors.hero,
  borderRadius: BorderRadius.circular(radius ?? AppRadius.lg),
);

/// A plain white card, for lists where a coloured card would be noise.
BoxDecoration plainCardDecoration({double? radius}) => BoxDecoration(
  color: AppSurface.card,
  borderRadius: BorderRadius.circular(radius ?? AppRadius.card),
  // Shadows barely show on a dark page, so a hairline edges the card there.
  border: AppPalette.isDark ? Border.all(color: AppSurface.line) : null,
  boxShadow: AppElevation.card,
);

/// Transparent system bars with icons that suit the page: dark on the light
/// theme, light on the dark one. Before this, a phone in dark mode drew light
/// icons on the light pages — unreadable.
SystemUiOverlayStyle get kAppOverlayStyle => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: AppPalette.isDark
      ? Brightness.light
      : Brightness.dark,
  statusBarBrightness: AppPalette.isDark ? Brightness.dark : Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarIconBrightness: AppPalette.isDark
      ? Brightness.light
      : Brightness.dark,
  systemNavigationBarContrastEnforced: false,
);

/// Material's own surfaces — dialogs, switches, app bars, fields — read from
/// this, so they stop looking like they belong to a different app.
///
/// Built again whenever the language changes (Get.updateLocale rebuilds the
/// whole app), so an Arabic or Urdu interface gets its own font throughout.
ThemeData buildAppTheme() {
  final bool dark = AppPalette.isDark;
  final String? font = AppFonts.current;
  // From Noor's roles, not ColorScheme.fromSeed: a seed scheme invents
  // tints Noor does not have. Text buttons and sliders draw in primary, so
  // it is the ink shade of the brand blue.
  final scheme = ColorScheme(
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: AppColors.primaryInk,
    onPrimary: dark ? AppColors.bg : Colors.white,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.primaryInk,
    secondary: AppColors.accent,
    onSecondary: dark ? AppColors.bg : const Color(0xff1E1300),
    secondaryContainer: AppColors.accentSoft,
    onSecondaryContainer: AppColors.accentInk,
    tertiary: AppColors.good,
    onTertiary: dark ? AppColors.bg : Colors.white,
    error: AppColors.bad,
    onError: dark ? AppColors.bg : Colors.white,
    errorContainer: AppColors.badSoft,
    onErrorContainer: AppColors.bad,
    surface: AppSurface.card,
    onSurface: rtext,
    onSurfaceVariant: AppColors.ink2,
    surfaceContainerLowest: AppSurface.card,
    surfaceContainerLow: AppSurface.card,
    surfaceContainer: AppSurface.card,
    surfaceContainerHigh: AppSurface.raised,
    surfaceContainerHighest: AppSurface.raised,
    outline: AppColors.ink3,
    outlineVariant: AppSurface.line,
    shadow: Colors.black,
    scrim: AppColors.scrim,
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.bg,
    inversePrimary: AppColors.primary,
  );

  final theme = ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppSurface.page,
    canvasColor: AppSurface.card,
    cardColor: AppSurface.card,
    dividerColor: AppSurface.line,
    splashFactory: InkRipple.splashFactory,
    fontFamily: font,
    fontFamilyFallback: AppFonts.fallback,
    appBarTheme: AppBarTheme(
      systemOverlayStyle: kAppOverlayStyle,
      backgroundColor: AppSurface.page,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: rbluedark),
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.display ?? font,
        fontFamilyFallback: AppFonts.fallback,
        color: rbluedark,
        fontSize: AppType.h2,
        fontWeight: AppType.displayWeight,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppSurface.card,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.display ?? font,
        fontFamilyFallback: AppFonts.fallback,
        color: rbluedark,
        fontSize: AppType.h2,
        fontWeight: AppType.displayWeight,
      ),
      contentTextStyle: TextStyle(
        color: rtext,
        fontSize: AppType.body,
        fontFamily: font,
        fontFamilyFallback: AppFonts.fallback,
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      modalBarrierColor: AppColors.scrim,
      backgroundColor: AppSurface.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppSurface.card,
      surfaceTintColor: Colors.transparent,
    ),
    // White thumb in both states; only the track carries the colour. Any
    // activeColor set on a switch overrides this and paints the thumb too.
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? brandFill
            : (dark
                  ? const Color(0xFF3A3F57)
                  : AppColors.ink3.withValues(alpha: 0.45)),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? rbluedark
            : rbluedark.withValues(alpha: 0.4),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? brandFill : null,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: rbluedark),
    iconTheme: IconThemeData(color: rbluedark),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppSurface.card,
      hintStyle: TextStyle(color: AppText.onPageMuted),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.lg,
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.cardAll,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.cardAll,
        borderSide: BorderSide.none,
      ),
      // The one place a border still earns its keep: showing focus.
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.cardAll,
        borderSide: BorderSide(color: rbluedark, width: 1.5),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: rbluedark,
      selectionHandleColor: rbluedark,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: rbluedark,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
  final textTheme = AppType.apply(theme.textTheme, ink: rtext);
  final primaryTextTheme = AppType.apply(
    theme.primaryTextTheme,
    ink: Colors.white,
  );
  if (font == null) {
    return theme.copyWith(
      textTheme: textTheme,
      primaryTextTheme: primaryTextTheme,
    );
  }
  return theme.copyWith(
    textTheme: AppFonts.raiseHeights(textTheme, font),
    primaryTextTheme: AppFonts.raiseHeights(primaryTextTheme, font),
  );
}

/// Noor's type scale (src/theme/tokens.ts, px at text scale 1), on
/// Material's text roles. Display roles take Noor's rounded-skin weight,
/// Nunito 800.
abstract final class AppType {
  static const double hero = 40.5;
  static const double display = 31.5;
  static const double h1 = 26.25;
  static const double title = 21.75;
  static const double h2 = 19.5;
  static const double heading = 15.9;
  static const double body = 15;
  static const double small = 13;
  static const double caption = 12.75;
  static const double label = 12.3;
  static const double eyebrow = 11.1;

  /// Nunito 800 on the rounded skins, EB Garamond 500 on the others.
  static FontWeight get displayWeight =>
      AppPalette.rounded ? FontWeight.w800 : FontWeight.w500;

  static TextTheme apply(TextTheme base, {required Color ink}) {
    TextStyle? s(TextStyle? t, double size, FontWeight weight) =>
        t?.copyWith(fontSize: size, fontWeight: weight, color: ink);
    // Headings in the display face (EB Garamond on the classic skins).
    TextStyle? d(TextStyle? t, double size) => t?.copyWith(
      fontSize: size,
      fontWeight: displayWeight,
      color: ink,
      fontFamily: AppFonts.display ?? t.fontFamily,
    );
    return base.copyWith(
      displayLarge: d(base.displayLarge, hero),
      displayMedium: d(base.displayMedium, display),
      displaySmall: d(base.displaySmall, h1),
      headlineLarge: d(base.headlineLarge, h1),
      headlineMedium: d(base.headlineMedium, title),
      headlineSmall: d(base.headlineSmall, h2),
      titleLarge: d(base.titleLarge, h2),
      titleMedium: s(base.titleMedium, heading, FontWeight.w700),
      titleSmall: s(base.titleSmall, body, FontWeight.w700),
      bodyLarge: s(base.bodyLarge, body, FontWeight.w400),
      bodyMedium: s(base.bodyMedium, body, FontWeight.w400),
      bodySmall: s(base.bodySmall, small, FontWeight.w400),
      labelLarge: s(base.labelLarge, caption, FontWeight.w700),
      labelMedium: s(base.labelMedium, label, FontWeight.w600),
      labelSmall: s(base.labelSmall, eyebrow, FontWeight.w700),
    );
  }
}
