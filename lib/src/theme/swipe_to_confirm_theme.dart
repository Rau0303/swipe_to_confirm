import 'dart:ui' show lerpDouble;

// Deprecated in Flutter 3.50 in favor of package:material_ui and
// package:cupertino_ui. Kept so the package works with apps that have not
// migrated; the move comes in a major release.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../swipe_to_confirm.dart';

/// App-wide defaults for every [SwipeToConfirm] below a [Theme].
///
/// Add it to `ThemeData.extensions`:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: const [
///       SwipeToConfirmTheme(height: 64, thumbColor: Colors.teal),
///     ],
///   ),
/// )
/// ```
///
/// A value passed to the widget wins over the theme, and the theme wins over
/// the platform defaults. `null` fields keep the defaults.
@immutable
class SwipeToConfirmTheme extends ThemeExtension<SwipeToConfirmTheme> {
  /// Creates a theme for [SwipeToConfirm].
  const SwipeToConfirmTheme({
    this.textStyle,
    this.height,
    this.thumbPadding,
    this.borderRadius,
    this.trackColor,
    this.progressColor,
    this.thumbColor,
    this.iconColor,
    this.successColor,
    this.failureColor,
    this.shimmerColor,
  })  : assert(height == null || height > 0),
        assert(thumbPadding == null || thumbPadding >= 0);

  /// Default for [SwipeToConfirm.textStyle].
  final TextStyle? textStyle;

  /// Default for [SwipeToConfirm.height].
  final double? height;

  /// Default for [SwipeToConfirm.thumbPadding].
  final double? thumbPadding;

  /// Default for [SwipeToConfirm.borderRadius].
  final BorderRadius? borderRadius;

  /// Default for [SwipeToConfirm.trackColor].
  final Color? trackColor;

  /// Default for [SwipeToConfirm.progressColor].
  final Color? progressColor;

  /// Default for [SwipeToConfirm.thumbColor].
  final Color? thumbColor;

  /// Default for [SwipeToConfirm.iconColor].
  final Color? iconColor;

  /// Default for [SwipeToConfirm.successColor].
  final Color? successColor;

  /// Default for [SwipeToConfirm.failureColor].
  final Color? failureColor;

  /// Default for [SwipeToConfirm.shimmerColor].
  final Color? shimmerColor;

  /// The [SwipeToConfirmTheme] of the closest [Theme], or `null` if it has
  /// none.
  static SwipeToConfirmTheme? maybeOf(BuildContext context) =>
      Theme.of(context).extension<SwipeToConfirmTheme>();

  @override
  SwipeToConfirmTheme copyWith({
    TextStyle? textStyle,
    double? height,
    double? thumbPadding,
    BorderRadius? borderRadius,
    Color? trackColor,
    Color? progressColor,
    Color? thumbColor,
    Color? iconColor,
    Color? successColor,
    Color? failureColor,
    Color? shimmerColor,
  }) {
    return SwipeToConfirmTheme(
      textStyle: textStyle ?? this.textStyle,
      height: height ?? this.height,
      thumbPadding: thumbPadding ?? this.thumbPadding,
      borderRadius: borderRadius ?? this.borderRadius,
      trackColor: trackColor ?? this.trackColor,
      progressColor: progressColor ?? this.progressColor,
      thumbColor: thumbColor ?? this.thumbColor,
      iconColor: iconColor ?? this.iconColor,
      successColor: successColor ?? this.successColor,
      failureColor: failureColor ?? this.failureColor,
      shimmerColor: shimmerColor ?? this.shimmerColor,
    );
  }

  @override
  SwipeToConfirmTheme lerp(SwipeToConfirmTheme? other, double t) {
    if (other == null) return this;
    return SwipeToConfirmTheme(
      textStyle: TextStyle.lerp(textStyle, other.textStyle, t),
      height: lerpDouble(height, other.height, t),
      thumbPadding: lerpDouble(thumbPadding, other.thumbPadding, t),
      borderRadius: BorderRadius.lerp(borderRadius, other.borderRadius, t),
      trackColor: Color.lerp(trackColor, other.trackColor, t),
      progressColor: Color.lerp(progressColor, other.progressColor, t),
      thumbColor: Color.lerp(thumbColor, other.thumbColor, t),
      iconColor: Color.lerp(iconColor, other.iconColor, t),
      successColor: Color.lerp(successColor, other.successColor, t),
      failureColor: Color.lerp(failureColor, other.failureColor, t),
      shimmerColor: Color.lerp(shimmerColor, other.shimmerColor, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SwipeToConfirmTheme &&
      other.textStyle == textStyle &&
      other.height == height &&
      other.thumbPadding == thumbPadding &&
      other.borderRadius == borderRadius &&
      other.trackColor == trackColor &&
      other.progressColor == progressColor &&
      other.thumbColor == thumbColor &&
      other.iconColor == iconColor &&
      other.successColor == successColor &&
      other.failureColor == failureColor &&
      other.shimmerColor == shimmerColor;

  @override
  int get hashCode => Object.hash(
        textStyle,
        height,
        thumbPadding,
        borderRadius,
        trackColor,
        progressColor,
        thumbColor,
        iconColor,
        successColor,
        failureColor,
        shimmerColor,
      );
}
