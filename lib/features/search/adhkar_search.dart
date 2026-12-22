import '../adhkar/adhkar.dart';
import 'quran_search.dart';

class DhikrHit {
  const DhikrHit(this.category, this.dhikr);
  final AdhkarCategory category;
  final Dhikr dhikr;
}

/// Search over the adhkar and duas (their hadith text, the builder's one-line
/// summary and the category title). Arabic is folded for matching only
/// (diacritics, alef forms), the stored text is never changed. An Arabic query
/// searches the Arabic; any other query searches the English.
List<DhikrHit> searchAdhkar(
  List<AdhkarCategory> categories,
  String query, {
  int limit = 20,
}) {
  final q = query.trim();
  if (q.length < 2) return const [];
  final arabic = RegExp(r'[؀-ۿ]').hasMatch(q);
  final nq = arabic ? normalizeArabic(q) : q.toLowerCase();
  bool hit(String s) =>
      arabic ? normalizeArabic(s).contains(nq) : s.toLowerCase().contains(nq);
  final out = <DhikrHit>[];
  for (final c in categories) {
    final titleHit = hit(arabic ? c.titleAr : c.titleEn);
    for (final d in c.items) {
      final h = d.hadith;
      final found =
          titleHit ||
          (arabic
              ? hit(h.arabic) || hit(h.claimAr)
              : hit(h.english) || hit(h.claimEn));
      if (found) {
        out.add(DhikrHit(c, d));
        if (out.length >= limit) return out;
      }
    }
  }
  return out;
}
