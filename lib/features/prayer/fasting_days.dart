import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../calendar/hijri_date.dart';
import '../hadith/hadith_data.dart';
import 'prayer_guide.dart';

enum FastingKind { weekday, hijri, monthly, pattern, eid }

/// A voluntary fasting day that a hadith names. Built by
/// tool/make_fasting_days.py from the pinned hadith dataset; the title is the
/// builder's (unreviewed), the hadith is the confirmation.
class FastingDay {
  const FastingDay({
    required this.id,
    required this.kind,
    required this.titleEn,
    required this.titleAr,
    required this.hadith,
    required this.dateSource,
    this.weekday,
    this.hijriMonth,
    this.hijriDay,
  });
  final String id, titleEn, titleAr;
  final FastingKind kind;
  final int? weekday, hijriMonth, hijriDay;
  final List<GuideHadith> hadith, dateSource;
}

List<FastingDay> parseFastingDays(
  String raw, {
  required String expectedSha256,
}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Fasting day data failed its integrity check.');
  }
  final days = (jsonDecode(raw) as Map<String, dynamic>)['days'] as List;
  return [
    for (final d in days.cast<Map<String, dynamic>>())
      FastingDay(
        id: d['id'] as String,
        kind: FastingKind.values.byName(d['kind'] as String),
        titleEn: d['titleEn'] as String,
        titleAr: d['titleAr'] as String,
        weekday: (d['when'] as Map)['weekday'] as int?,
        hijriMonth: (d['when'] as Map)['month'] as int?,
        hijriDay: (d['when'] as Map)['day'] as int?,
        hadith: [
          for (final h in (d['hadith'] as List).cast<Map<String, dynamic>>())
            GuideHadith.fromJson(h),
        ],
        dateSource: [
          for (final h
              in (d['dateSource'] as List).cast<Map<String, dynamic>>())
            GuideHadith.fromJson(h),
        ],
      ),
  ];
}

Future<List<FastingDay>> loadFastingDays(AssetBundle bundle) async =>
    parseFastingDays(
      await bundle.loadString('assets/data/fasting_days.json'),
      expectedSha256: await bundle.loadString(
        'assets/data/fasting_days.sha256',
      ),
    );

/// First date on or after [from] (date part only) for a day of [d], from the
/// calculated Hijri calendar. For a whole month (no day) this is the first day
/// of that month, or [from] itself while inside it. Null when it has no date
/// (monthly, Eid) or the calendar table does not reach it.
DateTime? nextOccurrence(FastingDay d, DateTime from) {
  final start = DateTime(from.year, from.month, from.day);
  switch (d.kind) {
    case FastingKind.weekday:
      final delta = (d.weekday! - start.weekday + 7) % 7;
      return DateTime(start.year, start.month, start.day + delta);
    case FastingKind.hijri:
      for (var i = 0; i < 400; i++) {
        final day = DateTime(start.year, start.month, start.day + i);
        final h = hijriFor(day);
        if (h == null) return null;
        if (h.month == d.hijriMonth &&
            (d.hijriDay == null || h.day == d.hijriDay)) {
          return day;
        }
      }
      return null;
    case FastingKind.monthly:
    case FastingKind.pattern:
    case FastingKind.eid:
      return null;
  }
}
