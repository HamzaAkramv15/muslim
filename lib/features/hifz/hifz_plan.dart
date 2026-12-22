import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A memorisation (hifz) plan inside one surah: the range is cut into daily
/// portions of [ayatPerDay] ayat, and each portion the user marks as learned
/// comes back for revision after fixed numbers of days.
///
/// This is arithmetic and a calendar only. It states no reward, no rule and no
/// recommended pace. The revision gaps ([revisionGaps]) are the builder's own
/// planning choice (a common spaced-repetition shape), not a religious source;
/// the screen says so and the owner's reviewers can change them.
class HifzPlan {
  HifzPlan({
    required this.surah,
    required this.fromAyah,
    required this.toAyah,
    required this.ayatPerDay,
    required this.start,
    Map<int, String>? learned,
    Set<String>? reviewed,
  }) : assert(fromAyah <= toAyah && ayatPerDay > 0),
       learned = learned ?? <int, String>{},
       reviewed = reviewed ?? <String>{};

  final int surah, fromAyah, toAyah, ayatPerDay;

  /// yyyy-mm-dd of the first portion's suggested day.
  final String start;

  /// Portion index -> yyyy-mm-dd on which the user marked it learned.
  final Map<int, String> learned;

  /// "portion:gap" for every revision the user has done.
  final Set<String> reviewed;

  /// Days after learning on which a portion is shown for revision.
  static const revisionGaps = [1, 3, 7, 14, 30];

  int get totalAyat => toAyah - fromAyah + 1;
  int get portions => (totalAyat + ayatPerDay - 1) ~/ ayatPerDay;

  /// Ayat of portion [i] as (first, last), both inclusive.
  (int, int) portion(int i) {
    final first = fromAyah + i * ayatPerDay;
    final last = first + ayatPerDay - 1;
    return (first, last > toAyah ? toAyah : last);
  }

  static DateTime parseDay(String s) {
    final p = s.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime addDays(DateTime d, int n) =>
      DateTime(d.year, d.month, d.day + n);

  /// The next portion not yet learned, or null when all are.
  int? get nextPortion {
    for (var i = 0; i < portions; i++) {
      if (!learned.containsKey(i)) return i;
    }
    return null;
  }

  bool get complete => nextPortion == null;

  /// Revisions due on [today]: portions learned at least a gap ago whose
  /// revision for that gap is not done yet. A missed revision stays listed
  /// (no penalty, no streak) until it is done.
  List<({int portion, int gap})> due(DateTime today) {
    final t = DateTime(today.year, today.month, today.day);
    final out = <({int portion, int gap})>[];
    for (final e in learned.entries) {
      final on = parseDay(e.value);
      for (final g in revisionGaps) {
        if (!addDays(on, g).isAfter(t) && !reviewed.contains('${e.key}:$g')) {
          out.add((portion: e.key, gap: g));
        }
      }
    }
    out.sort((a, b) {
      final c = a.portion.compareTo(b.portion);
      return c != 0 ? c : a.gap.compareTo(b.gap);
    });
    return out;
  }

  void markLearned(int portion, DateTime today) =>
      learned[portion] = dayKey(today);

  void markReviewed(int portion, int gap) => reviewed.add('$portion:$gap');

  static const _key = 'hifz.plan.v1';

  Map<String, dynamic> toJson() => {
    'surah': surah,
    'from': fromAyah,
    'to': toAyah,
    'perDay': ayatPerDay,
    'start': start,
    'learned': {for (final e in learned.entries) '${e.key}': e.value},
    'reviewed': reviewed.toList(),
  };

  static HifzPlan? fromJson(Map<String, dynamic> j) {
    try {
      final from = j['from'] as int, to = j['to'] as int;
      final per = j['perDay'] as int;
      if (from > to || per < 1) return null;
      return HifzPlan(
        surah: j['surah'] as int,
        fromAyah: from,
        toAyah: to,
        ayatPerDay: per,
        start: j['start'] as String,
        learned: {
          for (final e in (j['learned'] as Map).entries)
            int.parse(e.key as String): e.value as String,
        },
        reviewed: {for (final r in (j['reviewed'] as List)) r as String},
      );
    } catch (_) {
      return null;
    }
  }

  static Future<HifzPlan?> load([SharedPreferences? prefs]) async {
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
