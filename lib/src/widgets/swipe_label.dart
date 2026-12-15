import 'package:flutter/widgets.dart';

import '../utils/sliding_gradient_transform.dart';

/// The hint text on the track, with an optional shimmer.
class SwipeLabel extends StatelessWidget {
  /// Creates the hint text.
  const SwipeLabel({
    super.key,
    required this.text,
    required this.style,
    required this.shimmer,
    required this.shimmerColor,
  });

  /// The hint, for example "Swipe to pay".
  final String text;

  /// Resolved style of [text].
  final TextStyle style;

  /// Drives the shimmer from 0 to 1. `null` turns the shimmer off.
  final Animation<double>? shimmer;

  /// Highlight color of the shimmer.
  final Color shimmerColor;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
    );
    final animation = shimmer;
    if (animation == null) return label;

    final base = style.color ?? shimmerColor.withValues(alpha: 0.5);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: [base, shimmerColor, base],
          stops: const [0.35, 0.5, 0.65],
          transform: SlidingGradientTransform(animation.value, isRtl: isRtl),
        ).createShader(bounds),
        child: child,
      ),
      child: label,
    );
  }
}
