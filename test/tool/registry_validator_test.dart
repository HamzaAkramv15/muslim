import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/validate_registry.dart';

String record({
  String licence = 'CC-BY-3.0',
  String status = 'unreviewed',
  String redistribution = 'true',
  String bundle = 'false',
  bool omitLicence = false,
  String override = '',
}) =>
    '''
sources:
  - id: src-1
    title: Example
    kind: quran_text
    author: Someone
    edition: v1
    url: https://example.org
    ${omitLicence ? '' : 'licence: $licence'}
    retrieved: 2026-12-14
    provides: text
    limitations: none known
    offline: true
    update_policy: manual
    fallback: none
    redistribution_allowed: $redistribution
    bundle_offline: $bundle
    $override
    review_status: $status
''';

void main() {
  test('rejects record missing licence', () {
    final errors = validateRegistry(record(omitLicence: true));
    expect(errors.any((e) => e.contains('licence')), isTrue);
  });

  test('rejects review_status verified', () {
    final errors = validateRegistry(record(status: 'verified'));
    expect(errors.any((e) => e.contains('review_status')), isTrue);
  });

  test('rejects redistribution_allowed false with bundle_offline true', () {
    final errors = validateRegistry(
      record(redistribution: 'false', bundle: 'true'),
    );
    expect(errors.any((e) => e.contains('bundle_offline')), isTrue);
  });

  test('accepts gap record with licence unknown', () {
    expect(
      validateRegistry(record(licence: 'unknown', status: 'gap')),
      isEmpty,
    );
  });

  test('accepts complete unreviewed record', () {
    expect(validateRegistry(record()), isEmpty);
  });

  test('real registry file validates', () {
    final text = File('docs/sources/registry.yaml').readAsStringSync();
    expect(validateRegistry(text), isEmpty);
  });

  test(
    'bundling without redistribution rights needs a written owner decision',
    () {
      final without = validateRegistry(
        record(redistribution: 'false', bundle: 'true'),
      );
      expect(without.any((e) => e.contains('owner_override')), isTrue);
      final short = validateRegistry(
        record(
          redistribution: 'false',
          bundle: 'true',
          override: 'owner_override: "ok"',
        ),
      );
      expect(short.any((e) => e.contains('owner_override')), isTrue);
      final ok = validateRegistry(
        record(
          redistribution: 'false',
          bundle: 'true',
          override: 'owner_override: "Owner decision 2026-12-15: include anyway, non-profit app."',
        ),
      );
      expect(ok, isEmpty);
    },
  );
}
