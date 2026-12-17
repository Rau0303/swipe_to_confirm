// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// The panel at the bottom of a scene that holds the main action. It has the
/// color of the navigation bar under it, so the two read as one surface.
class ActionDock extends StatelessWidget {
  const ActionDock({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: child,
      ),
    );
  }
}
