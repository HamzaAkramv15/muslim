import 'hijri_date.dart';

/// Special periods that get their own look and greeting. They are read from
/// the calculated Hijri calendar and are used ONLY on their own days: on every
/// other day the app uses its normal design.
enum Season { none, ramadan, eidFitr, hajj, eidAdha }

/// Ramadan: the whole 9th month. Eid al-Fitr: 1 to 3 Shawwal. Pilgrims
/// (Hajj days): 1 to 9 Dhu al-Hijjah. Eid al-Adha: 10 to 13 Dhu al-Hijjah.
/// Calculated dates can differ by a day from local moon sighting.
Season seasonFor(DateTime localDate) {
  final h = hijriFor(localDate);
  if (h == null) return Season.none;
  switch (h.month) {
    case 9:
      return Season.ramadan;
    case 10:
      return h.day <= 3 ? Season.eidFitr : Season.none;
    case 12:
      if (h.day <= 9) return Season.hajj;
      if (h.day <= 13) return Season.eidAdha;
      return Season.none;
    default:
      return Season.none;
  }
}

extension SeasonLooks on Season {
  bool get isEid => this == Season.eidFitr || this == Season.eidAdha;

  /// Header picture for Home.
  String? get scene => switch (this) {
        Season.ramadan => 'assets/images/scenes/season_ramadan_dusk.webp',
        Season.eidFitr => 'assets/images/scenes/season_eid_festival.webp',
        Season.eidAdha => 'assets/images/scenes/season_eid_bunting.webp',
        Season.hajj => 'assets/images/scenes/season_hajj_kaaba.webp',
        Season.none => null,
      };

  /// Page background; light variants exist only for the pilgrims' days.
  String? background({required bool dark}) => switch (this) {
        Season.ramadan => dark ? 'assets/images/frames/bg_ramadan_dark.webp' : null,
        Season.eidFitr || Season.eidAdha => dark ? 'assets/images/frames/bg_eid_dark.webp' : null,
        Season.hajj => dark
            ? 'assets/images/frames/bg_hajj_dark.webp'
            : 'assets/images/frames/bg_hajj_light.webp',
        Season.none => null,
      };
}
