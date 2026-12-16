import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import '../hadith/hadith_data.dart';
import '../prayer/prayer_guide.dart';
import 'hijri_date.dart';

/// How well an event is backed (shown next to it):
/// [hadith] a hadith names it and gives its date; [hadithEvent] a hadith names
/// it but the Hijri date follows the calendar or custom; [none] observed by
/// many Muslims, no source was opened, scholars differ.
enum EventStatus { hadith, hadithEvent, none }

enum EventKind { day, month, hajj }

class IslamicEvent {
  const IslamicEvent({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.month,
    required this.days,
    required this.status,
    required this.noteEn,
    required this.noteAr,
    required this.kind,
    required this.hadith,
  });
  final String id, titleEn, titleAr, noteEn, noteAr;

  /// 1..12, or 0 for every month.
  final int month;

  /// Days of the month; empty means the whole month.
  final List<int> days;
  final EventStatus status;
  final EventKind kind;
  final List<GuideHadith> hadith;

  bool onMonth(int m) => month == 0 || month == m;
  bool on(HijriDay d) => onMonth(d.month) && days.contains(d.day);
  bool get wholeMonth => days.isEmpty;
  bool get monthly => month == 0;
}

List<IslamicEvent> parseIslamicEvents(
  String raw, {
  required String expectedSha256,
}) {
  if (sha256Hex(utf8.encode(raw)) != expectedSha256.trim()) {
    throw HadithDataError('Calendar events failed their integrity check.');
  }
  final list = (jsonDecode(raw) as Map<String, dynamic>)['events'] as List;
  return [
    for (final e in list.cast<Map<String, dynamic>>())
      IslamicEvent(
        id: e['id'] as String,
        titleEn: e['titleEn'] as String,
        titleAr: e['titleAr'] as String,
        month: e['month'] as int,
        days: (e['days'] as List).cast<int>(),
        status: switch (e['status'] as String) {
          'hadith' => EventStatus.hadith,
          'hadith_event' => EventStatus.hadithEvent,
          _ => EventStatus.none,
        },
        noteEn: e['noteEn'] as String,
        noteAr: e['noteAr'] as String,
        kind: EventKind.values.byName(e['kind'] as String),
        hadith: [
          for (final h in (e['hadith'] as List).cast<Map<String, dynamic>>())
            GuideHadith.fromJson(h),
        ],
      ),
  ];
}

Future<List<IslamicEvent>> loadIslamicEvents(AssetBundle bundle) async =>
    parseIslamicEvents(
      await bundle.loadString('assets/data/islamic_events.json'),
      expectedSha256: await bundle.loadString(
        'assets/data/islamic_events.sha256',
      ),
    );

/// Events marked on one Hijri day (month banners are not included).
List<IslamicEvent> eventsOnDay(List<IslamicEvent> all, HijriDay d) => [
  for (final e in all)
    if (!e.wholeMonth && e.on(d)) e,
];

/// Month-wide events (sacred months, Shawwal's six days).
List<IslamicEvent> eventsOfMonth(List<IslamicEvent> all, int month) => [
  for (final e in all)
    if (e.wholeMonth && e.onMonth(month)) e,
];

/// The next [count] dated events from [from] (date part only), one entry per
/// event, in date order. Monthly repeats (white days) are left out.
List<(DateTime, IslamicEvent)> upcomingEvents(
  List<IslamicEvent> all,
  DateTime from, {
  int count = 8,
  int horizonDays = 400,
}) {
  final start = DateTime(from.year, from.month, from.day);
  final seen = <String>{};
  final out = <(DateTime, IslamicEvent)>[];
  for (var i = 0; i < horizonDays && out.length < count; i++) {
    final date = DateTime(start.year, start.month, start.day + i);
    final h = hijriFor(date);
    if (h == null) break;
    for (final e in eventsOnDay(all, h)) {
      if (e.monthly || seen.contains(e.id)) continue;
      // A range or an odd-night list is listed once, on its first day.
      seen.add(e.id);
      out.add((date, e));
    }
  }
  return out;
}
