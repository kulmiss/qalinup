/// A date as the server wants it: 2026-12-27 (the phone's own day).
String localDay(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Today's study numbers for the card on home (GET /home "today").
class TodayInfo {
  /// The day these numbers are about.
  final String date;

  /// Cards studied that day.
  final int done;

  /// Streak freezes left this week, and whether one was used.
  final int freezesLeft;
  final bool freezeUsed;

  const TodayInfo({
    required this.date,
    this.done = 0,
    this.freezesLeft = 0,
    this.freezeUsed = false,
  });

  /// Null when the server doesn't send it (older server) or it's broken.
  static TodayInfo? fromJson(Object? raw) {
    if (raw is! Map || raw['date'] is! String) return null;
    int number(String key) {
      final n = int.tryParse('${raw[key]}') ?? 0;
      return n < 0 ? 0 : n;
    }

    return TodayInfo(
      date: raw['date'] as String,
      done: number('done'),
      freezesLeft: number('freezes_left'),
      freezeUsed: raw['freeze_used_this_week'] == true,
    );
  }

  /// These numbers on [day]: a saved answer from yesterday says nothing
  /// about today's cards.
  TodayInfo on(String day) => day == date
      ? this
      : TodayInfo(date: day, freezesLeft: freezesLeft, freezeUsed: freezeUsed);
}
