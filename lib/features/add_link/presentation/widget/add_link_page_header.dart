part of 'add_link_widgets.dart';

class AddLinkPageHeader extends StatelessWidget {
  const AddLinkPageHeader({super.key, this.onBack, required this.title});

  /// Shows a close button; sheets leave it out and close by dragging.
  final VoidCallback? onBack;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: LinkVaultThemeTokens.ink(context),
            fontFamily: 'Oswald',
            fontSize: 34,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (onBack != null)
          IconButton(
            onPressed: onBack,
            tooltip: linkVaultLocalizationsOf(context).close,
            icon: Icon(
              Icons.close_rounded,
              size: 24,
              color: LinkVaultThemeTokens.ink(context),
            ),
          ),
      ],
    );
  }
}
