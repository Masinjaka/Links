import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows its [child] [scale] times its size, and takes that room in the
/// layout too: the child is laid out in the room divided by [scale] and only
/// its painting is scaled. A title that grows and shrinks with the scroll
/// keeps the same glyphs and line breaks on every frame and scales smoothly,
/// instead of being laid out again (and jumping) at each new font size.
class FocusCardTitleScale extends SingleChildRenderObjectWidget {
  const FocusCardTitleScale({super.key, required this.scale, super.child})
    : assert(scale > 0);

  final double scale;

  @override
  RenderFocusCardTitleScale createRenderObject(BuildContext context) =>
      RenderFocusCardTitleScale(scale);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderFocusCardTitleScale renderObject,
  ) {
    renderObject.scale = scale;
  }
}

class RenderFocusCardTitleScale extends RenderProxyBox {
  RenderFocusCardTitleScale(this._scale);

  double _scale;
  double get scale => _scale;
  set scale(double value) {
    if (value == _scale) return;
    _scale = value;
    markNeedsLayout();
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints / _scale, parentUsesSize: true);
    size = constraints.constrain(child.size * _scale);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      child.getDryLayout(constraints / _scale) * _scale,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(height / _scale) ?? 0) * _scale;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height / _scale) ?? 0) * _scale;

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(width / _scale) ?? 0) * _scale;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(width / _scale) ?? 0) * _scale;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = child?.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance * _scale;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    // A canvas transform, not a layer, for content that does not composite.
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer is TransformLayer ? layer as TransformLayer? : null,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}
