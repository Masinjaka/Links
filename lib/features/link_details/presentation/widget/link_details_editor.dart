import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linkvault/features/add_link/domain/tag_name_normalizer.dart';
import 'package:linkvault/features/add_link/provider/add_link_providers.dart';
import 'package:linkvault/features/collections/provider/collections_providers.dart';
import 'package:linkvault/features/feed/repository/link_entities.dart';

/// Saves single-field edits made directly in the link details sheet by
/// rewriting the link's draft with just that field changed.
class LinkDetailsEditor {
  const LinkDetailsEditor({
    required this.ref,
    required this.link,
    required this.collectionId,
  });

  final WidgetRef ref;
  final LinkWithTags link;
  final int? collectionId;

  Future<void> saveTitle(String value) {
    final title = value.trim();
    if (title.isEmpty || title == link.link.title) return Future.value();
    return _save(title: title);
  }

  Future<void> saveUrl(String value) {
    final url = value.trim();
    final uri = Uri.tryParse(url.contains('://') ? url : 'https://$url');
    if (uri == null || uri.host.isEmpty || url == link.link.displayUrl) {
      return Future.value();
    }
    return _save(url: url);
  }

  Future<void> addTag(String raw) {
    final tag = normalizeTagName(raw);
    final names = _tagNames;
    if (tag == null || names.contains(tag)) return Future.value();
    return _save(tags: [...names, tag]);
  }

  Future<void> removeTag(String name) {
    return _save(tags: _tagNames.where((tag) => tag != name).toList());
  }

  /// Moves the link out of the collection shown here and into [id]
  /// (or out of it only, for "no collection"). Other memberships stay.
  Future<void> setCollection(int? id) async {
    if (id == collectionId) return;
    final collections = ref.read(collectionsRepositoryProvider);
    final current = collectionId;
    if (current != null) await collections.removeLink(current, link.link.id);
    if (id != null) await collections.addLink(id, link.link.id);
  }

  List<String> get _tagNames => [for (final tag in link.tags) tag.name];

  Future<void> _save({String? url, String? title, List<String>? tags}) {
    final current = link.link;
    return ref
        .read(addLinkRepositoryProvider)
        .update(
          current.id,
          LinkDraft(
            url: url ?? current.displayUrl,
            title: title ?? current.title,
            description: current.description,
            note: current.note,
            tags: tags ?? _tagNames,
            // Memberships are merged (never removed) by this update; the
            // current one is passed so the inbox/active status stays right.
            collectionIds: collectionId == null ? const [] : [collectionId!],
          ),
        );
  }
}
