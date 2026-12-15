import 'package:flutter/widgets.dart';

const double _gap = 3;

/// The keyboard focus outline around the track. Must be a child of a
/// [Stack] that does not clip, because it draws outside the track.
class FocusRing extends StatelessWidget {
  /// Creates the outline for a track with corners [radius].
  const FocusRing({super.key, required this.radius, required this.color});

  /// Corner radius of the track.
  final BorderRadius radius;

  /// Color of the outline.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: -_gap,
      top: -_gap,
      right: -_gap,
      bottom: -_gap,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 2),
            borderRadius:
                radius + const BorderRadius.all(Radius.circular(_gap)),
          ),
        ),
      ),
    );
  }
}
