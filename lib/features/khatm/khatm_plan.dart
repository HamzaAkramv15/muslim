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
class KhatmPlan {
  KhatmPlan({required this.start, required this.days, Set<int>? done})
    : done = done ?? <int>{};

  /// yyyy-mm-dd of day 1.
  final String start;
  final int days;
  final Set<int> done;

  static const _key = 'khatm.plan.v1';

  /// Range for zero-based day [d]. [ayatPerSurah] has 114 entries.
  static AyahRange rangeFor(int d, int days, List<int> ayatPerSurah) {
    final total = ayatPerSurah.fold<int>(0, (a, b) => a + b);
    final first = (d * total) ~/ days;
    final last = ((d + 1) * total) ~/ days - 1;
    (int, int) at(int index) {
      var i = index;
      for (var s = 0; s < ayatPerSurah.length; s++) {
        if (i < ayatPerSurah[s]) return (s + 1, i + 1);
        i -= ayatPerSurah[s];
      }
      return (ayatPerSurah.length, ayatPerSurah.last);
    }

    final (fs, fa) = at(first);
    final (ts, ta) = at(last < first ? first : last);
    return AyahRange(fs, fa, ts, ta);
  }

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
  };

  static KhatmPlan? fromJson(Map<String, dynamic> j) {
    final start = j['start'], days = j['days'];
    if (start is! String || days is! int || days < 1 || days > 365) return null;
    try {
      DateTime.parse(start);
    } catch (_) {
      return null;
    }
    return KhatmPlan(
      start: start,
      days: days,
      done: {
        for (final d in (j['done'] as List? ?? const []))
          if (d is int && d >= 0 && d < days) d,
      },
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
