/// The languages content is written in, by Firestore field name.
///
/// Field names keep the spellings already stored in Firestore
/// (`gujrati`, `mandrain`, `portugese`, `telgu`); the labels are spelt
/// properly. Pure Dart, so it can be unit tested.
library;

class ContentLanguage {
  const ContentLanguage(this.field, this.label, {this.rtl = false});

  /// The Firestore field that holds this language.
  final String field;
  final String label;

  /// Right-to-left script.
  final bool rtl;
}

/// Arabic and English first: they are required. Then Urdu, the app's other
/// main language, then the rest alphabetically.
const List<ContentLanguage> kContentLanguages = [
  ContentLanguage('arabic', 'Arabic', rtl: true),
  ContentLanguage('english', 'English'),
  ContentLanguage('urdu', 'Urdu', rtl: true),
  ContentLanguage('bengali', 'Bengali'),
  ContentLanguage('french', 'French'),
  ContentLanguage('german', 'German'),
  ContentLanguage('gujrati', 'Gujarati'),
  ContentLanguage('hindi', 'Hindi'),
  ContentLanguage('indonesian', 'Indonesian'),
  ContentLanguage('japanese', 'Japanese'),
  ContentLanguage('malay', 'Malay'),
  ContentLanguage('mandrain', 'Mandarin'),
  ContentLanguage('marathi', 'Marathi'),
  ContentLanguage('portugese', 'Portuguese'),
  ContentLanguage('punjabi', 'Punjabi'),
  ContentLanguage('russian', 'Russian'),
  ContentLanguage('sindhi', 'Sindhi', rtl: true),
  ContentLanguage('spanish', 'Spanish'),
  ContentLanguage('tamil', 'Tamil'),
  ContentLanguage('telgu', 'Telugu'),
  ContentLanguage('turkish', 'Turkish'),
];

/// A dua's meaning in today's Arabic, for readers whose app language is
/// Arabic. Not to be confused with `arabic`, which for a dua is the original
/// text being translated.
const ContentLanguage kModernArabic =
    ContentLanguage('modernArabic', 'Arabic (modern)', rtl: true);

/// The languages a dua is translated into: every language, with Arabic
/// standing for [kModernArabic] rather than the dua's own text.
List<ContentLanguage> get kTranslationLanguages => [
      for (final l in kContentLanguages)
        l.field == 'arabic' ? kModernArabic : l,
    ];

/// The languages "Benefits & Virtues" can be written in: all 21, Arabic
/// included. (Unlike a translation, a benefit is prose about the dua, so an
/// Arabic version is a separate text.) English is stored under `benefits`,
/// the rest under `benefitsTranslations.<field>`.
List<ContentLanguage> get kBenefitLanguages => kContentLanguages;

/// [kBenefitLanguages] without English.
List<ContentLanguage> get kBenefitTranslationLanguages =>
    kBenefitLanguages.where((l) => l.field != 'english').toList();

/// The age groups, in the app's order (0 little kids, 1 older kids,
/// 2 grown-ups), with the Firestore flag that shows content to each.
enum AgeGroup {
  littleKids('littleKids', 'Little Kids'),
  olderKids('olderKids', 'Older Kids'),
  grownUps('grownUps', 'Grown-ups');

  const AgeGroup(this.field, this.label);
  final String field;
  final String label;
}
