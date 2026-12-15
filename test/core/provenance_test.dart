import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/core/provenance/source_ref.dart';

void main() {
  test('ReviewStatus has no verified value', () {
    expect(ReviewStatus.values.map((e) => e.name), ['unreviewed', 'gap']);
  });

  test('SourceRef requires non-empty id', () {
    expect(() => SourceRef(''), throwsA(isA<AssertionError>()));
  });
}
