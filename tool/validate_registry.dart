import 'dart:io';

import 'package:yaml/yaml.dart';

const _requiredFields = [
  'id',
  'title',
  'kind',
  'author',
  'edition',
  'url',
  'licence',
  'retrieved',
  'provides',
  'limitations',
  'offline',
  'update_policy',
  'fallback',
  'redistribution_allowed',
  'bundle_offline',
  'review_status',
];

const _allowedStatus = {'unreviewed', 'gap'};

const _allowedKinds = {
  'quran_text',
  'translation',
  'audio',
  'hadith',
  'tafsir',
  'prayer_algorithm',
  'timezone',
  'calendar',
  'geodata',
  'library',
  'font',
  'package',
  'platform_doc',
  'other',
};

/// Returns error messages for the registry YAML; empty means valid.
List<String> validateRegistry(String yamlText) {
  final errors = <String>[];
  final doc = loadYaml(yamlText);
  if (doc is! YamlMap || doc['sources'] is! YamlList) {
    return ['registry must contain a top-level "sources" list'];
  }
  final seen = <String>{};
  for (final entry in doc['sources'] as YamlList) {
    if (entry is! YamlMap) {
      errors.add('source entry is not a map');
      continue;
    }
    final id = '${entry['id'] ?? '<no id>'}';
    for (final f in _requiredFields) {
      final v = entry[f];
      if (v == null || (v is String && v.trim().isEmpty)) {
        errors.add('$id: missing required field "$f"');
      }
    }
    if (!seen.add(id)) errors.add('$id: duplicate id');
    final status = entry['review_status'];
    if (status != null && !_allowedStatus.contains(status)) {
      errors.add(
        '$id: review_status "$status" not allowed '
        '(only unreviewed or gap)',
      );
    }
    final kind = entry['kind'];
    if (kind != null && !_allowedKinds.contains(kind)) {
      errors.add('$id: unknown kind "$kind"');
    }
    final override = entry['owner_override'];
    if (entry['redistribution_allowed'] == false &&
        entry['bundle_offline'] == true &&
        !(override is String && override.trim().length > 20)) {
      errors.add(
        '$id: bundle_offline true but redistribution not allowed '
        '(needs a written owner_override naming the decision and date)',
      );
    }
  }
  return errors;
}

void main() {
  final errors = validateRegistry(
    File('docs/sources/registry.yaml').readAsStringSync(),
  );
  for (final e in errors) {
    stderr.writeln(e);
  }
  if (errors.isNotEmpty) exit(1);
  stdout.writeln('registry ok');
}
