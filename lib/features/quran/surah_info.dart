import 'quran_importer.dart';

class SurahInfo {
  const SurahInfo({
    required this.number,
    required this.ayat,
    required this.arabicName,
    required this.transliteration,
    required this.englishName,
    required this.meccan,
  });
  final int number, ayat;
  final String arabicName, transliteration, englishName;
  final bool meccan;
}

/// From Tanzil quran-data.xml (registry `tanzil-quran-metadata`).
List<SurahInfo> surahsFromMetadataXml(String xml) {
  final re = RegExp(r'<sura\s+([^>]*?)/>');
  String attr(String s, String name) =>
      RegExp('$name="([^"]*)"').firstMatch(s)?.group(1) ?? '';
  final out = <SurahInfo>[];
  for (final m in re.allMatches(xml)) {
    final a = m.group(1)!;
    out.add(
      SurahInfo(
        number: int.parse(attr(a, 'index')),
        ayat: int.parse(attr(a, 'ayas')),
        arabicName: attr(a, 'name'),
        transliteration: attr(a, 'tname'),
        englishName: attr(a, 'ename'),
        meccan: attr(a, 'type') == 'Meccan',
      ),
    );
  }
  return out;
}

class AyahDisplay {
  const AyahDisplay(this.basmala, this.rest);
  final String? basmala;
  final String rest;
}

/// Removes Arabic combining marks so spelling variants of the same letters
/// compare equal (used only for matching, never for display).
String _skeleton(String s) => s.replaceAll(
  RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'),
  '',
);

/// The Tanzil file puts the basmala at the start of ayah 1 of every surah
/// except 1 and 9, and spells it slightly differently in some surahs (for
/// example 95 and 97), so we match the four basmala words by their letters
/// and show the file's own spelling as a header. Stored text is never
/// changed. `basmala` is the text of ayah 1:1.
AyahDisplay splitBasmala(Ayah a, String basmala) {
  if (a.ayah == 1 && a.surah != 1 && a.surah != 9) {
    final want = _skeleton(basmala).split(RegExp(r'\s+'));
    final words = a.text.split(RegExp(r'\s+'));
    if (words.length > want.length) {
      final head = words.take(want.length).toList();
      if (_skeleton(head.join(' ')) == want.join(' ')) {
        return AyahDisplay(head.join(' '), words.skip(want.length).join(' '));
      }
    }
  }
  return AyahDisplay(null, a.text);
}

class JuzInfo {
  const JuzInfo(this.number, this.surah, this.ayah);
  final int number, surah, ayah;
}

/// Juz start positions from Tanzil quran-data.xml (registry `tanzil-quran-metadata`).
List<JuzInfo> juzsFromMetadataXml(String xml) {
  final re = RegExp(r'<juz\s+index="(\d+)"\s+sura="(\d+)"\s+aya="(\d+)"');
  return [
    for (final m in re.allMatches(xml))
      JuzInfo(
        int.parse(m.group(1)!),
        int.parse(m.group(2)!),
        int.parse(m.group(3)!),
      ),
  ];
}

/// The juz (1..30) containing a verse: the last juz that starts at or before it.
/// The last verse of the juz that contains [surah]:[ayah]. A juz often ends in
/// the middle of a surah, or runs across several surahs.
(int, int) juzEndOf(
  List<JuzInfo> juzs,
  Map<int, int> counts,
  int surah,
  int ayah,
) {
  final n = juzOf(juzs, surah, ayah);
  final next = juzs.where((j) => j.number == n + 1).firstOrNull;
  if (next == null) return (114, counts[114]!);
  if (next.ayah > 1) return (next.surah, next.ayah - 1);
  return (next.surah - 1, counts[next.surah - 1]!);
}

int juzOf(List<JuzInfo> juzs, int surah, int ayah) {
  var found = 1;
  for (final j in juzs) {
    if (j.surah < surah || (j.surah == surah && j.ayah <= ayah)) {
      found = j.number;
    } else {
      break;
    }
  }
  return found;
}
