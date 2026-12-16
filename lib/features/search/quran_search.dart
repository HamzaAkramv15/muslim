import '../quran/quran_importer.dart';
import '../quran/surah_info.dart';
import '../quran/translation_importer.dart';

/// Folds Arabic for matching only (never for display): removes diacritics and
/// Quranic marks, tatweel; unifies alef forms, ya/alef maqsura, ta marbuta and
/// hamza carriers.
String normalizeArabic(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if ((r >= 0x0610 && r <= 0x061A) ||
        (r >= 0x064B && r <= 0x065F) ||
        r == 0x0670 ||
        (r >= 0x06D6 && r <= 0x06ED) ||
        r == 0x0640) {
      continue;
    }
    switch (r) {
      case 0x0622 || 0x0623 || 0x0625 || 0x0671:
        b.writeCharCode(0x0627); // آ أ إ ٱ -> ا
      case 0x0649 || 0x06CC:
        b.writeCharCode(0x064A); // ى ی -> ي
      case 0x0629:
        b.writeCharCode(0x0647); // ة -> ه
      case 0x0624:
        b.writeCharCode(0x0648); // ؤ -> و
      case 0x0626:
        b.writeCharCode(0x064A); // ئ -> ي
      default:
        b.writeCharCode(r);
    }
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Looser form used for matching: the Quran text marks many long vowels with
/// a small dagger alef, while everyday spelling writes a full alef, so alefs
/// are dropped on both sides.
String _loose(String s) => normalizeArabic(s).replaceAll('\u0627', '');

bool _hasArabic(String s) => RegExp(r'[؀-ۿ]').hasMatch(s);

class VerseHit {
  const VerseHit(this.surah, this.ayah, this.sourceId, this.snippet);
  final int surah, ayah;

  /// 'ar' for the Quran text, or a translation id such as 'en.sahih'.
  final String sourceId;
  final String snippet;
}

class SearchResults {
  const SearchResults(this.surahs, this.verses);
  final List<SurahInfo> surahs;
  final List<VerseHit> verses;
  bool get isEmpty => surahs.isEmpty && verses.isEmpty;
}

/// Search over surah names, the Arabic text and the selected translations.
/// Results always say where the text came from.
class QuranSearch {
  QuranSearch({required this.quran, required this.surahs})
    : _arabicIndex = [for (final a in quran) _loose(a.text)],
      _surahArabic = [for (final s in surahs) _loose(s.arabicName)];

  final List<Ayah> quran;
  final List<SurahInfo> surahs;
  final List<String> _arabicIndex;
  final List<String> _surahArabic;

  SearchResults search(
    String query, {
    required List<Translation> translations,
    int limit = 40,
  }) {
    final q = query.trim();
    if (q.isEmpty) return const SearchResults([], []);

    final ref = RegExp(r'^(\d{1,3})\s*[:\s]\s*(\d{1,3})$').firstMatch(q);
    if (ref != null) {
      final s = int.parse(ref.group(1)!), a = int.parse(ref.group(2)!);
      final hit = quran.where((x) => x.surah == s && x.ayah == a).firstOrNull;
      if (hit != null) {
        return SearchResults(const [], [VerseHit(s, a, 'ar', hit.text)]);
      }
    }

    final foundSurahs = <SurahInfo>[];
    final verses = <VerseHit>[];
    if (_hasArabic(q)) {
      final nq = _loose(q);
      for (var i = 0; i < surahs.length; i++) {
        if (_surahArabic[i].contains(nq)) foundSurahs.add(surahs[i]);
      }
      for (var i = 0; i < quran.length && verses.length < limit; i++) {
        if (_arabicIndex[i].contains(nq)) {
          verses.add(
            VerseHit(quran[i].surah, quran[i].ayah, 'ar', quran[i].text),
          );
        }
      }
    } else {
      final lq = q.toLowerCase();
      for (final s in surahs) {
        final names = '${s.transliteration} ${s.englishName}'
            .toLowerCase()
            .replaceAll(RegExp(r"[-'’]"), ' ');
        final forms = {
          lq.replaceAll(RegExp(r"[-'’]"), ' '),
          // Transliterations differ (Baqara / Baqarah): also try without a final h.
          if (lq.endsWith('h'))
            lq.substring(0, lq.length - 1).replaceAll(RegExp(r"[-'’]"), ' '),
        };
        if (forms.any(names.contains) || s.number.toString() == lq) {
          foundSurahs.add(s);
        }
      }
      for (final t in translations) {
        for (final e in t.verses.entries) {
          if (verses.length >= limit) break;
          if (e.value.toLowerCase().contains(lq)) {
            final p = e.key.split(':');
            verses.add(
              VerseHit(int.parse(p[0]), int.parse(p[1]), t.meta.id, e.value),
            );
          }
        }
      }
    }
    return SearchResults(
      foundSurahs.take(10).toList(),
      verses.take(limit).toList(),
    );
  }
}
