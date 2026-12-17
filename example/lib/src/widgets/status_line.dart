// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// A line of fixed height under a button that cross-fades its message, so
/// the layout does not jump when the status changes.
class StatusLine extends StatelessWidget {
  const StatusLine({
    super.key,
    required this.listenable,
    required this.builder,
    this.height = 52,
  });

  final Listenable listenable;
  final StatusMessage Function(BuildContext context) builder;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListenableBuilder(
        listenable: listenable,
        builder: (context, _) {
          final message = builder(context);
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(key: ValueKey(message.text), child: message),
          );
        },
      ),
    );
  }
}

/// An optional icon, a message and an optional action, centered.
class StatusMessage extends StatelessWidget {
  const StatusMessage({
    super.key,
    required this.text,
    required this.color,
    this.icon,
    this.action,
  });

  final String text;
  final Color color;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: color),
            textAlign: TextAlign.center,
          ),
        ),
        if (action != null) ...[const SizedBox(width: 4), action!],
      ],
    );
  }
}
