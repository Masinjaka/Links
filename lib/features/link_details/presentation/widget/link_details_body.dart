part of 'link_details_widgets.dart';

/// The saved page at a glance: [LinkDetailsHeader] (picture or playing
/// video, title and actions, Open link first) and [LinkDetailsArticle]
/// under it, scrolling together on the plain sheet surface.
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
        final info = LinkDetailsHeaderInfo(
          link: link,
          editor: editor,
          label: WashTint.label(context, wash),
          collectionName: collectionName,
          collectionId: currentCollectionId,
          onOpen: commands.open,
          onAction: commands.handleMenuAction,
          onOptions: () => showLinkOptionsSheet(
            context: context,
            link: link.link,
            onSelected: commands.handleMenuAction,
          ),
        );
        final content = ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            LinkDetailsHeader(
              info: info,
              onBack: sheetMode ? null : commands.navigateBack,
            ),
            LinkDetailsArticle(
              link: link,
              editor: editor,
              wash: wash,
              onSaveNote: commands.saveNote,
            ),
          ],
        );
        if (sheetMode) {
          return SpotlightSurface(
            key: const Key('link-details-sheet-surface'),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: content,
          );
        }
        return Scaffold(
          backgroundColor: LinkVaultThemeTokens.background(context),
          body: SpotlightSurface(child: content),
        );
      },
    );
  }
}
