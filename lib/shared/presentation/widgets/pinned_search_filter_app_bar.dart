import 'package:flutter/material.dart';

import 'package:linkvault/app/linkvault_theme.dart';
import 'package:linkvault/shared/presentation/widgets/glass_surface.dart';
import 'package:linkvault/shared/presentation/widgets/search_header_row.dart';

class PinnedSearchFilterAppBar extends StatelessWidget {
  const PinnedSearchFilterAppBar({
    super.key,
    required this.title,
    required this.search,
    required this.filters,
    this.searchActive = false,
    this.selection,
    this.action,
  });

  static const double controlsHeight = 130;

  /// Page title, sharing its row with the round [search] button and
  /// [action]; the search pushes it out of the row while open.
  final Widget title;
  final SearchFieldBuilder search;
  final bool searchActive;

  /// Selection controls shown beside the title instead of search and
  /// [action].
  final Widget? selection;
  final Widget filters;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final glass = constraints.scrollOffset > .5;
        final background = LinkVaultThemeTokens.background(context);
        return SliverAppBar(
          pinned: true,
          primary: false,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          toolbarHeight: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(controlsHeight),
            child: GlassSurface(
              enabled: glass,
              borderRadius: BorderRadius.zero,
              color: background,
              glassColor: background.withValues(alpha: .72),
              height: controlsHeight,
              backdropKey: const Key('pinned-header-backdrop'),
              surfaceKey: const Key('pinned-header-surface'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(36, 24, 36, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SearchHeaderRow(
                      title: title,
                      search: search,
                      searchActive: searchActive,
                      replacement: selection,
                      action: action,
                    ),
                    const SizedBox(height: 18),
                    filters,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
