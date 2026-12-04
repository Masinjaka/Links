part of 'link_details_widgets.dart';

class LinkDetailsBody extends ConsumerWidget {
  const LinkDetailsBody({
    super.key,
    required this.link,
    this.collectionId,
    this.sheetMode = false,
  });

  final LinkWithTags link;
  final int? collectionId;
  final bool sheetMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commands = LinkDetailsCommands(
      context: context,
      ref: ref,
      link: link,
      collectionId: collectionId,
      sheetMode: sheetMode,
    );
    final collections = ref.watch(feedCollectionsProvider).value ?? const [];
    final linked = ref.watch(linkDetailsCollectionProvider(link.link.id)).value;
    var collectionName = linked?.title;
    var currentCollectionId = linked?.id;
    for (final collection in collections) {
      if (collection.id == collectionId) {
        collectionName = collection.title;
        currentCollectionId = collection.id;
      }
    }
    final editor = LinkDetailsEditor(
      ref: ref,
      link: link,
      collectionId: currentCollectionId,
    );

    final content = Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(24, sheetMode ? 28 : 20, 24, 24),
            children: [
              // Sheets close by dragging down; only the page needs a header.
              if (!sheetMode) ...[
                LinkDetailsHeader(onClose: commands.navigateBack),
                const SizedBox(height: 16),
              ],
              LinkDetailsSummaryCard(
                link: link,
                editor: editor,
                onOpenExternally: commands.open,
                onOptions: () => showLinkOptionsSheet(
                  context: context,
                  link: link.link,
                  onSelected: commands.handleMenuAction,
                ),
              ),
              const SizedBox(height: 14),
              LinkDetailsCollectionPill(
                collectionName: collectionName,
                collectionId: currentCollectionId,
                onSelected: editor.setCollection,
              ),
              const SizedBox(height: 18),
              PersonalNoteEditor(
                initialNote: link.link.note,
                onSave: commands.saveNote,
              ),
              const SizedBox(height: 18),
              LinkDetailsTagEditor(
                tags: link.tags,
                onAdd: editor.addTag,
                onRemove: editor.removeTag,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(24, 10, 24, 14),
          child: LinkDetailsOpenButton(onPressed: commands.open),
        ),
      ],
    );

    if (sheetMode) {
      return Material(
        key: const Key('link-details-sheet-surface'),
        color: LinkVaultThemeTokens.background(context),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: LinkVaultThemeTokens.background(context),
      body: SafeArea(bottom: false, child: content),
    );
  }
}
