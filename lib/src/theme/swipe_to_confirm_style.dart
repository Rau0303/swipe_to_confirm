// Deprecated in Flutter 3.50 in favor of package:material_ui and
// package:cupertino_ui. Kept so the package works with apps that have not
// migrated; the move comes in a major release.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/swipe_to_confirm_status.dart';
import '../swipe_to_confirm.dart';
import '../utils/readable_color.dart';
import 'swipe_to_confirm_theme.dart';

/// Every size and color a [SwipeToConfirm] needs for one frame.
///
/// Each value comes from the widget, then from [SwipeToConfirmTheme], then
/// from the platform default (Material, or iOS in [SwipeToConfirm.adaptive]).
@immutable
class SwipeToConfirmStyle {
  const SwipeToConfirmStyle._({
    required this.cupertino,
    required this.height,
    required this.thumbPadding,
    required this.trackRadius,
    required this.thumbRadius,
    required this.trackColor,
    required this.progressColor,
    required this.thumbColor,
    required this.iconColor,
    required this.textStyle,
    required this.shimmerColor,
    required this.focusColor,
  });

  /// Resolves the style of [widget] in [status].
  factory SwipeToConfirmStyle.resolve(
    BuildContext context, {
    required SwipeToConfirm widget,
    required SwipeToConfirmStatus status,
    required bool adaptive,
  }) {
    final theme = Theme.of(context);
    final t = SwipeToConfirmTheme.maybeOf(context);
    final cupertino = adaptive &&
        (theme.platform == TargetPlatform.iOS ||
            theme.platform == TargetPlatform.macOS);

    final height = widget.height ?? t?.height ?? 56;
    final padding = widget.thumbPadding ?? t?.thumbPadding ?? 4;
    assert(
      padding * 2 < height,
      'SwipeToConfirm: thumbPadding ($padding) leaves no room for the thumb '
      'in height $height.',
    );
    final thumbSize = height - padding * 2;
    final borderRadius = widget.borderRadius ?? t?.borderRadius;

    final custom = _CustomColors(
      thumb: widget.thumbColor ?? t?.thumbColor,
      icon: widget.iconColor ?? t?.iconColor,
      success: widget.successColor ?? t?.successColor,
      failure: widget.failureColor ?? t?.failureColor,
      progress: widget.progressColor ?? t?.progressColor,
      track: widget.trackColor ?? t?.trackColor,
      shimmer: widget.shimmerColor ?? t?.shimmerColor,
      textStyle: t?.textStyle == null
          ? widget.textStyle
          : t!.textStyle!.merge(widget.textStyle),
    );

    final colors = cupertino
        ? _cupertinoColors(context, custom, status)
        : _materialColors(theme, custom, status);

    return SwipeToConfirmStyle._(
      cupertino: cupertino,
      height: height,
      thumbPadding: padding,
      trackRadius: borderRadius ?? BorderRadius.circular(height / 2),
      thumbRadius: borderRadius ?? BorderRadius.circular(thumbSize / 2),
      trackColor: colors.track,
      progressColor: colors.progress,
      thumbColor: colors.thumb,
      iconColor: colors.icon,
      textStyle: colors.textStyle,
      shimmerColor: colors.shimmer,
      focusColor: cupertino
          ? CupertinoDynamicColor.resolve(CupertinoColors.activeBlue, context)
              .withValues(alpha: 0.6)
          : theme.colorScheme.primary,
    );
  }

  /// Whether the iOS look is used.
  final bool cupertino;

  /// Height of the track.
  final double height;

  /// Space between the track edge and the thumb.
  final double thumbPadding;

  /// Corners of the track and of the fill behind the thumb.
  final BorderRadius trackRadius;

  /// Corners of the thumb.
  final BorderRadius thumbRadius;

  /// Color of the track.
  final Color trackColor;

  /// Color of the fill that follows the thumb.
  final Color progressColor;

  /// Color of the thumb in the current status.
  final Color thumbColor;

  /// Color of the icons on the thumb in the current status.
  final Color iconColor;

  /// Style of the hint text.
  final TextStyle textStyle;

  /// Highlight color of the shimmer.
  final Color shimmerColor;

  /// Color of the keyboard focus outline.
  final Color focusColor;

  /// The thumb is a square that fits inside the track.
  double get thumbSize => height - thumbPadding * 2;
}

/// Colors set by the widget or the theme; `null` means "use the default".
class _CustomColors {
  const _CustomColors({
    required this.thumb,
    required this.icon,
    required this.success,
    required this.failure,
    required this.progress,
    required this.track,
    required this.shimmer,
    required this.textStyle,
  });

  final Color? thumb;
  final Color? icon;
  final Color? success;
  final Color? failure;
  final Color? progress;
  final Color? track;
  final Color? shimmer;
  final TextStyle? textStyle;
}

typedef _Colors = ({
  Color thumb,
  Color icon,
  Color progress,
  Color track,
  TextStyle textStyle,
  Color shimmer,
});

_Colors _materialColors(
  ThemeData theme,
  _CustomColors custom,
  SwipeToConfirmStatus status,
) {
  final scheme = theme.colorScheme;
  final baseThumb = custom.thumb ?? scheme.primary;
  return (
    thumb: switch (status) {
      SwipeToConfirmStatus.success => custom.success ?? baseThumb,
      SwipeToConfirmStatus.failure => custom.failure ?? scheme.error,
      _ => baseThumb,
    },
    icon: custom.icon ??
        (status == SwipeToConfirmStatus.failure && custom.failure == null
            ? scheme.onError
            : scheme.onPrimary),
    progress: custom.progress ?? baseThumb.withValues(alpha: 0.24),
    track: custom.track ?? scheme.surfaceContainerHighest,
    textStyle: (theme.textTheme.titleMedium ?? const TextStyle())
        .copyWith(color: scheme.onSurfaceVariant)
        .merge(custom.textStyle),
    shimmer: custom.shimmer ?? scheme.surface,
  );
}

_Colors _cupertinoColors(
  BuildContext context,
  _CustomColors custom,
  SwipeToConfirmStatus status,
) {
  Color resolve(Color color) => CupertinoDynamicColor.resolve(color, context);
  final cupertinoTheme = CupertinoTheme.of(context);
  final baseThumb = custom.thumb ?? CupertinoColors.white;
  return (
    thumb: switch (status) {
      SwipeToConfirmStatus.success =>
        custom.success ?? resolve(CupertinoColors.systemGreen),
      SwipeToConfirmStatus.failure =>
        custom.failure ?? resolve(CupertinoColors.systemRed),
      _ => baseThumb,
    },
    icon: custom.icon ??
        switch (status) {
          SwipeToConfirmStatus.success ||
          SwipeToConfirmStatus.failure =>
            CupertinoColors.white,
          // The primary color of a dark theme is light and gets lost on the
          // white thumb.
          _ => readableOn(cupertinoTheme.primaryColor, baseThumb),
        },
    progress: custom.progress ?? const Color(0x00000000),
    track: custom.track ?? resolve(CupertinoColors.tertiarySystemFill),
    textStyle: cupertinoTheme.textTheme.textStyle
        .copyWith(color: resolve(CupertinoColors.secondaryLabel), fontSize: 17)
        .merge(custom.textStyle),
    shimmer: custom.shimmer ?? resolve(CupertinoColors.label),
  );
}
