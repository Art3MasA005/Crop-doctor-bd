import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [body] at the top and [footer] pinned to the bottom of at least
/// [minHeight]; when the body is too tall, the footer follows it [gap] below.
///
/// This is CSS `margin-top: auto` on the auth footer. SliverFillRemaining
/// and IntrinsicHeight both size from intrinsic heights, which overstate a
/// TextField's height and opened a gap above the footer, so this lays the
/// two children out with their real sizes instead.
class BottomPinnedLayout extends MultiChildRenderObjectWidget {
  BottomPinnedLayout({
    super.key,
    required Widget body,
    required Widget footer,
    required this.minHeight,
    required this.gap,
  }) : super(children: [body, footer]);

  final double minHeight;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderBottomPinned(minHeight, gap);

  @override
  void updateRenderObject(BuildContext context, RenderBottomPinned renderObject) => renderObject
    ..minHeight = minHeight
    ..gap = gap;
}

class PinnedParentData extends ContainerBoxParentData<RenderBox> {}

class RenderBottomPinned extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, PinnedParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, PinnedParentData> {
  RenderBottomPinned(this._minHeight, this._gap);

  double _minHeight;
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! PinnedParentData) child.parentData = PinnedParentData();
  }

  @override
  void performLayout() {
    final body = firstChild!;
    final footer = childAfter(body)!;
    final childConstraints = BoxConstraints(maxWidth: constraints.maxWidth, minWidth: constraints.maxWidth);
    body.layout(childConstraints, parentUsesSize: true);
    footer.layout(childConstraints, parentUsesSize: true);
    final natural = body.size.height + _gap + footer.size.height;
    final height = constraints.constrainHeight(math.max(_minHeight, natural));
    size = Size(constraints.maxWidth, height);
    (body.parentData! as PinnedParentData).offset = Offset.zero;
    (footer.parentData! as PinnedParentData).offset = Offset(0, height - footer.size.height);
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
