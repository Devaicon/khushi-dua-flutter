import '../constants/prayerNames.dart';

class NamazModel {
  String time = '';
  String name = '';
  String speakerEnabled = 'true';

  /// A short line under the name, for a row whose time needs explaining
  /// (Tahajjud's is a window, not a fixed moment).
  String? note;

  NamazModel({
    required this.time,
    required this.name,
    required this.speakerEnabled,
    this.note,
  });

  /// The Arabic name shown beside the English one, or an empty string when
  /// there is no Arabic name for this row.
  String get arabicName => arabicPrayerName(name);
}
