import 'package:hijri/hijri_calendar.dart';

/// A Hijri calendar day computed from the Umm al-Qura table shipped in the
/// `hijri` package (registry id `hijri-package`). It is a CALCULATED calendar:
/// local moon sighting can differ by a day, so the UI must label it so.
class HijriDay {
  const HijriDay(this.year, this.month, this.day);
  final int year, month, day;

  @override
  String toString() => '$day/$month/$year';
}

/// Null outside the range of the bundled table or on any conversion error.
HijriDay? hijriFor(DateTime gregorian) {
  try {
    final h = HijriCalendar.fromDate(
      DateTime(gregorian.year, gregorian.month, gregorian.day),
    );
    if (h.hYear < 1300 || h.hMonth < 1 || h.hMonth > 12 || h.hDay < 1)
      return null;
    return HijriDay(h.hYear, h.hMonth, h.hDay);
  } catch (_) {
    return null;
  }
}

const hijriMonthsEn = [
  'Muharram',
  'Safar',
  "Rabi' al-awwal",
  "Rabi' al-thani",
  'Jumada al-ula',
  'Jumada al-akhira',
  'Rajab',
  "Sha'ban",
  'Ramadan',
  'Shawwal',
  "Dhu al-Qi'dah",
  'Dhu al-Hijjah',
];

const hijriMonthsAr = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

String hijriLabel(HijriDay d, String languageCode) {
  final names = languageCode == 'ar' ? hijriMonthsAr : hijriMonthsEn;
  return '${d.day} ${names[d.month - 1]} ${d.year}';
}

/// Ramadan is read from the calculated Hijri calendar (Umm al-Qura): the 9th
/// month. It only changes the Isha rule of methods that have one (Umm al-Qura),
/// so a one-day difference from local moon sighting has a small effect.
bool isRamadanOn(DateTime localDate) => hijriFor(localDate)?.month == 9;
