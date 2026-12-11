/// When Tahajjud can best be prayed, for the prayer times screen.
///
/// Kept free of Flutter and plugin imports so it can be unit tested.
library;

/// Tahajjud has no fixed time: it is prayed in the night, best in its last
/// third, and the night's length changes every day. The night is taken from
/// [maghrib] to the next [fajr], so the window opens two thirds of the way
/// through it and closes at Fajr.
///
/// Null when the times are missing or out of order (e.g. at high latitudes
/// where Fajr cannot be calculated).
({DateTime start, DateTime end})? tahajjudWindow({
  required DateTime? maghrib,
  required DateTime? fajr,
}) {
  if (maghrib == null || fajr == null || !fajr.isAfter(maghrib)) return null;
  final night = fajr.difference(maghrib);
  return (start: fajr.subtract(night ~/ 3), end: fajr);
}
