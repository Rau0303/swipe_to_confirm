import '../swipe_to_confirm.dart';

/// The current state of a [SwipeToConfirm].
enum SwipeToConfirmStatus {
  /// Waiting for the user to start dragging the thumb.
  idle,

  /// The user is dragging the thumb.
  dragging,

  /// The thumb passed the threshold and [SwipeToConfirm.onConfirm] is running.
  loading,

  /// [SwipeToConfirm.onConfirm] completed successfully.
  success,

  /// [SwipeToConfirm.onConfirm] threw an error.
  failure,
}
