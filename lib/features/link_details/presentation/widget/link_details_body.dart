part of 'link_details_widgets.dart';

/// The saved page at a glance: [LinkDetailsHero] (picture or playing
/// video), [LinkDetailsArticle] under it, and Open link pinned at the
/// bottom, all over a wash of the picture's colour.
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

    return DominantColorBuilder(
      url: linkPreviewImageUrl(link),
      builder: (context, wash) {
        final content = Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.zero,
                children: [
                  LinkDetailsHero(
                    link: link,
                    onOpenExternally: commands.open,
                    onBack: sheetMode ? null : commands.navigateBack,
                  ),
                  LinkDetailsArticle(
                    link: link,
                    editor: editor,
                    wash: wash,
                    collectionName: collectionName,
                    collectionId: currentCollectionId,
                    onAction: commands.handleMenuAction,
                    onOptions: () => showLinkOptionsSheet(
                      context: context,
                      link: link.link,
                      onSelected: commands.handleMenuAction,
                    ),
                    onSaveNote: commands.saveNote,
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
          return SpotlightSurface(
            key: const Key('link-details-sheet-surface'),
            wash: wash,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: content,
          );
        }
        return Scaffold(
          backgroundColor: LinkVaultThemeTokens.background(context),
          body: SpotlightSurface(wash: wash, child: content),
        );
      },
    );
  }
}
