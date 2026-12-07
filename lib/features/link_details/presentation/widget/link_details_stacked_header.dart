import 'package:flutter/material.dart';

import 'package:linkvault/features/link_details/presentation/widget/link_details_action_chips.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_header_info.dart';
import 'package:linkvault/features/link_details/presentation/widget/link_details_title_row.dart';

/// The details sheet's top for wide videos, pictures and pages without
/// either: [media] across the sheet, then the title row and the row of
/// actions.
class LinkDetailsStackedHeader extends StatelessWidget {
  const LinkDetailsStackedHeader({
    super.key,
    required this.media,
    required this.info,
  });

  final Widget media;
  final LinkDetailsHeaderInfo info;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        media,
        LinkDetailsTitleRow(info: info),
        const SizedBox(height: 12),
        LinkDetailsActionChips(info: info),
      ],
    );
  }
}
