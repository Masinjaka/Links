import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/sheet_pull_to_dismiss.dart';

Future<T?> showKeyboardAwareSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required Color barrierColor,
  bool showHandle = true,
  Color? handleColor,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: barrierColor,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: SheetPullToDismiss(
        showHandle: showHandle,
        handleColor: handleColor,
        child: Builder(builder: builder),
      ),
    ),
  ),
);
