// Deprecated in Flutter 3.50 in favor of package:material_ui and
// package:cupertino_ui. Kept so the package works with apps that have not
// migrated; the move comes in a major release.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/swipe_to_confirm_status.dart';
import '../swipe_to_confirm.dart';
import '../theme/swipe_to_confirm_style.dart';

/// The default thumb: a colored square or circle whose content follows the
/// status (arrow, spinner, check mark or cross).
class SwipeThumb extends StatelessWidget {
  /// Creates the default thumb.
  const SwipeThumb({
    super.key,
    required this.status,
    required this.style,
    this.icon,
    this.loadingIndicator,
    this.successIcon,
    this.failureIcon,
  });

  /// Current status; picks the content.
  final SwipeToConfirmStatus status;

  /// Resolved sizes and colors.
  final SwipeToConfirmStyle style;

  /// See [SwipeToConfirm.icon].
  final Widget? icon;

  /// See [SwipeToConfirm.loadingIndicator].
  final Widget? loadingIndicator;

  /// See [SwipeToConfirm.successIcon].
  final Widget? successIcon;

  /// See [SwipeToConfirm.failureIcon].
  final Widget? failureIcon;

  @override
  Widget build(BuildContext context) {
    // Dragging shows the same content as idle, so there is no switch
    // animation when the drag starts.
    final contentStatus = status == SwipeToConfirmStatus.dragging
        ? SwipeToConfirmStatus.idle
        : status;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: style.thumbColor,
        borderRadius: style.thumbRadius,
        boxShadow: style.cupertino ? _cupertinoShadow : null,
      ),
      alignment: Alignment.center,
      child: IconTheme.merge(
        data:
            IconThemeData(color: style.iconColor, size: style.thumbSize * 0.5),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: KeyedSubtree(
            key: ValueKey(contentStatus),
            child: _content(contentStatus),
          ),
        ),
      ),
    );
  }

  Widget _content(SwipeToConfirmStatus status) {
    final size = style.thumbSize;
    return switch (status) {
      SwipeToConfirmStatus.loading => loadingIndicator ??
          (style.cupertino
              ? CupertinoActivityIndicator(
                  color: style.iconColor,
                  radius: size * 0.2,
                )
              : SizedBox.square(
                  dimension: size * 0.42,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: style.iconColor,
                  ),
                )),
      SwipeToConfirmStatus.success =>
        successIcon ?? const Icon(Icons.check_rounded),
      SwipeToConfirmStatus.failure =>
        failureIcon ?? const Icon(Icons.close_rounded),
      // Material icons in both looks: CupertinoIcons would need the
      // cupertino_icons package in the app.
      _ => icon ??
          Icon(
            style.cupertino
                ? Icons.chevron_right_rounded
                : Icons.arrow_forward_rounded,
          ),
    };
  }
}

const _cupertinoShadow = [
  BoxShadow(
    color: Color(0x29000000),
    blurRadius: 8,
    offset: Offset(0, 3),
  ),
];
