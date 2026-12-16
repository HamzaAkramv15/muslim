import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/data/app_database.dart';
import 'package:muslim/features/prayer/fast_tracker.dart';

void main() {
  late AppDatabase db;
  late FastTracker tracker;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    tracker = FastTracker(db);
  });
  tearDown(() => db.close());

  test('toggle marks and unmarks a day', () async {
    expect(await tracker.watchDay('2027-02-14').first, isFalse);
    await tracker.toggle('2027-02-14');
    expect(await tracker.watchDay('2027-02-14').first, isTrue);
    await tracker.toggle('2027-02-14');
    expect(await tracker.watchDay('2027-02-14').first, isFalse);
  });

  test('count covers only the given range, both ends included', () async {
    for (final d in ['2027-02-07', '2027-02-08', '2027-03-09', '2027-03-10']) {
      await tracker.toggle(d);
    }
    expect(await tracker.watchCount('2027-02-08', '2027-03-09').first, 2);
  });
}
