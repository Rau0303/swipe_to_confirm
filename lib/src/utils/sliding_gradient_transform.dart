import 'package:flutter/widgets.dart';

/// Slides a gradient across its bounds: `percent` 0 puts it fully before the
/// start, 1 fully after the end. Used by the shimmer.
class SlidingGradientTransform extends GradientTransform {
  /// Creates the transform for the shimmer position [percent].
  const SlidingGradientTransform(this.percent, {required this.isRtl});

  /// Position of the shimmer, from `0.0` to `1.0`.
  final double percent;

  /// Whether the shimmer runs from right to left.
  final bool isRtl;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final dx = bounds.width * (percent * 2 - 1);
    return Matrix4.translationValues(isRtl ? -dx : dx, 0, 0);
  }
}
