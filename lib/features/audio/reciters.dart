import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

/// Recitation catalog. Source: registry `alquran-cloud-audio`; each edition
/// and bitrate below was confirmed to exist with an HTTP request on
/// 2026-12-14. Recordings stay the property of their reciters (personal and
/// educational use, owner decision recorded in docs/sources/owner-decisions.md).
enum ReciterMode { verseByVerse, surahOnly }

class Reciter {
  const Reciter(
    this.id,
    this.englishName,
    this.mode,
    this.bitrate, {
    this.server,
    this.arabicName,
    this.recitation,
    this.surahs,
    this.timingId,
  });

  /// alquran.cloud edition identifier, or `mq.<id>` for mp3quran.net.
  final String id;
  final String englishName; // as the source lists it
  final ReciterMode mode;
  final int bitrate;

  /// Base URL of surah files for mp3quran.net recitations (null otherwise).
  final String? server;
  final String? arabicName;

  /// e.g. Murattal or Mujawwad, when the source gives it.
  final String? recitation;

  /// Surahs the source actually has; null means all 114.
  final Set<int>? surahs;

  /// mp3quran.net `ayat_timing` id; when set, the app can follow the verse
  /// being recited inside a whole-surah file.
  final int? timingId;

  /// True when the reader can highlight the current ayah while playing.
  bool get followsAyah => canHighlightAyah || timingId != null;

  bool hasSurah(int surah) => surahs == null || surahs!.contains(surah);

  String get sourceId =>
      server == null ? 'alquran-cloud-audio' : 'mp3quran-audio';

  /// Only verse-by-verse files let us highlight the verse being recited
  /// without separate timing data.
  bool get canHighlightAyah => mode == ReciterMode.verseByVerse;
}

/// Arabic names on the built-in reciters are the builder's, unreviewed.
const reciters = <Reciter>[
  Reciter(
    'ar.alafasy',
    'Mishary Alafasy',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'مشاري راشد العفاسي',
  ),
  Reciter(
    'ar.abdurrahmaansudais',
    'Abdurrahmaan As-Sudais',
    ReciterMode.verseByVerse,
    192,
    arabicName: 'عبد الرحمن السديس',
  ),
  Reciter(
    'ar.saoodshuraym',
    'Saood bin Ibraaheem Ash-Shuraym',
    ReciterMode.verseByVerse,
    64,
    arabicName: 'سعود الشريم',
  ),
  Reciter(
    'ar.husary',
    'Husary',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'محمود خليل الحصري',
  ),
  Reciter(
    'ar.husarymujawwad',
    'Husary (Mujawwad)',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'محمود خليل الحصري (المجوّد)',
  ),
  Reciter(
    'ar.mahermuaiqly',
    'Maher Al Muaiqly',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'ماهر المعيقلي',
  ),
  Reciter(
    'ar.hudhaify',
    'Hudhaify',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'علي الحذيفي',
  ),
  Reciter(
    'ar.shaatree',
    'Abu Bakr Ash-Shaatree',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'أبو بكر الشاطري',
  ),
  Reciter(
    'ar.ahmedajamy',
    'Ahmed ibn Ali al-Ajamy',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'أحمد بن علي العجمي',
  ),
  Reciter(
    'ar.hanirifai',
    'Hani Rifai',
    ReciterMode.verseByVerse,
    192,
    arabicName: 'هاني الرفاعي',
  ),
  Reciter(
    'ar.abdullahbasfar',
    'Abdullah Basfar',
    ReciterMode.verseByVerse,
    192,
    arabicName: 'عبد الله بصفر',
  ),
  Reciter(
    'ar.aymanswoaid',
    'Ayman Sowaid',
    ReciterMode.verseByVerse,
    64,
    arabicName: 'أيمن سويد',
  ),
  Reciter(
    'ar.muhammadayyoub',
    'Muhammad Ayyoub',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'محمد أيوب',
  ),
  Reciter(
    'ar.muhammadjibreel',
    'Muhammad Jibreel',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'محمد جبريل',
  ),
  Reciter(
    'ar.abdulsamad',
    'Abdul Samad',
    ReciterMode.verseByVerse,
    64,
    arabicName: 'عبد الباسط عبد الصمد',
  ),
  Reciter(
    'ar.abdulbasitmurattal',
    'Abdul Basit',
    ReciterMode.verseByVerse,
    192,
    arabicName: 'عبد الباسط عبد الصمد (مرتّل)',
  ),
  Reciter(
    'ar.minshawi',
    'Minshawi',
    ReciterMode.verseByVerse,
    128,
    arabicName: 'محمد صديق المنشاوي',
  ),
  Reciter(
    'ar.yasseraldossari',
    'Yasser ad-Dossari',
    ReciterMode.surahOnly,
    128,
    arabicName: 'ياسر الدوسري',
  ),
  Reciter(
    'ar.adilkalbani',
    'Adil al-Kalbani',
    ReciterMode.surahOnly,
    128,
    arabicName: 'عادل الكلباني',
  ),
  Reciter(
    'ar.mohamedtablawi',
    'Mohamed at-Tablawi',
    ReciterMode.surahOnly,
    128,
    arabicName: 'محمد الطبلاوي',
  ),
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

/// Every reciter the app can play: the verse-by-verse set above plus the
/// mp3quran.net catalogue once [loadReciterCatalogue] has run.
List<Reciter> allReciters = List.of(reciters);

/// Adds the bundled mp3quran.net catalogue (assets/data/reciters_mp3quran.json,
/// built by tool/make_reciters.py). Safe to call more than once.
Future<void> loadReciterCatalogue(AssetBundle bundle) async {
  final raw = await bundle.loadString('assets/data/reciters_mp3quran.json');
  allReciters = [...reciters, ...parseReciterCatalogue(raw)];
}

List<Reciter> parseReciterCatalogue(String json) {
  final doc = jsonDecode(json) as Map<String, dynamic>;
  final out = <Reciter>[];
  for (final e in (doc['recitations'] as List).cast<Map<String, dynamic>>()) {
    final server = e['server'] as String?;
    if (server == null || !server.startsWith('https://')) continue;
    final surahs = (e['surahs'] as List?)?.cast<int>();
    final rec = (e['recitation'] as String?) ?? '';
    out.add(
      Reciter(
        e['id'] as String,
        (e['reciter'] as String).replaceAll(RegExp(r'\s+'), ' '),
        ReciterMode.surahOnly,
        0,
        server: server.endsWith('/') ? server : '$server/',
        arabicName: (e['reciterAr'] as String?)?.isEmpty ?? true
            ? null
            : e['reciterAr'] as String,
        recitation: rec.isEmpty ? null : rec,
        surahs: surahs == null ? null : Set.unmodifiable(surahs),
        timingId: e['timingId'] as int?,
      ),
    );
  }
  return out;
}

const _cdn = 'https://cdn.islamic.network/quran';

Uri ayahUrl(Reciter r, Map<int, int> counts, int surah, int ayah) {
  if (!r.canHighlightAyah) {
    throw StateError('${r.englishName} has surah files only');
  }
  return Uri.parse(
    '$_cdn/audio/${r.bitrate}/${r.id}/${globalAyahNumber(counts, surah, ayah)}.mp3',
  );
}

Uri surahUrl(Reciter r, int surah) {
  if (surah < 1 || surah > 114) throw RangeError.range(surah, 1, 114, 'surah');
  if (r.server != null) {
    if (!r.hasSurah(surah)) {
      throw StateError('${r.englishName} has no recording of surah $surah');
    }
    return Uri.parse('${r.server}${surah.toString().padLeft(3, '0')}.mp3');
  }
  return Uri.parse('$_cdn/audio-surah/${r.bitrate}/${r.id}/$surah.mp3');
}

String _nameKey(String s) =>
    s.toLowerCase().replaceAll(RegExp(r"[\s\-'’`.()]|\b(al|el|ad|as)\b"), '');

/// Reciters to suggest when [r] has no recording of [surah]: other recordings
/// by the same reciter first, then reciters that cover every surah and can
/// follow the verse being recited. Never includes [r] itself.
List<Reciter> alternativesFor(Reciter r, int surah, {int limit = 5}) {
  final key = _nameKey(r.englishName);
  final out = <Reciter>[];
  bool add(Reciter c) {
    if (c.id == r.id || !c.hasSurah(surah) || out.any((o) => o.id == c.id))
      return false;
    out.add(c);
    return true;
  }

  for (final c in allReciters) {
    if (_nameKey(c.englishName) == key) add(c);
  }
  for (final c in allReciters) {
    if (out.length >= limit) break;
    if (c.surahs == null && c.followsAyah) add(c);
  }
  return out.take(limit).toList();
}
