class DuaModel {
  String id = '';
  String arabic = '';

  /// The meaning in today's Arabic: the translation shown to readers whose
  /// app language is Arabic. [arabic] is the original dua text itself.
  String modernArabic = '';
  String bengali = '';
  String transliteration = '';
  String english = '';
  String french = '';
  String german = '';
  String gujrati = '';
  String hindi = '';
  String indonesian = '';
  String japanese = '';
  String malay = '';
  String mandrain = '';
  String marathi = '';
  String portugese = '';
  String punjabi = '';
  String russian = '';
  String sindhi = '';
  String spanish = '';
  String tamil = '';
  String telgu = '';
  String turkish = '';
  String urdu = '';
  DateTime createdAt = DateTime.now();
  DateTime updatedAt = DateTime.now();
  bool isEnabled = true;
  int order = 0;
  bool littleKids = true;
  bool olderKids = true;
  bool grownUps = true;
  List<String> subCategoryIds = [];
  String littleKidsAudio = "";
  String olderKidsAudio = "";
  String grownUpsAudio = "";
  String? englishTranslation = "";
  String? urduTranslation = '';
  List<Map<String, dynamic>>? benefits; // Benefits data (List format)
  String? benefitsString; // Benefits data (String format), in English

  /// Benefits in the other languages, by dua field name (`urdu`,
  /// `gujrati`, …), written by the admin panel.
  Map<String, String> benefitsTranslations = {};

  DuaModel({
    required this.id,
    required this.createdAt,
    required this.arabic,
    required this.bengali,
    required this.transliteration,
    required this.english,
    required this.french,
    required this.german,
    required this.gujrati,
    required this.hindi,
    required this.indonesian,
    required this.isEnabled,
    required this.japanese,
    required this.subCategoryIds,
    required this.malay,
    required this.mandrain,
    required this.marathi,
    required this.portugese,
    required this.punjabi,
    required this.russian,
    required this.sindhi,
    required this.spanish,
    required this.tamil,
    required this.telgu,
    required this.turkish,
    required this.updatedAt,
    required this.urdu,
    required this.order,
    required this.grownUps,
    required this.littleKids,
    required this.olderKids,
    required this.grownUpsAudio,
    required this.littleKidsAudio,
    required this.olderKidsAudio,
    this.modernArabic = '',
    this.englishTranslation,
    this.urduTranslation,
    this.benefits,
    this.benefitsString,
    Map<String, String>? benefitsTranslations,
  }) : benefitsTranslations = benefitsTranslations ?? {};

  /// Safely parses benefits field which might be a List, String, or null
  static List<Map<String, dynamic>>? _parseBenefitsList(dynamic benefits) {
    if (benefits == null) {
      return null;
    }

    // If it's already a List
    if (benefits is List) {
      try {
        var result = benefits
            .map(
              (item) => item is Map<String, dynamic>
                  ? item
                  : item is Map
                  ? Map<String, dynamic>.from(item)
                  : {},
            )
            .toList()
            .cast<Map<String, dynamic>>();
        return result;
      } catch (e) {
        return null;
      }
    }

    // If it's a String, return null (we'll handle it separately)
    if (benefits is String) {
      return null;
    }

    // For any other type, return null
    return null;
  }

  /// Safely parses benefits field as String
  static String? _parseBenefitsString(dynamic benefits) {
    if (benefits == null) {
      return null;
    }

    // If it's a String, return it
    if (benefits is String) {
      var trimmed = benefits.trim();
      var result = trimmed.isEmpty ? null : benefits;
      return result;
    }

    // For any other type, return null
    return null;
  }

  static Map<String, String> _parseTranslations(dynamic value) {
    if (value is! Map) return {};
    return {
      for (final e in value.entries)
        if (e.value is String && (e.value as String).trim().isNotEmpty)
          '${e.key}': e.value as String,
    };
  }

  /// The app's language names, by the dua field that holds that language.
  static const Map<String, String> _fieldOfLanguage = {
    'Arabic': 'arabic',
    'Bengali': 'bengali',
    'English': 'english',
    'French': 'french',
    'German': 'german',
    'Gujarati': 'gujrati',
    'Hindi': 'hindi',
    'Indonesian': 'indonesian',
    'Japanese': 'japanese',
    'Malay': 'malay',
    'Mandarin': 'mandrain',
    'Marathi': 'marathi',
    'Portuguese': 'portugese',
    'Punjabi': 'punjabi',
    'Russian': 'russian',
    'Sindhi': 'sindhi',
    'Spanish': 'spanish',
    'Tamil': 'tamil',
    'Telugu': 'telgu',
    'Turkish': 'turkish',
    'Urdu': 'urdu',
  };

  /// The text-format benefits in [languageCode] (an app language name such
  /// as 'Urdu'), falling back to English.
  String? benefitsStringFor(String languageCode) {
    final translated = benefitsTranslations[_fieldOfLanguage[languageCode]];
    if (translated != null && translated.trim().isNotEmpty) return translated;
    return benefitsString;
  }

  factory DuaModel.fromMap(Map<String, dynamic> map) {
    return DuaModel(
      id: map["id"] ?? '',
      createdAt:
          map["createdAt"] != null ? map["createdAt"].toDate() : DateTime.now(),
      arabic: map["arabic"] ?? '',
      modernArabic: map["modernArabic"] ?? '',
      transliteration: map["transliteration"] ?? '',
      bengali: map["bengali"] ?? '',
      english: map["english"] ?? '',
      french: map["french"] ?? '',
      german: map["german"] ?? '',
      gujrati: map["gujrati"] ?? map["gujarati"] ?? '',
      hindi: map["hindi"] ?? '',
      indonesian: map["indonesian"] ?? '',
      isEnabled: map["isEnabled"] ?? true,
      japanese: map["japanese"] ?? '',
      subCategoryIds: List<String>.from(map["subCategoryIds"] ?? []),
      malay: map["malay"] ?? '',
      mandrain: map["mandrain"] ?? map["mandarin"] ?? '',
      marathi: map["marathi"] ?? '',
      portugese: map["portugese"] ?? map["portuguese"] ?? '',
      punjabi: map["punjabi"] ?? '',
      russian: map["russian"] ?? '',
      sindhi: map["sindhi"] ?? '',
      spanish: map["spanish"] ?? '',
      tamil: map["tamil"] ?? '',
      telgu: map["telgu"] ?? map["telugu"] ?? '',
      turkish: map["turkish"] ?? '',
      updatedAt:
          map["updatedAt"] != null ? map["updatedAt"].toDate() : DateTime.now(),
      urdu: map["urdu"] ?? '',
      order: map["order"] ?? 0,
      littleKids: map["littleKids"] ?? true,
      olderKids: map["olderKids"] ?? true,
      grownUps: map["grownUps"] ?? true,
      littleKidsAudio: map["littleKidsAudio"] ?? '',
      olderKidsAudio: map["olderKidsAudio"] ?? '',
      grownUpsAudio: map["grownUpsAudio"] ?? '',
      englishTranslation: map["englishTranslation"] ?? '',
      urduTranslation: map["urduTranslation"] ?? '',
      benefits: _parseBenefitsList(map["benefits"]),
      benefitsString: _parseBenefitsString(map["benefits"]),
      benefitsTranslations: _parseTranslations(map["benefitsTranslations"]),
    );
  }

  /// The name in [languageCode], falling back to English and then to any
  /// non-empty field, so an untranslated document never renders blank.
  String getName(String languageCode) {
    final exact = _nameFor(languageCode);
    if (exact.isNotEmpty) return exact;
    if (english.isNotEmpty) return english;
    return _allNames.firstWhere((n) => n.isNotEmpty, orElse: () => '');
  }

  List<String> get _allNames => [
    english, urdu, modernArabic, hindi, bengali, french, german, gujrati,
    indonesian, japanese, malay, mandrain, marathi, portugese, punjabi,
    russian, sindhi, spanish, tamil, telgu, turkish,
  ];

  String _nameFor(String languageCode) {
    switch (languageCode) {
      case 'Arabic':
        // The translation, not the original text, which is already shown.
        return modernArabic;
      case 'Bengali':
        return bengali;
      case 'English':
        return english;
      case 'French':
        return french;
      case 'German':
        return german;
      case 'Gujarati':
        return gujrati;
      case 'Hindi':
        return hindi;
      case 'Indonesian':
        return indonesian;
      case 'Japanese':
        return japanese;
      case 'Malay':
        return malay;
      case 'Mandarin':
        return mandrain;
      case 'Marathi':
        return marathi;
      case 'Portuguese':
        return portugese;
      case 'Punjabi':
        return punjabi;
      case 'Russian':
        return russian;
      case 'Sindhi':
        return sindhi;
      case 'Spanish':
        return spanish;
      case 'Tamil':
        return tamil;
      case 'Telugu':
        return telgu;
      case 'Turkish':
        return turkish;
      case 'Urdu':
        return urdu;
      default:
        return english; // fallback
    }
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "createdAt": createdAt,
      "arabic": arabic,
      "modernArabic": modernArabic,
      "bengali": bengali,
      "transliteration": transliteration,
      "english": english,
      "french": french,
      "german": german,
      "gujrati": gujrati,
      "hindi": hindi,
      "indonesian": indonesian,
      "isEnabled": isEnabled,
      "japanese": japanese,
      "subCategoryIds": subCategoryIds,
      "malay": malay,
      "mandrain": mandrain,
      "marathi": marathi,
      "portugese": portugese,
      "punjabi": punjabi,
      "russian": russian,
      "sindhi": sindhi,
      "spanish": spanish,
      "tamil": tamil,
      "telgu": telgu,
      "turkish": turkish,
      "updatedAt": updatedAt,
      "urdu": urdu,
      "order": order,
      "grownUps": grownUps,
      "olderKids": olderKids,
      "littleKids": littleKids,
      "grownUpsAudio": grownUpsAudio,
      "littleKidsAudio": littleKidsAudio,
      "olderKidsAudio": olderKidsAudio,
      "englishTranslation": englishTranslation,
      "urduTranslation": urduTranslation,
      "benefits": benefits ?? benefitsString,
      "benefitsTranslations": benefitsTranslations,
    };
  }

  // Get benefit text based on language
  // For List format: returns specific language from the map at index
  // For String format: returns the string directly (ignoring index and language)
  String? getBenefitText(int index, String languageCode) {
    // If benefits is a String, return it directly
    if (benefitsString != null && benefitsString!.isNotEmpty) {
      return benefitsStringFor(languageCode);
    }

    // Otherwise, handle List format
    if (benefits == null || index >= benefits!.length) return null;

    final benefit = benefits![index];
    switch (languageCode) {
      case 'English':
        return benefit['english'] as String?;
      case 'Urdu':
        return benefit['urdu'] as String?;
      case 'Arabic':
        return benefit['arabicText'] as String?;
      case 'Punjabi':
        return benefit['punjabi'] as String?;
      case 'Bengali':
        return benefit['bengali'] as String?;
      case 'Gujarati':
        return benefit['gujarati'] as String?;
      case 'Telugu':
        return benefit['telugu'] as String?;
      case 'Russian':
        return benefit['russian'] as String?;
      case 'Mandarin':
        return benefit['mandarin'] as String?;
      default:
        return benefit['english'] as String?;
    }
  }

  // Check if benefits exist (either as String or List)
  bool hasBenefits() {
    bool hasString = benefitsString != null && benefitsString!.isNotEmpty;
    bool hasList = benefits != null && benefits!.isNotEmpty;
    return hasString || hasList;
  }

  // Get benefits count (1 for string, length for list)
  int getBenefitsCount() {
    if (benefitsString != null && benefitsString!.isNotEmpty) {
      return 1;
    }
    if (benefits != null && benefits!.isNotEmpty) {
      return benefits!.length;
    }
    return 0;
  }
}
