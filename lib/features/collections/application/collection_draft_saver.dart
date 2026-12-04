import 'package:linkvault/features/collections/repository/collections_repository.dart';

/// Saves the collection sheet: updates the collection [id], or creates a
/// new one and files the links picked for it. Returns the collection's id.
Future<int> saveCollectionDraft(
  CollectionsRepository repository, {
  int? id,
  required String title,
  required String iconKey,
  String? tagName,
  Iterable<int> linkIds = const [],
}) async {
  if (id != null) {
    await repository.update(id, title, 'CUSTOM', iconKey, tagName: tagName);
    return id;
  }
  final created = await repository.create(
    title,
    'CUSTOM',
    iconKey,
    tagName: tagName,
  );
  for (final linkId in linkIds) {
    await repository.addLink(created, linkId);
  }
  return created;
}
