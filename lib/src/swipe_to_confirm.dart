import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;
// Deprecated in Flutter 3.50 in favor of package:material_ui and
// package:cupertino_ui. Kept so the package works with apps that have not
// migrated; the move comes in a major release.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/callbacks.dart';
import 'models/swipe_to_confirm_status.dart';
import 'theme/swipe_to_confirm_style.dart';
import 'theme/swipe_to_confirm_theme.dart';
import 'widgets/focus_ring.dart';
import 'widgets/swipe_label.dart';
import 'widgets/swipe_thumb.dart';

// The controller calls private methods of the State, so the three of them
// share one library through `part`.
part 'controller/swipe_to_confirm_controller.dart';
part 'swipe_to_confirm_state.dart';

/// A "swipe to confirm" button: the user drags a thumb along a track to
/// confirm an action.
///
/// Use it for actions that should not happen by an accidental tap, such as
/// payments, deletions or sending an order.
///
/// ```dart
/// SwipeToConfirm(
///   text: 'Swipe to pay',
///   onConfirm: () async {
///     await api.pay(); // a thrown error shows the failure state
///   },
///   onError: (error, stack) => showSnackBar('$error'),
/// )
/// ```
///
/// Screen reader users can activate it with a double tap, because a swipe
/// gesture is hard to perform with assistive technology.
class SwipeToConfirm extends StatefulWidget {
  /// Creates a swipe to confirm button.
  const SwipeToConfirm({
    super.key,
    required this.text,
    required this.onConfirm,
    this.onError,
    this.textStyle,
    this.height,
    this.thumbPadding,
    this.threshold = 0.85,
    this.borderRadius,
    this.trackColor,
    this.progressColor,
    this.thumbColor,
    this.iconColor,
    this.successColor,
    this.failureColor,
    this.icon,
    this.loadingIndicator,
    this.successIcon,
    this.failureIcon,
    this.thumbBuilder,
    this.shimmer = false,
    this.shimmerColor,
    this.enableHaptics = true,
    this.resetAfterSuccess,
    this.failureDuration = const Duration(milliseconds: 900),
    this.resetDuration = const Duration(milliseconds: 300),
    this.controller,
    this.onStatusChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.tapHint = true,
  })  : _adaptive = false,
        assert(height == null || height > 0),
        assert(thumbPadding == null || thumbPadding >= 0),
        assert(threshold > 0 && threshold <= 1);

  /// Creates a swipe to confirm button that looks native on each platform.
  ///
  /// On iOS and macOS it uses an iOS style: a white round thumb with a shadow
  /// on a translucent track, no fill behind the thumb, a
  /// [CupertinoActivityIndicator] and iOS system colors. On other platforms
  /// it looks like the default [SwipeToConfirm].
  ///
  /// The platform comes from `ThemeData.platform`. Every color, icon and
  /// style you pass still overrides the platform default.
  const SwipeToConfirm.adaptive({
    super.key,
    required this.text,
    required this.onConfirm,
    this.onError,
    this.textStyle,
    this.height,
    this.thumbPadding,
    this.threshold = 0.85,
    this.borderRadius,
    this.trackColor,
    this.progressColor,
    this.thumbColor,
    this.iconColor,
    this.successColor,
    this.failureColor,
    this.icon,
    this.loadingIndicator,
    this.successIcon,
    this.failureIcon,
    this.thumbBuilder,
    this.shimmer = false,
    this.shimmerColor,
    this.enableHaptics = true,
    this.resetAfterSuccess,
    this.failureDuration = const Duration(milliseconds: 900),
    this.resetDuration = const Duration(milliseconds: 300),
    this.controller,
    this.onStatusChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.tapHint = true,
  })  : _adaptive = true,
        assert(height == null || height > 0),
        assert(thumbPadding == null || thumbPadding >= 0),
        assert(threshold > 0 && threshold <= 1);

  /// The hint shown on the track, for example "Swipe to pay".
  final String text;

  /// Called when the thumb is swiped past [threshold] and released.
  ///
  /// If `null`, the widget is disabled.
  final SwipeToConfirmCallback? onConfirm;

  /// Called when [onConfirm] throws. If `null`, the error is reported to
  /// [FlutterError.reportError].
  final SwipeToConfirmErrorCallback? onError;

  /// Style of [text]. Merged over `TextTheme.titleMedium`, or over the
  /// Cupertino text style in the iOS look of [SwipeToConfirm.adaptive].
  final TextStyle? textStyle;

  /// Height of the track. The thumb is a square that fits inside it.
  /// Defaults to [SwipeToConfirmTheme.height], then to `56`.
  final double? height;

  /// Space between the track edge and the thumb. Defaults to
  /// [SwipeToConfirmTheme.thumbPadding], then to `4`.
  final double? thumbPadding;

  /// How far (from `0.0` to `1.0`) the thumb must travel to confirm.
  final double threshold;

  /// Corner radius of the track and the thumb. Defaults to fully rounded.
  final BorderRadius? borderRadius;

  /// Color of the track. Defaults to `ColorScheme.surfaceContainerHighest`.
  final Color? trackColor;

  /// Color of the fill that follows the thumb. Defaults to [thumbColor]
  /// with reduced opacity.
  final Color? progressColor;

  /// Color of the thumb. Defaults to `ColorScheme.primary`.
  final Color? thumbColor;

  /// Color of the icons on the thumb. Defaults to `ColorScheme.onPrimary`.
  final Color? iconColor;

  /// Color of the thumb in [SwipeToConfirmStatus.success]. Defaults to
  /// [thumbColor].
  final Color? successColor;

  /// Color of the thumb in [SwipeToConfirmStatus.failure]. Defaults to
  /// `ColorScheme.error`.
  final Color? failureColor;

  /// Icon on the thumb while idle or dragging. Defaults to an arrow that
  /// follows the text direction.
  final Widget? icon;

  /// Shown on the thumb while [onConfirm] runs. Defaults to a small
  /// [CircularProgressIndicator].
  final Widget? loadingIndicator;

  /// Shown on the thumb after a success. Defaults to a check mark.
  final Widget? successIcon;

  /// Shown on the thumb after a failure. Defaults to a cross.
  final Widget? failureIcon;

  /// Replaces the whole default thumb. When set, [thumbColor], [icon],
  /// [loadingIndicator], [successIcon] and [failureIcon] are ignored.
  final SwipeToConfirmThumbBuilder? thumbBuilder;

  /// Whether a light runs over [text] while idle, to hint at the gesture.
  ///
  /// Off by default: the endless animation would keep
  /// `WidgetTester.pumpAndSettle` from settling in your widget tests.
  final bool shimmer;

  /// Highlight color of the [shimmer].
  final Color? shimmerColor;

  /// Whether to play haptic feedback at the threshold and on the result.
  final bool enableHaptics;

  /// If set, the widget goes back to idle this long after a success.
  /// If `null`, it stays in the success state until
  /// [SwipeToConfirmController.reset] is called.
  final Duration? resetAfterSuccess;

  /// How long the failure state is shown before the thumb goes back.
  final Duration failureDuration;

  /// Duration of the animation that brings the thumb back to the start.
  final Duration resetDuration;

  /// Optional controller to read the status and reset the widget.
  final SwipeToConfirmController? controller;

  /// Called every time the status changes.
  final ValueChanged<SwipeToConfirmStatus>? onStatusChanged;

  /// Label for screen readers. Defaults to [text].
  final String? semanticLabel;

  /// Focus node for keyboard use. When focused, Enter or Space confirms.
  final FocusNode? focusNode;

  /// Whether the button takes the focus when it is first shown.
  final bool autofocus;

  /// Whether a tap nudges the thumb forward and back, to show that the
  /// button needs a swipe. A tap never confirms.
  final bool tapHint;

  /// Whether the look follows the platform, see [SwipeToConfirm.adaptive].
  final bool _adaptive;

  @override
  State<SwipeToConfirm> createState() => _SwipeToConfirmState();
}
