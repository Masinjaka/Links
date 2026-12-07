import 'package:flutter/material.dart';

import 'package:linkvault/core/text/stored_text.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_favorite_button.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_subline.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_title_field.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';

/// Under the picture or video, like a player's now-playing line: the title
/// (edited in place) with the favourite heart beside it, and the domain ·
/// collection · age line under the title.
class LinkDetailsTitleRow extends StatelessWidget {
  const LinkDetailsTitleRow({super.key, required this.info});

  final LinkDetailsHeaderInfo info;

  @override
  Widget build(BuildContext context) {
    final item = info.link.link;
    return Padding(
      // The heart's own padding takes the last 10 of the sheet's 24.
      padding: const EdgeInsets.fromLTRB(24, 12, 14, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinkDetailsTitleField(
                  title: item.title.cleanLine,
                  onSave: info.editor.saveTitle,
                ),
                LinkDetailsSubline(info: info),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -2),
            child: LinkDetailsFavoriteButton(
              active: item.isFavourite,
              onPressed: () => info.onAction(LinkMenuAction.favourite),
            ),
          ),
        ],
      ),
    );
  }
}
