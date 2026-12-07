import 'package:linkvault/features/feed/repository/link_entities.dart';

/// The "All" chip of the link picker's tag rail.
const pickerAllTagsFilter = 'ALL_ASSETS';

/// The tag chips for [links]: "All", then each tag once, A to Z.
List<String> pickerTagFilters(List<LinkWithTags> links) {
  final byKey = <String, String>{};
  for (final link in links) {
    for (final tag in link.tags) {
      byKey.putIfAbsent(tag.name.toLowerCase(), () => tag.name);
    }
  }
  final keys = byKey.keys.toList()..sort();
  return [pickerAllTagsFilter, for (final key in keys) byKey[key]!];
}

/// [links] narrowed to [tag] (unless it is "All") and to [query], which
/// matches the title, address or a tag name.
List<LinkWithTags> filterPickerLinks(
  List<LinkWithTags> links, {
  required String query,
  required String tag,
}) {
  final text = query.trim().toLowerCase();
  final tagKey = tag.toLowerCase();
  final anyTag = tag == pickerAllTagsFilter;
  if (text.isEmpty && anyTag) return links;
  return links
      .where((item) {
        if (!anyTag && !item.tags.any((t) => t.name.toLowerCase() == tagKey)) {
          return false;
        }
        return text.isEmpty ||
            item.link.title.toLowerCase().contains(text) ||
            item.link.displayUrl.toLowerCase().contains(text) ||
            item.tags.any((t) => t.name.toLowerCase().contains(text));
      })
      .toList(growable: false);
}
