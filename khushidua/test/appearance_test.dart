import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khushidua/constants/colors.dart';
import 'package:khushidua/constants/fonts.dart';
import 'package:khushidua/constants/theme.dart';
import 'package:khushidua/controllers/appearanceController.dart';

void main() {
  tearDown(() => AppPalette.skin = AppPalette.defaultSkin);

  group('themes', () {
    test('offers Noor\'s eight pickable skins, Ocean Blue by default', () {
      expect(AppPalette.pickable.keys, [
        'green',
        'light',
        'blue',
        'pink',
        'desert',
        'sepia',
        'night',
        'ramadan',
      ]);
      expect(AppPalette.defaultSkin, 'blue');
      for (final skin in [...AppPalette.pickable.keys, 'contrast', 'eid']) {
        expect(AppPalette.all, contains(skin));
      }
    });

    test('carries Noor\'s values', () {
      // Spot checks against noor-app/src/theme/palettes.
      expect(AppPalette.all['green']!.accent, const Color(0xFF86672A));
      expect(AppPalette.all['sepia']!.ink3, const Color(0xFF64523B));
      expect(AppPalette.all['blue']!.primary, const Color(0xFF2763C6));
      expect(AppPalette.all['night']!.bg, const Color(0xFF0F1512));
    });

    test('only Night and Ramadan Lantern are dark; blue and pink rounded', () {
      final dark = [
        for (final e in AppPalette.all.entries)
          if (e.value.dark) e.key,
      ];
      final rounded = [
        for (final e in AppPalette.all.entries)
          if (e.value.rounded) e.key,
      ];
      expect(dark, ['night', 'ramadan']);
      expect(rounded, ['blue', 'pink']);
    });

    test('white text reads on every skin\'s brand fill', () {
      for (final skin in AppPalette.all.keys) {
        AppPalette.skin = skin;
        expect(
          brandFill.contrastWithWhite,
          greaterThanOrEqualTo(
            AppPalette.isDark ? kBodyWhiteTextContrast : kMinWhiteTextContrast,
          ),
          reason: skin,
        );
      }
    });

    test(
      'rounded skins use Nunito, the others Hanken Grotesk and Garamond',
      () {
        AppPalette.skin = 'blue';
        expect(AppFonts.forLanguage('English'), AppFonts.nunito);
        expect(AppRadius.card, 22);
        AppPalette.skin = 'green';
        expect(AppFonts.forLanguage('English'), AppFonts.hanken);
        expect(AppRadius.card, 14);
        expect(AppType.displayWeight, FontWeight.w500);
      },
    );
  });

  group('readers from before themes', () {
    test('keep a stored theme', () {
      expect(
        AppearanceController.themeFromPrefs(
          theme: 'sepia',
          oldMode: 'dark',
          platformIsDark: true,
        ),
        'sepia',
      );
    });

    test('who chose dark get Night, everyone else Ocean Blue', () {
      String from(String? mode, {bool phoneDark = false}) =>
          AppearanceController.themeFromPrefs(
            theme: null,
            oldMode: mode,
            platformIsDark: phoneDark,
          );
      expect(from('dark'), 'night');
      expect(from('system', phoneDark: true), 'night');
      expect(from('system'), 'blue');
      expect(from('light', phoneDark: true), 'blue');
      expect(from(null, phoneDark: true), 'blue');
    });
  });

  group('the skin on screen', () {
    String skin(
      String theme, {
      bool contrast = false,
      bool festive = true,
      Season? season,
    }) => AppearanceController.effectiveSkin(
      theme: theme,
      highContrast: contrast,
      festive: festive,
      season: season,
    );

    test('is the theme on ordinary days', () {
      expect(skin('desert'), 'desert');
    });

    test('is Ramadan Lantern in Ramadan and Eid on Eid', () {
      expect(skin('blue', season: Season.ramadan), 'ramadan');
      expect(skin('blue', season: Season.eid), 'eid');
      // Night readers keep a dark look on Eid.
      expect(skin('night', season: Season.eid), 'ramadan');
    });

    test('ignores the seasons with festive themes off', () {
      expect(skin('blue', festive: false, season: Season.ramadan), 'blue');
    });

    test('is High contrast whenever that is on', () {
      expect(skin('pink', contrast: true), 'contrast');
      expect(skin('pink', contrast: true, season: Season.eid), 'contrast');
    });
  });

  test('seasons follow the Hijri calendar as in Noor', () {
    expect(AppearanceController.seasonOn(8, 29), isNull);
    expect(AppearanceController.seasonOn(9, 1), Season.ramadan);
    expect(AppearanceController.seasonOn(9, 30), Season.ramadan);
    expect(AppearanceController.seasonOn(10, 3), Season.eid);
    expect(AppearanceController.seasonOn(10, 4), isNull);
    expect(AppearanceController.seasonOn(12, 9), isNull);
    expect(AppearanceController.seasonOn(12, 10), Season.eid);
    expect(AppearanceController.seasonOn(12, 13), Season.eid);
    expect(AppearanceController.seasonOn(12, 14), isNull);
  });
}
