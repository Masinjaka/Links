import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/core/database/providers/database_providers.dart';
import 'package:linkvault/features/collections/provider/collections_providers.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';

/// Links a new collection can start with, newest first: the ones not filed
/// in a collection yet (a link lives in one collection at a time). The new
/// collection has no id yet; the "available links" query only looks at
/// whether a link is already filed, so a placeholder id is enough.
final newCollectionLinksProvider =
    StreamProvider.autoDispose<List<LinkWithTags>>((ref) async* {
      await ref.watch(seedDatabaseProvider.future);
      yield* ref.watch(collectionsRepositoryProvider).watchAvailableLinks(0);
    });
