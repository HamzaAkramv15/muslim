/// Review state of an item. There is deliberately no `verified` value:
/// only the owner's reviewers may verify content, outside the app code.
enum ReviewStatus { unreviewed, gap }

/// Points at a record in docs/sources/registry.yaml.
class SourceRef {
  const SourceRef(this.id, {this.note}) : assert(id != '');

  final String id;
  final String? note;
}
