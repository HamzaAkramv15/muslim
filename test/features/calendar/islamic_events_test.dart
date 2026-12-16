import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/features/calendar/hijri_date.dart';
import 'package:muslim/features/calendar/islamic_events.dart';

void main() {
  final events = parseIslamicEvents(
    File('assets/data/islamic_events.json').readAsStringSync(),
    expectedSha256: File('assets/data/islamic_events.sha256')
        .readAsStringSync(),
  );
  IslamicEvent byId(String id) => events.firstWhere((e) => e.id == id);

  test(
    'an event backed by a hadith carries at least one; unsourced ones none',
    () {
      for (final e in events) {
        if (e.status == EventStatus.none) {
          expect(e.hadith, isEmpty, reason: e.id);
        } else {
          expect(e.hadith, isNotEmpty, reason: e.id);
          for (final h in e.hadith) {
            expect(h.number, greaterThan(0));
            expect(h.english, isNotEmpty);
          }
        }
      }
    },
  );

  test('the events the owner asked for are present with honest status', () {
    expect(byId('eid_fitr').month, 10);
    expect(byId('eid_fitr').days, [1]);
    expect(byId('eid_adha').days, [10]);
    expect(byId('arafah').days, [9]);
    expect(byId('tarwiyah').days, [8]);
    expect(byId('tashriq').days, [11, 12, 13]);
    expect(byId('ashura').days, [10]);
    expect(byId('laylat_qadr').days, [21, 23, 25, 27, 29]);
    expect(byId('white_days').monthly, isTrue);
    // No hadith opened for these: they are shown, but as unsourced.
    expect(byId('mawlid').status, EventStatus.none);
    expect(byId('nisf_shaban').status, EventStatus.none);
    expect(byId('new_year').status, EventStatus.none);
    expect(byId('isra_miraj').status, EventStatus.hadithEvent);
    expect(byId('eid_fitr').status, EventStatus.hadithEvent);
  });

  test('a Hijri day finds its events; month banners are separate', () {
    final arafah = eventsOnDay(events, const HijriDay(1448, 12, 9));
    expect(arafah.map((e) => e.id), contains('arafah'));
    expect(arafah.map((e) => e.id), contains('first_ten'));
    expect(eventsOnDay(events, const HijriDay(1448, 3, 14)).map((e) => e.id), [
      'white_days',
    ]);
    expect(eventsOfMonth(events, 7).map((e) => e.id), ['rajab']);
  });

  test(
    'upcoming lists each event once, in date order, with no monthly repeats',
    () {
      final up = upcomingEvents(events, DateTime(2027, 5, 10), count: 6);
      expect(up.first.$2.id, anyOf('first_ten', 'tarwiyah'));
      final ids = up.map((e) => e.$2.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids, isNot(contains('white_days')));
      for (var i = 1; i < up.length; i++) {
        expect(up[i].$1.isBefore(up[i - 1].$1), isFalse);
      }
    },
  );

  test('a changed file fails its integrity check', () {
    expect(
      () => parseIslamicEvents(
        '${File('assets/data/islamic_events.json').readAsStringSync()} ',
        expectedSha256: File('assets/data/islamic_events.sha256')
            .readAsStringSync(),
      ),
      throwsA(anything),
    );
  });
}
