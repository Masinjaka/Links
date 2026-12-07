import 'package:flutter/material.dart';

import 'package:linkvault/features/feed/repository/link_entities.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_editor.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_menu_action.dart';

/// What the top of the details sheet shows and does, shared by its two
/// layouts (stacked, or beside an upright video): the link, its in-place
/// editor, the label colour taken from the picture, its collection, and
/// the actions.
class LinkDetailsHeaderInfo {
  const LinkDetailsHeaderInfo({
    required this.link,
    required this.editor,
    required this.label,
    required this.onOpen,
    required this.onAction,
    required this.onOptions,
    this.collectionName,
    this.collectionId,
  });

  final LinkWithTags link;
  final LinkDetailsEditor editor;
  final Color label;
  final VoidCallback onOpen;
  final ValueChanged<LinkMenuAction> onAction;
  final VoidCallback onOptions;
  final String? collectionName;
  final int? collectionId;
}
