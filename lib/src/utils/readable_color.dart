import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Returns [color], made darker or lighter until it reads on [background]
/// with a contrast ratio of at least 3:1.
Color readableOn(Color color, Color background) {
  final bgLuminance = background.computeLuminance();
  double contrast(Color c) {
    final l = c.computeLuminance();
    return (math.max(l, bgLuminance) + 0.05) /
        (math.min(l, bgLuminance) + 0.05);
  }

  if (contrast(color) >= 3) return color;
  final darken = bgLuminance > 0.5;
  var hsl = HSLColor.fromColor(color);
  for (var i = 0; i < 20 && contrast(hsl.toColor()) < 3; i++) {
    final lightness = hsl.lightness + (darken ? -0.05 : 0.05);
    hsl = hsl.withLightness(lightness.clamp(0.0, 1.0));
  }
  return hsl.toColor().withValues(alpha: color.a);
}
