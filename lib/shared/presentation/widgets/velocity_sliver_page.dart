import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';

class VelocitySliverPage extends StatelessWidget {
  const VelocitySliverPage({
    super.key,
    required this.slivers,
    this.overlay,
    this.physics,
  });

  final List<Widget> slivers;
  final Widget? overlay;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkVaultThemeTokens.background(context),
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: CustomScrollView(physics: physics, slivers: slivers),
            ),
          ),
          ?overlay,
        ],
      ),
    );
  }
}
