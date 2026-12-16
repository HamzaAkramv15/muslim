import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Pinned version of the open tafsir-api dataset (MIT licence on the
/// compilation; texts are taken from quran.com by the dataset).
const tafsirCommit = '311a038bf532fa84566ca1bb2cdbeb210da3d5ed';

class TafsirEdition {
  const TafsirEdition(
    this.slug,
    this.name,
    this.nameAr,
    this.author,
    this.lang,
  );
  final String slug, name, nameAr, author, lang;
}

/// Books offered, in the order shown. English readers see English books
/// first, Arabic readers Arabic books first; every book stays reachable.
const tafsirEditions = <TafsirEdition>[
  TafsirEdition(
    'en-al-jalalayn',
    'Al-Jalalayn (short)',
    'الجلالين',
    'Jalal al-Din al-Mahalli and Jalal al-Din al-Suyuti',
    'en',
  ),
  TafsirEdition(
    'en-tafisr-ibn-kathir',
    'Tafsir Ibn Kathir (abridged)',
    'تفسير ابن كثير',
    'Hafiz Ibn Kathir',
    'en',
  ),
  TafsirEdition(
    'en-tafsir-maarif-ul-quran',
    'Maarif-ul-Quran',
    'معارف القرآن',
    'Mufti Muhammad Shafi',
    'en',
  ),
  TafsirEdition(
    'en-tafsir-al-mukhtasar',
    'Al-Mukhtasar (short)',
    'المختصر',
    'Tafsir Center for Quranic Studies',
    'en',
  ),
  TafsirEdition(
    'ar-tafsir-muyassar',
    'Al-Muyassar (simple)',
    'التفسير الميسر',
    'King Fahd Complex',
    'ar',
  ),
  TafsirEdition(
    'ar-tafsir-as-saadi',
    'Tafsir As-Saadi',
    'تفسير السعدي',
    'Abd al-Rahman al-Saadi',
    'ar',
  ),
  TafsirEdition(
    'ar-tafsir-ibn-kathir',
    'Tafsir Ibn Kathir',
    'تفسير ابن كثير',
    'Hafiz Ibn Kathir',
    'ar',
  ),
  TafsirEdition(
    'ar-tafsir-al-jalalayn',
    'Al-Jalalayn',
    'تفسير الجلالين',
    'Jalal al-Din al-Mahalli and Jalal al-Din al-Suyuti',
    'ar',
  ),
  TafsirEdition(
    'ar-tafsir-al-tabari',
    'Tafsir al-Tabari',
    'تفسير الطبري',
    'Al-Tabari',
    'ar',
  ),
  TafsirEdition(
    'ar-tafseer-al-qurtubi',
    'Tafsir al-Qurtubi',
    'تفسير القرطبي',
    'Al-Qurtubi',
    'ar',
  ),
];

List<TafsirEdition> editionsFor(String languageCode) => [
  ...tafsirEditions.where((e) => e.lang == languageCode),
  ...tafsirEditions.where((e) => e.lang != languageCode),
];

/// Creates the HTTP client for explanations; tests replace it with a fake.
http.Client Function() tafsirClientFactory = http.Client.new;

class TafsirError implements Exception {
  TafsirError(this.message);
  final String message;
  @override
  String toString() => message;
}

Uri tafsirUrl(String slug, int surah, int ayah) => Uri.parse(
  'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@$tafsirCommit/tafsir/$slug/$surah/$ayah.json',
);

/// Parses one ayah file: `{"text": "...", "ayah": "255", "surah": "2"}`.
/// Returns null when the book has no text for the verse.
String? parseTafsir(String body) {
  final j = jsonDecode(body);
  if (j is! Map) return null;
  final t = j['text'];
  return t is String && t.trim().isNotEmpty ? t.trim() : null;
}

/// Loads the explanation of one verse from one book. The first read needs the
/// internet; the text is then kept on the device, so it works offline after.
class TafsirStore {
  TafsirStore({required this.client, this.cacheDir});
  final http.Client client;
  final Directory? cacheDir;

  Future<String?> load(TafsirEdition e, int surah, int ayah) async {
    final file = cacheDir == null
        ? null
        : File(p.join(cacheDir!.path, e.slug, '${surah}_$ayah.json'));
    if (file != null && file.existsSync()) {
      return parseTafsir(file.readAsStringSync());
    }
    final res = await client
        .get(tafsirUrl(e.slug, surah, ayah))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) throw TafsirError('HTTP ${res.statusCode}');
    final text = parseTafsir(utf8.decode(res.bodyBytes));
    if (file != null) {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(utf8.decode(res.bodyBytes));
    }
    return text;
  }
}
