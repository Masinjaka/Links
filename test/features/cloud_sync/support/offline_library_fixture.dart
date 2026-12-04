import 'package:drift/drift.dart';
import 'package:linkvault/core/database/app_database.dart';

class OfflineLibraryFixture {
  static const linkCount = 125;
  static const collectionCount = 12;

  Future<void> populate(AppDatabase database) => database.transaction(() async {
    final oldDate = DateTime.utc(2024, 1, 1);
    final collections = <int>[];
    for (var index = 0; index < collectionCount; index++) {
      collections.add(
        await database
            .into(database.collections)
            .insert(
              CollectionsCompanion.insert(
                title: 'Offline collection $index',
                type: 'PRIVATE',
                createdAt: Value(oldDate),
                updatedAt: Value(oldDate),
              ),
            ),
      );
    }
    final tag = await database
        .into(database.tags)
        .insert(TagsCompanion.insert(name: 'READING'));
    for (var index = 0; index < linkCount; index++) {
      final link = await database
          .into(database.links)
          .insert(
            LinksCompanion.insert(
              title: 'Offline bookmark $index',
              url: 'https://offline.example/article/$index',
              domain: 'offline.example',
              createdAt: Value(oldDate),
              updatedAt: Value(oldDate),
              note: Value('Saved without an account $index'),
              isFavourite: Value(index.isEven),
            ),
          );
      // Keep the last collection empty to verify it still uploads.
      await database
          .into(database.collectionLinks)
          .insert(
            CollectionLinksCompanion.insert(
              collectionId: collections[index % (collectionCount - 1)],
              linkId: link,
            ),
          );
      await database
          .into(database.linkTags)
          .insert(LinkTagsCompanion.insert(linkId: link, tagId: tag));
    }
  });
}
