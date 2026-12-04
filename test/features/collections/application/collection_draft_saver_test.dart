import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/collections/application/collection_draft_saver.dart';
import 'package:linkvault/features/collections/repository/collections_repository.dart';

final class _RecordingRepository extends Fake implements CollectionsRepository {
  final calls = <String>[];

  @override
  Future<int> create(
    String title,
    String type,
    String iconKey, {
    String? tagName,
  }) async {
    calls.add('create $title $iconKey $tagName');
    return 9;
  }

  @override
  Future<void> update(
    int id,
    String title,
    String type,
    String iconKey, {
    String? tagName,
  }) async {
    calls.add('update $id $title');
  }

  @override
  Future<void> addLink(int collectionId, int linkId) async {
    calls.add('add $collectionId $linkId');
  }
}

void main() {
  test('a new collection is created, then its picked links filed', () async {
    final repository = _RecordingRepository();

    final id = await saveCollectionDraft(
      repository,
      title: 'Weekend reads',
      iconKey: 'bookmark',
      tagName: 'READING',
      linkIds: [4, 2],
    );

    expect(id, 9);
    expect(repository.calls, [
      'create Weekend reads bookmark READING',
      'add 9 4',
      'add 9 2',
    ]);
  });

  test('an existing collection is only updated', () async {
    final repository = _RecordingRepository();

    final id = await saveCollectionDraft(
      repository,
      id: 3,
      title: 'Work',
      iconKey: 'folder',
      linkIds: [4],
    );

    expect(id, 3);
    expect(repository.calls, ['update 3 Work']);
  });
}
