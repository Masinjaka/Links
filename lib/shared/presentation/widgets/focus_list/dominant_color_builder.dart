import 'package:flutter/widgets.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/dominant_color_cache.dart';

/// Builds with the dominant colour of the picture at [url]: null without a
/// picture or when it has no real colour. Switching pictures keeps the
/// previous colour until the new one is known, so washes ease across. The
/// colour comes from the focus lists' shared cache (one tiny decode per
/// address).
class DominantColorBuilder extends StatefulWidget {
  const DominantColorBuilder({
    super.key,
    required this.url,
    required this.builder,
  });

  final String? url;
  final Widget Function(BuildContext context, Color? color) builder;

  @override
  State<DominantColorBuilder> createState() => _DominantColorBuilderState();
}

class _DominantColorBuilderState extends State<DominantColorBuilder> {
  Color? _color;

  String? get _url {
    final url = widget.url?.trim();
    return url == null || url.isEmpty ? null : url;
  }

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(DominantColorBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _resolve();
  }

  void _resolve() {
    final url = _url;
    if (url == null) {
      _color = null;
      return;
    }
    if (DominantColorCache.has(url)) {
      _color = DominantColorCache.peek(url);
      return;
    }
    DominantColorCache.resolve(url).then((color) {
      if (mounted && _url == url) setState(() => _color = color);
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _color);
}
