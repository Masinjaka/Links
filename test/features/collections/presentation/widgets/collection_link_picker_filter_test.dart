import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/core/database/app_database.dart';
import 'package:linkvault/features/collections/presentation/widget/collection_link_picker_filter.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';

import '../../../feed/presentation/widgets/support/link_card_fixture.dart';

final _at = DateTime(2026);

LinkWithTags _link(int id, String title, List<String> tags) {
  final base = linkCardFixture(_at);
  return LinkWithTags(
    link: base.link.copyWith(id: id, title: title),
    preview: base.preview,
    tags: [
      for (final (i, name) in tags.indexed)
        Tag(id: i, name: name, category: 'GENERAL', createdAt: _at),
    ],
  );
}

final _links = [
  _link(1, 'Grid systems', ['Design', 'research']),
  _link(2, 'Rust async', ['Code']),
  _link(3, 'Colour theory', ['design']),
  _link(4, 'Untagged', []),
];

List<int> _ids(List<LinkWithTags> links) => [for (final l in links) l.link.id];

void main() {
  test('tag chips start with All and list each tag once, A to Z', () {
    expect(pickerTagFilters(_links), [
      pickerAllTagsFilter,
      'Code',
      'Design',
      'research',
    ]);
  });

  test('without tags only the All chip remains', () {
    expect(pickerTagFilters([_links.last]), [pickerAllTagsFilter]);
  });

  test('a tag keeps the links that carry it, in any casing', () {
    final picked = filterPickerLinks(_links, query: '', tag: 'Design');
    expect(_ids(picked), [1, 3]);
  });

  test('the tag and the search narrow together', () {
    final picked = filterPickerLinks(_links, query: 'colour', tag: 'Design');
    expect(_ids(picked), [3]);
  });

  test('All with an empty search keeps every link', () {
    final picked = filterPickerLinks(
      _links,
      query: ' ',
      tag: pickerAllTagsFilter,
    );
    expect(_ids(picked), [1, 2, 3, 4]);
  });
}
