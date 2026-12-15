/// Recitation catalog. Source: registry `alquran-cloud-audio`; each edition
/// and bitrate below was confirmed to exist with an HTTP request on
/// 2026-12-14. Recordings stay the property of their reciters (personal and
/// educational use, owner decision recorded in docs/sources/owner-decisions.md).
enum ReciterMode { verseByVerse, surahOnly }

class Reciter {
  const Reciter(this.id, this.englishName, this.mode, this.bitrate);
  final String id; // alquran.cloud edition identifier
  final String englishName; // as the API lists it
  final ReciterMode mode;
  final int bitrate;
  String get sourceId => 'alquran-cloud-audio';

  /// Only verse-by-verse files let us highlight the verse being recited
  /// without separate timing data.
  bool get canHighlightAyah => mode == ReciterMode.verseByVerse;
}

const reciters = <Reciter>[
  Reciter('ar.alafasy', 'Mishary Alafasy', ReciterMode.verseByVerse, 128),
  Reciter('ar.abdurrahmaansudais', 'Abdurrahmaan As-Sudais',
      ReciterMode.verseByVerse, 192),
  Reciter('ar.saoodshuraym', 'Saood bin Ibraaheem Ash-Shuraym',
      ReciterMode.verseByVerse, 64),
  Reciter('ar.husary', 'Husary', ReciterMode.verseByVerse, 128),
  Reciter('ar.husarymujawwad', 'Husary (Mujawwad)', ReciterMode.verseByVerse, 128),
  Reciter('ar.mahermuaiqly', 'Maher Al Muaiqly', ReciterMode.verseByVerse, 128),
  Reciter('ar.hudhaify', 'Hudhaify', ReciterMode.verseByVerse, 128),
  Reciter('ar.shaatree', 'Abu Bakr Ash-Shaatree', ReciterMode.verseByVerse, 128),
  Reciter('ar.ahmedajamy', 'Ahmed ibn Ali al-Ajamy', ReciterMode.verseByVerse, 128),
  Reciter('ar.hanirifai', 'Hani Rifai', ReciterMode.verseByVerse, 192),
  Reciter('ar.abdullahbasfar', 'Abdullah Basfar', ReciterMode.verseByVerse, 192),
  Reciter('ar.aymanswoaid', 'Ayman Sowaid', ReciterMode.verseByVerse, 64),
  Reciter('ar.muhammadayyoub', 'Muhammad Ayyoub', ReciterMode.verseByVerse, 128),
  Reciter('ar.muhammadjibreel', 'Muhammad Jibreel', ReciterMode.verseByVerse, 128),
  Reciter('ar.abdulsamad', 'Abdul Samad', ReciterMode.verseByVerse, 64),
  Reciter('ar.abdulbasitmurattal', 'Abdul Basit', ReciterMode.verseByVerse, 192),
  Reciter('ar.minshawi', 'Minshawi', ReciterMode.verseByVerse, 128),
  Reciter('ar.yasseraldossari', 'Yasser ad-Dossari', ReciterMode.surahOnly, 128),
  Reciter('ar.adilkalbani', 'Adil al-Kalbani', ReciterMode.surahOnly, 128),
  Reciter('ar.mohamedtablawi', 'Mohamed at-Tablawi', ReciterMode.surahOnly, 128),
];

/// 1-based position of an ayah in the whole Quran (1..6236), computed from the
/// per-surah counts of the Tanzil metadata.
int globalAyahNumber(Map<int, int> counts, int surah, int ayah) {
  if (surah < 1 || surah > 114) throw RangeError.range(surah, 1, 114, 'surah');
  final n = counts[surah]!;
  if (ayah < 1 || ayah > n) throw RangeError.range(ayah, 1, n, 'ayah');
  var before = 0;
  for (var s = 1; s < surah; s++) {
    before += counts[s]!;
  }
  return before + ayah;
}

const _cdn = 'https://cdn.islamic.network/quran';

Uri ayahUrl(Reciter r, Map<int, int> counts, int surah, int ayah) {
  if (!r.canHighlightAyah) {
    throw StateError('${r.englishName} has surah files only');
  }
  return Uri.parse(
      '$_cdn/audio/${r.bitrate}/${r.id}/${globalAyahNumber(counts, surah, ayah)}.mp3');
}

Uri surahUrl(Reciter r, int surah) {
  if (surah < 1 || surah > 114) throw RangeError.range(surah, 1, 114, 'surah');
  return Uri.parse('$_cdn/audio-surah/${r.bitrate}/${r.id}/$surah.mp3');
}
