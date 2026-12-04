import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/add_link/repository/drift_add_link_repository.dart';
import 'package:linkvault/features/feed/domain/feed_query.dart';
import 'package:linkvault/features/feed/domain/bookmark_state.dart';
import 'package:linkvault/features/feed/repository/feed_repository.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';

void main() {
  late AppDatabase database;
  late DriftAddLinkRepository addRepository;
  late DriftFeedRepository feedRepository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    addRepository = DriftAddLinkRepository(database);
    feedRepository = DriftFeedRepository(database);
  });

  tearDown(() => database.close());

  test('pinned links lead the list whatever the chosen sort', () async {
    final ids = <int>[];
    for (final path in ['a', 'b', 'c']) {
      ids.add(await addRepository.create(LinkDraft(url: 'example.com/$path')));
    }
    await feedRepository.setPinned({ids.last}, true);

    for (final sort in [FeedSort.oldest, FeedSort.recentlyAdded]) {
      final results = await feedRepository
          .watchLinks(FeedQuery(sort: sort))
          .first;
      expect(results.first.link.id, ids.last, reason: sort.name);
      expect(results.first.link.isPinned, isTrue);
    }
  });
}
