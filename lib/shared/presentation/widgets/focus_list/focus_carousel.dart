import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/dominant_color_cache.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_backdrop.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_layout.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

/// Builds one item from where it currently is in the carousel.
typedef FocusCarouselItemBuilder =
    Widget Function(BuildContext context, int index, FocusItemState state);

/// Vertical list with the focused item expanded in the middle, built on
/// Flutter's [CarouselView.weightedBuilder]: native scroll physics, snapping
/// and lazy building, with each item sized by the slot it passes through.
/// The focused item's picture colour shades the list edges and reflects on
/// its two neighbours.
class FocusCarousel extends StatefulWidget {
  const FocusCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.imageUrlOf,
  });

  final int itemCount;
  final FocusCarouselItemBuilder itemBuilder;

  /// Picture whose dominant colour represents an item, if any.
  final String? Function(int index)? imageUrlOf;

  @override
  State<FocusCarousel> createState() => _FocusCarouselState();
}

class _FocusCarouselState extends State<FocusCarousel> {
  /// Space between neighbouring cards.
  static const _gap = 8.0;

  final _controller = CarouselController();
  final _colorsResolved = ValueNotifier(0);
  final _requested = <String>{};
  late final _changes = Listenable.merge([_controller, _colorsResolved]);
  FocusCarouselLayout? _layout;

  @override
  void dispose() {
    _controller.dispose();
    _colorsResolved.dispose();
    super.dispose();
  }

  void _focus(int index) {
    final instant = MediaQuery.disableAnimationsOf(context);
    _controller.animateToItem(
      index,
      duration: instant ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  /// Index in the centred slot, fractional while scrolling. The carousel
  /// moves one item per first-slot extent.
  double get _position {
    final first = _layout?.weights.firstOrNull ?? 0;
    if (!_controller.hasClients || first <= 0) return 0;
    return _controller.offset / first;
  }

  Color? _colorOf(int index) {
    if (index < 0 || index >= widget.itemCount) return null;
    final url = widget.imageUrlOf?.call(index)?.trim();
    if (url == null || url.isEmpty) return null;
    if (!DominantColorCache.has(url) && _requested.add(url)) {
      DominantColorCache.resolve(url).then((_) {
        if (mounted) _colorsResolved.value++;
      });
    }
    return DominantColorCache.peek(url);
  }

  FocusItemState _stateOf(int index, double extent, FocusCarouselLayout at) {
    // Positive: the focused item is below this one.
    final distance = _position - index;
    final near = distance.abs() < 2 && distance != 0;
    final reflection = near ? 1 - (distance.abs() - 1).abs() : 0.0;
    final focus = at.focusOf(extent);
    return FocusItemState(
      focus: focus,
      shrink: at.shrinkOf(extent),
      onFocus: () => _focus(index),
      accent: focus > 0 ? _colorOf(index) : null,
      reflection: reflection,
      reflectionColor: reflection > 0
          ? _colorOf(distance > 0 ? index + 1 : index - 1)
          : null,
      reflectionFromBelow: distance > 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final obscured = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _layout = FocusCarouselLayout(
          height: constraints.maxHeight,
          obscuredBottom: obscured,
        );
        final carousel = CarouselView.weightedBuilder(
          controller: _controller,
          scrollDirection: Axis.vertical,
          itemSnapping: true,
          enableSplash: false,
          consumeMaxWeight: true,
          flexWeights: layout.weights,
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: const RoundedRectangleBorder(),
          itemClipBehavior: Clip.none,
          itemCount: widget.itemCount,
          // With an itemBuilder the carousel doesn't apply its own item
          // padding, so the gap between cards is added here.
          itemBuilder: (context, index) => LayoutBuilder(
            builder: (context, item) {
              final extent = item.maxHeight;
              return Padding(
                padding: EdgeInsets.symmetric(
                  vertical: math.min(_gap / 2, extent / 4),
                ),
                child: ListenableBuilder(
                  listenable: _changes,
                  builder: (context, _) => widget.itemBuilder(
                    context,
                    index,
                    _stateOf(index, extent, layout),
                  ),
                ),
              );
            },
          ),
        );
        return ListenableBuilder(
          listenable: _changes,
          builder: (context, child) => FocusCarouselBackdrop(
            color: _colorOf(_position.round()),
            obscuredBottom: obscured,
            child: child!,
          ),
          child: carousel,
        );
      },
    );
  }
}
