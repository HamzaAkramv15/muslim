import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A reading range: from surah:ayah to surah:ayah, inclusive.
class AyahRange {
  const AyahRange(this.fromSurah, this.fromAyah, this.toSurah, this.toAyah);
  final int fromSurah, fromAyah, toSurah, toAyah;

  @override
  bool operator ==(Object other) =>
      other is AyahRange &&
      other.fromSurah == fromSurah &&
      other.fromAyah == fromAyah &&
      other.toSurah == toSurah &&
      other.toAyah == toAyah;

  @override
  int get hashCode => Object.hash(fromSurah, fromAyah, toSurah, toAyah);

  @override
  String toString() => '$fromSurah:$fromAyah-$toSurah:$toAyah';
}

/// Splits the whole Quran into [days] consecutive readings of (almost) equal
/// length in ayat, using the real per-surah ayah counts. This is arithmetic
/// only: it states no reward, no rule and no recommended pace.
enum SplitMode { single, prayers, custom }

class KhatmPlan {
  KhatmPlan({
    required this.start,
    required this.days,
    Set<int>? done,
    this.minutesPerDay,
    this.ayatPerMinute,
    this.split = SplitMode.single,
    List<int>? customTimes,
    this.byLength = false,
  }) : done = done ?? <int>{},
       customTimes = customTimes ?? const [];

  /// yyyy-mm-dd of day 1.
  final String start;
  final int days;
  final Set<int> done;

  /// Set when the plan was calculated from a daily time and a reading pace
  /// (kept to show how the length was worked out). Null for a plan by days.
  final int? minutesPerDay;
  final double? ayatPerMinute;

  /// How a day's reading is spread: one sitting, after each of the five
  /// prayers (the app's calculated times), or at times the user chose
  /// ([customTimes], minutes after midnight).
  final SplitMode split;
  final List<int> customTimes;

  /// Divide by length of text (letters) instead of by number of ayat, so a day
  /// with long verses is not far heavier than a day with short ones.
  final bool byLength;

  static const _key = 'khatm.plan.v1';

  /// surah and ayah of the zero-based position [index] in the whole Quran.
  static (int, int) _at(int index, List<int> ayatPerSurah) {
    var i = index;
    for (var s = 0; s < ayatPerSurah.length; s++) {
      if (i < ayatPerSurah[s]) return (s + 1, i + 1);
      i -= ayatPerSurah[s];
    }
    return (ayatPerSurah.length, ayatPerSurah.last);
  }

  static int _indexOf(int surah, int ayah, List<int> ayatPerSurah) {
    var n = 0;
    for (var s = 0; s < surah - 1; s++) {
      n += ayatPerSurah[s];
    }
    return n + ayah - 1;
  }

  static AyahRange _range(int first, int last, List<int> ayatPerSurah) {
    final (fs, fa) = _at(first, ayatPerSurah);
    final (ts, ta) = _at(last < first ? first : last, ayatPerSurah);
    return AyahRange(fs, fa, ts, ta);
  }

  /// Range for zero-based day [d]. [ayatPerSurah] has 114 entries.
  static AyahRange rangeFor(int d, int days, List<int> ayatPerSurah) {
    final total = ayatPerSurah.fold<int>(0, (a, b) => a + b);
    final first = (d * total) ~/ days;
    final last = ((d + 1) * total) ~/ days - 1;
    return _range(first, last, ayatPerSurah);
  }

  /// Like [rangeFor] but each day holds about the same amount of text:
  /// [weights] is one number per ayah in reading order (for example its
  /// letter count). Days never overlap, never skip an ayah and are never empty.
  static AyahRange rangeForWeighted(
    int d,
    int days,
    List<int> ayatPerSurah,
    List<int> weights,
  ) {
    final n = weights.length;
    var total = 0;
    for (final w in weights) {
      total += w;
    }
    // First ayah index whose cumulative weight reaches the day's boundary.
    int boundary(int k) {
      if (k <= 0) return 0;
      if (k >= days) return n;
      final target = total * k / days;
      var acc = 0;
      for (var i = 0; i < n; i++) {
        acc += weights[i];
        if (acc >= target) return i + 1;
      }
      return n;
    }

    var first = boundary(d);
    var end = boundary(d + 1); // exclusive
    // Keep every day non-empty and in order even when days are many.
    if (end <= first) end = first + 1;
    if (first > n - 1) first = n - 1;
    if (end > n) end = n;
    return _range(first, end - 1, ayatPerSurah);
  }

  /// The days a plan needs for [minutesPerDay] of reading at [ayatPerMinute].
  /// Pure arithmetic from the user's own pace; 1 to 365.
  static int daysForMinutes({
    required int totalAyat,
    required int minutesPerDay,
    required double ayatPerMinute,
  }) {
    if (minutesPerDay < 1 || ayatPerMinute <= 0) return 1;
    final perDay = minutesPerDay * ayatPerMinute;
    return (totalAyat / perDay).ceil().clamp(1, 365);
  }

  /// Splits one day's [range] into [parts] consecutive sittings of (almost)
  /// equal ayat. A day with fewer ayat than [parts] gives fewer sittings.
  static List<AyahRange> splitDay(
    AyahRange range,
    int parts,
    List<int> ayatPerSurah,
  ) {
    final first = _indexOf(range.fromSurah, range.fromAyah, ayatPerSurah);
    final last = _indexOf(range.toSurah, range.toAyah, ayatPerSurah);
    final count = last - first + 1;
    final n = parts.clamp(1, count < 1 ? 1 : count);
    return [
      for (var i = 0; i < n; i++)
        _range(
          first + (i * count) ~/ n,
          first + ((i + 1) * count) ~/ n - 1,
          ayatPerSurah,
        ),
    ];
  }

  /// Which day to show: the first day not yet marked read, up to today, so
  /// falling behind never skips text. When everything up to today is read it
  /// is today itself. Nothing is flagged as missed.
  int focusDay(String today) {
    final t = dayIndex(today);
    for (var d = 0; d <= t; d++) {
      if (!done.contains(d)) return d;
    }
    return t;
  }

  /// Range for day [d] using this plan's way of dividing.
  AyahRange rangeOf(int d, List<int> ayatPerSurah, List<int> weights) =>
      byLength && weights.isNotEmpty
      ? rangeForWeighted(d, days, ayatPerSurah, weights)
      : rangeFor(d, days, ayatPerSurah);

  /// Zero-based day index for [today] (yyyy-mm-dd), clamped to the plan.
  int dayIndex(String today) {
    final a = DateTime.parse(start), b = DateTime.parse(today);
    final d = DateTime.utc(
      b.year,
      b.month,
      b.day,
    ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
    return d.clamp(0, days - 1);
  }

  bool get finished => done.length >= days;

  Map<String, dynamic> toJson() => {
    'start': start,
    'days': days,
    'done': done.toList()..sort(),
    if (minutesPerDay != null) 'minutesPerDay': minutesPerDay,
    if (ayatPerMinute != null) 'ayatPerMinute': ayatPerMinute,
    'split': split.name,
    if (customTimes.isNotEmpty) 'customTimes': customTimes,
    'byLength': byLength,
  };

  static KhatmPlan? fromJson(Map<String, dynamic> j) {
    final start = j['start'], days = j['days'];
    if (start is! String || days is! int || days < 1 || days > 365) return null;
    try {
      DateTime.parse(start);
    } catch (_) {
      return null;
    }
    final mins = j['minutesPerDay'], pace = j['ayatPerMinute'];
    return KhatmPlan(
      start: start,
      days: days,
      done: {
        for (final d in (j['done'] as List? ?? const []))
          if (d is int && d >= 0 && d < days) d,
      },
      minutesPerDay: mins is int && mins > 0 ? mins : null,
      ayatPerMinute: pace is num && pace > 0 ? pace.toDouble() : null,
      split: SplitMode.values.asNameMap()[j['split']] ?? SplitMode.single,
      customTimes: [
        for (final t in (j['customTimes'] as List? ?? const []))
          if (t is int && t >= 0 && t < 1440) t,
      ],
      byLength: j['byLength'] == true,
    );
  }

  static Future<KhatmPlan?> load([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) return null;
    try {
      return fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(toJson()));
  }

  static Future<void> clear([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.remove(_key);
  }
}
