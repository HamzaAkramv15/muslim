/// A short list of well-known verse references, shown one per day. Only the
/// references are chosen here; the text and translation always come from the
/// bundled, attributed data. The selection has NOT been reviewed yet.
const bool dailyVerseSelectionReviewed = false;

class VerseRef {
  const VerseRef(this.surah, this.ayah);
  final int surah, ayah;
  @override
  bool operator ==(Object other) =>
      other is VerseRef && other.surah == surah && other.ayah == ayah;
  @override
  int get hashCode => Object.hash(surah, ayah);
}

const dailyVerseRefs = <VerseRef>[
  VerseRef(2, 255),
  VerseRef(1, 6),
  VerseRef(2, 152),
  VerseRef(3, 103),
  VerseRef(13, 28),
  VerseRef(20, 114),
  VerseRef(39, 53),
  VerseRef(49, 13),
  VerseRef(55, 13),
  VerseRef(65, 2),
  VerseRef(94, 5),
  VerseRef(94, 6),
  VerseRef(103, 3),
  VerseRef(2, 286),
  VerseRef(2, 45),
  VerseRef(2, 153),
  VerseRef(2, 156),
  VerseRef(2, 186),
  VerseRef(2, 201),
  VerseRef(3, 8),
  VerseRef(3, 31),
  VerseRef(3, 139),
  VerseRef(3, 159),
  VerseRef(3, 173),
  VerseRef(3, 185),
  VerseRef(4, 28),
  VerseRef(7, 56),
  VerseRef(8, 46),
  VerseRef(9, 51),
  VerseRef(10, 62),
  VerseRef(11, 88),
  VerseRef(12, 87),
  VerseRef(13, 11),
  VerseRef(14, 7),
  VerseRef(15, 99),
  VerseRef(16, 90),
  VerseRef(16, 97),
  VerseRef(17, 80),
  VerseRef(18, 10),
  VerseRef(18, 46),
  VerseRef(20, 25),
  VerseRef(21, 87),
  VerseRef(21, 107),
  VerseRef(22, 77),
  VerseRef(23, 118),
  VerseRef(25, 63),
  VerseRef(29, 69),
  VerseRef(33, 56),
  VerseRef(39, 10),
  VerseRef(40, 60),
  VerseRef(41, 34),
  VerseRef(42, 43),
  VerseRef(49, 10),
  VerseRef(51, 56),
  VerseRef(59, 18),
  VerseRef(64, 16),
  VerseRef(65, 3),
  VerseRef(66, 8),
  VerseRef(93, 5),
  VerseRef(112, 1),
  VerseRef(113, 1),
  VerseRef(114, 1),
];

/// Same verse all day, a different one tomorrow, cycling through the list.
VerseRef dailyVerseFor(DateTime day) {
  final n = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2000, 1, 1)).inDays;
  return dailyVerseRefs[n % dailyVerseRefs.length];
}
