import 'hadith_data.dart';

/// A plain-language way into the hadith: what a reader is going through or
/// wants to learn about. Results are found by WORDS in the English text and in
/// the book's own chapter titles. That is a search, not a scholarly
/// classification, and the UI says so.
class HadithTopic {
  const HadithTopic(
    this.id,
    this.en,
    this.ar,
    this.words, {
    this.phrases = const [],
  });
  final String id, en, ar;

  /// Whole words (case-insensitive). Endings are covered by listing forms.
  final List<String> words;

  /// Multi-word phrases, worth more than a single word.
  final List<String> phrases;
}

const hadithTopics = <HadithTopic>[
  HadithTopic(
    'sad',
    'I feel sad or worried',
    'أشعر بالحزن أو القلق',
    [
      'sadness',
      'sorrow',
      'grief',
      'grieve',
      'grieved',
      'anxiety',
      'worry',
      'worries',
      'worried',
      'distress',
      'distressed',
      'calamity',
      'affliction',
      'weep',
      'weeping',
      'tears',
      'hardship',
    ],
    phrases: [
      'no worry',
      'relieve him',
      'removes his',
      'remove his grief',
      'dispel',
    ],
  ),
  HadithTopic(
    'patience',
    'Patience and hardship',
    'الصبر والشدائد',
    [
      'patience',
      'patient',
      'patiently',
      'endure',
      'endured',
      'steadfast',
      'trial',
      'trials',
      'tested',
      'hardship',
    ],
    phrases: ['be patient', 'with patience'],
  ),
  HadithTopic(
    'gratitude',
    'Gratitude and contentment',
    'الشكر والقناعة',
    [
      'thankful',
      'grateful',
      'gratitude',
      'content',
      'contentment',
      'satisfied',
      'blessings',
    ],
    phrases: ['give thanks', 'be thankful', 'rich in the soul', 'content with'],
  ),
  HadithTopic(
    'generosity',
    'Generosity and charity',
    'الكرم والصدقة',
    [
      'generous',
      'generosity',
      'charity',
      'sadaqah',
      'alms',
      'needy',
      'poor',
      'hungry',
      'feed',
      'feeds',
      'giving',
    ],
    phrases: [
      'give charity',
      'spend in the cause',
      'spend on',
      'feed the hungry',
      'upper hand',
    ],
  ),
  HadithTopic(
    'sacrifice',
    'Self-sacrifice and putting others first',
    'الإيثار والتضحية',
    [
      'sacrifice',
      'sacrificed',
      'preferred',
      'prefer',
      'preference',
      'selfless',
      'unselfish',
    ],
    phrases: [
      'prefer others',
      'preferred others',
      'in preference',
      'gave himself',
      'gives preference',
      'for his brother what he loves for himself',
      'love for his brother',
    ],
  ),
  HadithTopic(
    'clean',
    'Cleanliness and purity',
    'النظافة والطهارة',
    [
      'clean',
      'cleanliness',
      'purity',
      'purify',
      'purified',
      'wash',
      'washing',
      'washed',
      'ablution',
      'hygiene',
      'perfume',
      'bath',
      'bathe',
      'nails',
      'miswak',
      'siwak',
      'toothstick',
    ],
    phrases: ['half of faith', 'cleanliness is'],
  ),
  HadithTopic(
    'knowledge',
    'Knowledge and learning (science)',
    'العلم والتعلم',
    [
      'knowledge',
      'learn',
      'learned',
      'learning',
      'teach',
      'taught',
      'teaching',
      'scholar',
      'scholars',
      'ignorance',
      'wisdom',
      'study',
      'understanding',
    ],
    phrases: [
      'seeks knowledge',
      'seek knowledge',
      'path of knowledge',
      'people of knowledge',
    ],
  ),
  HadithTopic(
    'honesty',
    'Honesty and trust',
    'الصدق والأمانة',
    [
      'truthful',
      'truthfulness',
      'honest',
      'honesty',
      'trustworthy',
      'trust',
      'liar',
      'lie',
      'lies',
      'lying',
      'deceive',
      'deceit',
      'cheat',
      'cheats',
    ],
    phrases: ['stick to truth', 'adhere to truth'],
  ),
  HadithTopic(
    'family',
    'Parents and family',
    'الوالدان والأسرة',
    [
      'parents',
      'mother',
      'father',
      'kinship',
      'relatives',
      'wife',
      'wives',
      'husband',
      'children',
      'daughters',
      'orphan',
      'orphans',
    ],
    phrases: [
      'ties of kinship',
      'kindness to parents',
      'dutiful to your parents',
      'good to his wife',
    ],
  ),
  HadithTopic(
    'forgive',
    'Forgiveness and repentance',
    'المغفرة والتوبة',
    [
      'forgive',
      'forgives',
      'forgiven',
      'forgiveness',
      'repent',
      'repents',
      'repentance',
      'sins',
      'sin',
      'pardon',
    ],
    phrases: ['seek forgiveness', 'asks forgiveness', 'turn in repentance'],
  ),
  HadithTopic(
    'mercy',
    'Mercy and kindness',
    'الرحمة واللطف',
    [
      'mercy',
      'merciful',
      'compassion',
      'compassionate',
      'kindness',
      'kind',
      'gentle',
      'gentleness',
      'tender',
    ],
    phrases: ['have mercy', 'shows mercy', 'show mercy', 'be kind'],
  ),
  HadithTopic(
    'anger',
    'Anger and self-control',
    'الغضب وضبط النفس',
    ['anger', 'angry', 'wrath', 'rage', 'restrain', 'restrains', 'temper'],
    phrases: [
      'control himself',
      'controls himself',
      'strong man',
      'do not become angry',
      'does not become angry',
    ],
  ),
  HadithTopic(
    'trust',
    'Trusting in Allah',
    'التوكل على الله',
    [
      'rely',
      'relied',
      'reliance',
      'provision',
      'sustenance',
      'dependence',
      'tawakkul',
    ],
    phrases: [
      'trust in allah',
      'relied upon allah',
      'rely upon allah',
      'put your trust',
    ],
  ),
  HadithTopic(
    'justice',
    'Justice and fairness',
    'العدل والإنصاف',
    [
      'justice',
      'just',
      'fair',
      'fairness',
      'oppress',
      'oppression',
      'oppressor',
      'oppressed',
      'wrong',
      'wronged',
    ],
    phrases: ['be just', 'do justice', 'help your brother'],
  ),
  HadithTopic(
    'health',
    'Health and caring for the sick',
    'الصحة وعيادة المريض',
    [
      'sick',
      'illness',
      'disease',
      'medicine',
      'cure',
      'health',
      'healthy',
      'healing',
      'patient',
      'ailment',
      'pain',
    ],
    phrases: [
      'visit the sick',
      'visits the sick',
      'visiting the sick',
      'seek treatment',
    ],
  ),
  HadithTopic(
    'manners',
    'Good manners and neighbours',
    'حسن الخلق والجيران',
    [
      'manners',
      'character',
      'neighbour',
      'neighbours',
      'neighbor',
      'neighbors',
      'greet',
      'greeting',
      'smile',
      'smiling',
      'courtesy',
      'guest',
      'guests',
      'brother',
      'brotherhood',
    ],
    phrases: [
      'good character',
      'best in character',
      'spread peace',
      'honour his guest',
    ],
  ),
];

class TopicHit {
  TopicHit(this.book, this.entry, this.score, this.matched);
  final HadithBook book;
  final HadithEntry entry;
  final double score;

  /// The words or phrases that matched, for showing why it was found.
  final List<String> matched;
}

final _wordCache = <String, RegExp>{};
RegExp _word(String w) => _wordCache.putIfAbsent(
  w,
  () => RegExp('\\b${RegExp.escape(w)}\\b', caseSensitive: false),
);

const _stop = {
  'the',
  'and',
  'for',
  'with',
  'that',
  'this',
  'are',
  'was',
  'were',
  'from',
  'about',
  'have',
  'has',
  'what',
  'when',
  'where',
  'who',
  'how',
  'why',
  'not',
  'but',
  'you',
  'your',
  'his',
  'her',
  'its',
  'our',
  'they',
  'them',
  'there',
  'into',
  'any',
  'all',
};

/// Words from what the user typed: letters only, 3 or more characters, with
/// everyday filler words dropped so they do not match everything.
List<String> queryWords(String q) => [
  for (final m in RegExp(r"[A-Za-z']{3,}").allMatches(q.toLowerCase()))
    if (!_stop.contains(m.group(0))) m.group(0)!,
];

/// Scores one hadith for a set of words and phrases. A phrase counts 3, a word
/// 1, and a hit in the chapter title adds 1 per word. Zero means no match.
({double score, List<String> matched}) scoreText(
  String english,
  String chapter,
  List<String> words,
  List<String> phrases,
) {
  final lower = english.toLowerCase();
  var score = 0.0;
  final matched = <String>[];
  for (final p in phrases) {
    if (lower.contains(p)) {
      score += 3;
      matched.add(p);
    }
  }
  for (final w in words) {
    if (_word(w).hasMatch(lower)) {
      score += 1;
      matched.add(w);
    }
    if (chapter.isNotEmpty && _word(w).hasMatch(chapter)) score += 1;
  }
  return (score: score, matched: matched);
}

/// Searches the given books. [minScore] keeps weak single-word matches out
/// when a topic has many words; results are sorted best first, then by the
/// better-known collections.
List<TopicHit> searchHadith(
  List<HadithBook> books, {
  required List<String> words,
  List<String> phrases = const [],
  double minScore = 1,
  int limit = 150,
}) {
  if (words.isEmpty && phrases.isEmpty) return const [];
  const order = [
    'bukhari',
    'muslim',
    'nawawi',
    'tirmidhi',
    'abudawud',
    'ibnmajah',
    'nasai',
    'malik',
    'qudsi',
    'dehlawi',
  ];
  final hits = <TopicHit>[];
  for (final b in books) {
    for (final e in b.entries) {
      if (e.english.isEmpty) continue;
      final chapter = (b.sections[e.section] ?? '').toLowerCase();
      final r = scoreText(e.english, chapter, words, phrases);
      if (r.score >= minScore) hits.add(TopicHit(b, e, r.score, r.matched));
    }
  }
  hits.sort((a, b) {
    final c = b.score.compareTo(a.score);
    if (c != 0) return c;
    final ia = order.indexOf(a.book.id), ib = order.indexOf(b.book.id);
    return (ia < 0 ? 99 : ia).compareTo(ib < 0 ? 99 : ib);
  });
  return hits.take(limit).toList();
}

List<TopicHit> searchTopic(
  List<HadithBook> books,
  HadithTopic t, {
  int limit = 150,
}) => searchHadith(
  books,
  words: t.words,
  phrases: t.phrases,
  minScore: t.phrases.isEmpty ? 1 : 1,
  limit: limit,
);

/// Same as [searchHadith] but gives the screen a chance to paint between
/// books, so a big library never freezes the app while it searches.
Future<List<TopicHit>> searchHadithAsync(
  List<HadithBook> books, {
  required List<String> words,
  List<String> phrases = const [],
  double minScore = 1,
  int limit = 150,
}) async {
  final all = <TopicHit>[];
  for (final b in books) {
    all.addAll(
      searchHadith(
        [b],
        words: words,
        phrases: phrases,
        minScore: minScore,
        limit: limit,
      ),
    );
    await Future<void>.delayed(Duration.zero);
  }
  const order = [
    'bukhari',
    'muslim',
    'nawawi',
    'tirmidhi',
    'abudawud',
    'ibnmajah',
    'nasai',
    'malik',
    'qudsi',
    'dehlawi',
  ];
  all.sort((a, b) {
    final c = b.score.compareTo(a.score);
    if (c != 0) return c;
    final ia = order.indexOf(a.book.id), ib = order.indexOf(b.book.id);
    return (ia < 0 ? 99 : ia).compareTo(ib < 0 ? 99 : ib);
  });
  return all.take(limit).toList();
}
