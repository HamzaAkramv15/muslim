class TranslationImportError implements Exception {
  TranslationImportError(this.message);
  final String message;
  @override
  String toString() => 'TranslationImportError: $message';
}

/// Attribution data read from the file footer. Shown wherever the text is.
class TranslationMeta {
  const TranslationMeta({
    required this.id,
    required this.name,
    required this.translator,
    required this.language,
    required this.lastUpdate,
    required this.source,
  });
  final String id, name, translator, language, lastUpdate, source;
}

class Translation {
  const Translation(this.meta, this.verses);
  final TranslationMeta meta;

  /// Keyed 'surah:ayah'. Wording is exactly as in the file.
  final Map<String, String> verses;
}

/// Reads only the attribution footer (the last few lines) without parsing the
/// 6,236 verses, so a list can show names without loading every translation.
TranslationMeta? parseTranslationMeta(String text) {
  final tail = text.length > 4000 ? text.substring(text.length - 4000) : text;
  final meta = <String, String>{};
  final metaRe = RegExp(
    r'^#\s+(Name|Translator|Language|ID|Last Update|Source):\s*(.*)$',
  );
  for (final line in tail.split('\n')) {
    final m = metaRe.firstMatch(line);
    if (m != null) meta[m.group(1)!] = m.group(2)!.trim();
  }
  for (final required in ['Translator', 'Language', 'ID', 'Name']) {
    if ((meta[required] ?? '').isEmpty) return null;
  }
  return TranslationMeta(
    id: meta['ID']!,
    name: meta['Name']!,
    translator: meta['Translator']!,
    language: meta['Language']!,
    lastUpdate: meta['Last Update'] ?? '',
    source: meta['Source'] ?? '',
  );
}

/// Parses a Tanzil translation file (registry `tanzil-translations`) and
/// checks that it covers exactly the verses of the Quran text, nothing more.
Translation importTranslation({
  required String text,
  required Set<String> expectedVerseKeys,
}) {
  final verses = <String, String>{};
  final meta = <String, String>{};
  final metaRe = RegExp(
    r'^#\s+(Name|Translator|Language|ID|Last Update|Source):\s*(.*)$',
  );
  for (final line in text.split('\n')) {
    final m = metaRe.firstMatch(line);
    if (m != null) {
      meta[m.group(1)!] = m.group(2)!.trim();
      continue;
    }
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split('|');
    if (parts.length < 3) continue;
    final key = '${parts[0]}:${parts[1]}';
    if (verses.containsKey(key)) {
      throw TranslationImportError('duplicate verse $key');
    }
    verses[key] = parts.sublist(2).join('|');
  }
  for (final required in ['Translator', 'Language', 'ID', 'Name']) {
    if ((meta[required] ?? '').isEmpty) {
      throw TranslationImportError('missing $required in file footer');
    }
  }
  for (final k in expectedVerseKeys) {
    if (!verses.containsKey(k)) {
      throw TranslationImportError('missing verse $k');
    }
  }
  final extra = verses.keys.where((k) => !expectedVerseKeys.contains(k));
  if (extra.isNotEmpty) {
    throw TranslationImportError('unknown verse ${extra.first}');
  }
  return Translation(
    TranslationMeta(
      id: meta['ID']!,
      name: meta['Name']!,
      translator: meta['Translator']!,
      language: meta['Language']!,
      lastUpdate: meta['Last Update'] ?? '',
      source: meta['Source'] ?? '',
    ),
    verses,
  );
}
