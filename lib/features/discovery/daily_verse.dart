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
];

/// Same verse all day, a different one tomorrow, cycling through the list.
VerseRef dailyVerseFor(DateTime day) {
  final n = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(2000, 1, 1))
      .inDays;
  return dailyVerseRefs[n % dailyVerseRefs.length];
}
