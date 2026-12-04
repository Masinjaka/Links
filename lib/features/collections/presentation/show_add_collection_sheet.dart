import 'package:linkvault/shared/presentation/widgets/keyboard_aware_sheet.dart';
import 'package:flutter/material.dart';

import 'package:linkvault/features/collections/presentation/add_collection_page.dart';
import 'package:linkvault/shared/presentation/widgets/inset_sheet_geometry.dart';

Future<int?> showAddCollectionSheet(BuildContext context, {int? collectionId}) {
  final sheetHeight = insetSheetHeight(context);
  return showKeyboardAwareSheet<int>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .42),
    builder: (_) {
      return SizedBox(
        height: sheetHeight,
        child: AddCollectionPage(collectionId: collectionId, sheetMode: true),
      );
    },
  );
}
