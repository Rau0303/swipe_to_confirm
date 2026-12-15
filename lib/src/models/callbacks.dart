import 'dart:async';

import 'package:flutter/widgets.dart';

import '../swipe_to_confirm.dart';
import 'swipe_to_confirm_status.dart';

/// Called when the user swipes the thumb past the threshold.
///
/// A returned [Future] keeps the widget in [SwipeToConfirmStatus.loading]
/// until it completes. Throw (or complete the future with an error) to show
/// [SwipeToConfirmStatus.failure]; anything else counts as a success.
typedef SwipeToConfirmCallback = FutureOr<void> Function();

/// Called with the error thrown by [SwipeToConfirm.onConfirm].
typedef SwipeToConfirmErrorCallback = void Function(
  Object error,
  StackTrace stackTrace,
);

/// Builds a custom thumb for [SwipeToConfirm].
///
/// [progress] goes from `0.0` (start of the track) to `1.0` (end of the track).
typedef SwipeToConfirmThumbBuilder = Widget Function(
  BuildContext context,
  SwipeToConfirmStatus status,
  double progress,
);
