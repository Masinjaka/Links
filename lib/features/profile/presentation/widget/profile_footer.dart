part of 'profile_widgets.dart';

/// Sign-out action and app version at the bottom of the profile page.
class ProfileFooter extends StatelessWidget {
  const ProfileFooter({super.key, required this.version});
  final String version;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CompactPillButton(
          label: linkVaultLocalizationsOf(context).terminateSession,
          icon: Icons.logout_rounded,
          tone: CompactPillTone.outline,
          height: 48,
          expand: true,
          onPressed: null,
        ),
        const SizedBox(height: 15),
        Center(
          child: Text(
            version,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: LinkVaultColors.secondary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
