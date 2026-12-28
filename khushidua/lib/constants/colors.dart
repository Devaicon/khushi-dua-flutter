import 'package:flutter/material.dart';

/// Which palette the colour tokens resolve to. Set by AppearanceController;
/// read by every token that differs between light and dark.
abstract final class AppPalette {
  static bool isDark = false;
}

/// Colour roles from the Noor Jumuah app's design system, so the two
/// Learning Souls apps look like one family (noor-app/src/theme/palettes).
///
/// Light is Noor's Ocean Blue skin, unchanged. Dark keeps Khushii Dua's own
/// navy page, with Ocean Blue's roles lightened to read on it. Prefer these
/// role names in new code; the older names below map onto them.
abstract final class AppColors {
  static bool get _d => AppPalette.isDark;

  /// The page behind everything.
  static Color get bg => _d ? const Color(0xff0E1120) : const Color(0xffEEF5FF);

  /// Cards and grouped lists.
  static Color get surface =>
      _d ? const Color(0xff1A1E31) : const Color(0xffFFFFFF);

  /// A step up from [surface]: fields, tracks, pressed rows.
  static Color get surface2 =>
      _d ? const Color(0xff252A40) : const Color(0xffDCE9FB);

  /// Hairline dividers and outlines.
  static Color get line =>
      _d ? const Color(0x14FFFFFF) : const Color(0xffD1E0F4);

  /// Text: main, secondary, and quiet (captions, hints).
  static Color get ink =>
      _d ? const Color(0xffE6E8F2) : const Color(0xff12223A);
  static Color get ink2 =>
      _d ? const Color(0xffB9C0D6) : const Color(0xff3A4F6E);
  static Color get ink3 =>
      _d ? const Color(0xff8E97B3) : const Color(0xff55698A);

  /// The brand blue, for fills (buttons, selected states, brand cards) with
  /// [onPrimary] on them. The same in both themes: it reads on the navy page.
  static const Color primary = Color(0xff2763C6);
  static const Color onPrimary = Color(0xffFFFFFF);

  /// The brand blue as text and icons on the page.
  static Color get primaryInk =>
      _d ? const Color(0xff8DB4F5) : const Color(0xff1F55AD);

  /// A light fill of the brand blue, for chips and selected rows.
  static Color get primarySoft =>
      _d ? const Color(0xff1D2C4D) : const Color(0xffD9E7FB);

  /// Gold, for the few warm highlights (donation, stars).
  static Color get accent =>
      _d ? const Color(0xffD9A441) : const Color(0xffC98A1E);
  static Color get accentSoft =>
      _d ? const Color(0xff3A2E17) : const Color(0xffFBEBCF);
  static Color get accentInk =>
      _d ? const Color(0xffE7BE6A) : const Color(0xff8A5A0C);

  /// The one hero block per screen (the next-prayer card), and its text.
  static Color get hero =>
      _d ? const Color(0xff1B2A4C) : const Color(0xffCFE2FB);
  static Color get onHero =>
      _d ? const Color(0xffEAF1FF) : const Color(0xff0F2752);
  static Color get onHero2 =>
      _d ? const Color(0xffAFC0E0) : const Color(0xff3A527A);

  /// Success, warning and error, with light fills of each.
  static Color get good =>
      _d ? const Color(0xff5CCB8E) : const Color(0xff1B6E45);
  static Color get goodSoft =>
      _d ? const Color(0xff17342A) : const Color(0xffDCF0E4);
  static Color get warn =>
      _d ? const Color(0xffF0B25A) : const Color(0xff9A5800);
  static Color get warnSoft =>
      _d ? const Color(0xff3A2C14) : const Color(0xffFBEBD3);
  static Color get bad =>
      _d ? const Color(0xffFF8A80) : const Color(0xffB3261E);
  static Color get badSoft =>
      _d ? const Color(0xff3D1E1E) : const Color(0xffF9DEDC);

  /// Behind bottom sheets and dialogs.
  static const Color scrim = Color(0x6B141814);
}

const Color rwhite = Color(0xffffffff);
const Color rblack = Color(0xff000000);

/// Quiet icons and hints.
Color get rhint => AppColors.ink3;

/// Body text on the page.
Color get rtext => AppColors.ink;

/// The brand blue, for fills: cards, buttons, selected states, in both
/// themes, with white text on it.
const Color kBrand = AppColors.primary;

/// The brand blue as text and icons on white.
const Color kBrandInk = Color(0xff1F55AD);

/// The brand blue as text and icons on the dark page.
const Color kBrandInkDark = Color(0xff8DB4F5);

/// The brand blue for small filled controls — buttons, selected pills,
/// badges. The same in both themes.
Color get brandFill => AppColors.primary;

/// The brand colour as ink: text and icons on the page, and the tints made
/// from it.
Color get rbluedark => AppColors.primaryInk;
