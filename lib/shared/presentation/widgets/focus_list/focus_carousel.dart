import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:linkvault/shared/presentation/widgets/focus_list/dominant_color_cache.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_backdrop.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_item.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_layout.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_scroll.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_stepper.dart';
import 'package:linkvault/shared/presentation/widgets/focus_list/focus_item_state.dart';

export 'package:linkvault/shared/presentation/widgets/focus_list/focus_carousel_item.dart'
    show FocusCarouselItemBuilder;

/// Vertical list with the focused item expanded in the middle, built on
/// Flutter's [CarouselView.weightedBuilder]: lazy building, with each item
/// sized by the slot it passes through. A swipe steps exactly one item
/// ([FocusCarouselStepper]), like a page view.
/// The focused item's picture colour shades the list edges and reflects on
/// its two neighbours. Items are built once ([FocusCarouselItem]); while
/// the list moves only their shells follow the scroll.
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

  final _scroll = FocusCarouselScroll();
  final _colorsResolved = ValueNotifier(0);
  final _requested = <String>{};
  late final _changes = Listenable.merge([_scroll.ticks, _colorsResolved]);

  /// Colour of the focused item: the backdrop only rebuilds when it changes,
  /// not on every scroll frame.
  late final _focusColor = ValueNotifier<Color?>(_colorOf(0));

  @override
  void initState() {
    super.initState();
    _changes.addListener(_syncFocusColor);
  }

  @override
  void didUpdateWidget(FocusCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncFocusColor();
  }

  @override
  void dispose() {
    _changes.removeListener(_syncFocusColor);
    _scroll.dispose();
    _colorsResolved.dispose();
    _focusColor.dispose();
    super.dispose();
  }

  void _syncFocusColor() {
    _focusColor.value = _colorOf(_scroll.position.round());
  }

  void _rebuild() {
    if (mounted) setState(() {});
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
    // Negative: this item is below the focused one. Only the item right
    // under the focused card takes on its colour.
    final distance = _scroll.position - index;
    final below = distance < 0 && distance > -2;
    final reflection = below ? 1 - (distance.abs() - 1).abs() : 0.0;
    final focus = at.focusOf(extent);
    return FocusItemState(
      focus: focus,
      shrink: at.shrinkOf(extent),
      onFocus: () => _scroll.focus(
        index,
        instant: MediaQuery.disableAnimationsOf(context),
      ),
      accent: focus > 0 ? _colorOf(index) : null,
      reflection: reflection,
      reflectionColor: reflection > 0 ? _colorOf(index - 1) : null,
      near: distance.abs() < 1.5,
    );
  }

  @override
  Widget build(BuildContext context) {
    final obscured = MediaQuery.paddingOf(context).bottom;
    final itemScrolling = ScrollConfiguration.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = FocusCarouselLayout(
          height: constraints.maxHeight,
          obscuredBottom: obscured,
        );
        final carousel = CarouselView.weightedBuilder(
          controller: _scroll.controller,
          scrollDirection: Axis.vertical,
          // The stepper drives the scrolling; the carousel neither drags
          // nor flings by itself.
          itemSnapping: false,
          enableSplash: false,
          consumeMaxWeight: true,
          flexWeights: _scroll.weightsOf(layout, _rebuild),
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: const RoundedRectangleBorder(),
          itemClipBehavior: Clip.none,
          itemCount: widget.itemCount,
          // With an itemBuilder the carousel doesn't apply its own item
          // padding, so the gap between cards is added here.
          itemBuilder: (context, index) => ScrollConfiguration(
            // Items scroll as usual inside (the stepper only turns off
            // the carousel's own dragging).
            behavior: itemScrolling,
            child: LayoutBuilder(
              builder: (context, item) {
                final extent = item.maxHeight;
                return Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: math.min(_gap / 2, extent / 4),
                  ),
                  // Scrolling changes every item's extent, which rebuilds
                  // this; only a newly known picture colour needs a nudge.
                  child: ListenableBuilder(
                    listenable: _colorsResolved,
                    builder: (context, _) => FocusCarouselItem(
                      index: index,
                      state: _stateOf(index, extent, layout),
                      builder: widget.itemBuilder,
                    ),
                  ),
                );
              },
            ),
          ),
        );
        return ValueListenableBuilder<Color?>(
          valueListenable: _focusColor,
          builder: (context, color, child) => FocusCarouselBackdrop(
            color: color,
            obscuredBottom: obscured,
            child: child!,
          ),
          child: FocusCarouselStepper(
            scroll: _scroll,
            itemCount: widget.itemCount,
            child: carousel,
          ),
        );
      },
    );
  }
}
