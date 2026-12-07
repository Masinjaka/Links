import 'package:flutter/material.dart';

import 'package:linkvault/features/cloud_sync/service/cloud_sync_controller.dart';
import 'package:linkvault/shared/presentation/widgets/app_toaster.dart';

/// Shows each new [CloudSyncController.error] as a friendly toast while
/// [child] is on screen (the sign-in flow, where every call is a tap).
class CloudErrorToastListener extends StatefulWidget {
  const CloudErrorToastListener({
    super.key,
    required this.controller,
    required this.child,
  });

  final CloudSyncController? controller;
  final Widget child;

  @override
  State<CloudErrorToastListener> createState() =>
      _CloudErrorToastListenerState();
}

class _CloudErrorToastListenerState extends State<CloudErrorToastListener> {
  Object? _shown;

  @override
  void initState() {
    super.initState();
    _shown = widget.controller?.error;
    widget.controller?.addListener(_onChange);
  }

  @override
  void didUpdateWidget(CloudErrorToastListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller?.removeListener(_onChange);
    widget.controller?.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    final error = widget.controller?.error;
    if (error == null || identical(error, _shown) || !mounted) return;
    _shown = error;
    showErrorToast(context, error);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
