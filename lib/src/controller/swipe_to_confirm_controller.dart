part of '../swipe_to_confirm.dart';

/// Lets you read the state of a [SwipeToConfirm] and control it from outside.
///
/// ```dart
/// final controller = SwipeToConfirmController();
///
/// SwipeToConfirm(controller: controller, ...);
///
/// // Later, for example after the user closes a result dialog:
/// controller.reset();
/// ```
class SwipeToConfirmController extends ChangeNotifier {
  SwipeToConfirmStatus _status = SwipeToConfirmStatus.idle;
  _SwipeToConfirmState? _state;

  /// The current status of the attached widget.
  SwipeToConfirmStatus get status => _status;

  /// Whether the controller is attached to a [SwipeToConfirm].
  bool get isAttached => _state != null;

  /// Moves the thumb back to the start and sets the status to
  /// [SwipeToConfirmStatus.idle].
  ///
  /// Any pending [SwipeToConfirm.onConfirm] result is ignored.
  void reset() => _state?._reset();

  /// Runs the confirm flow as if the user had swiped the thumb to the end.
  ///
  /// Does nothing if the widget is disabled or already confirming.
  Future<void> confirm() async => _state?._runConfirm();

  void _attach(_SwipeToConfirmState state) {
    assert(
      _state == null || _state == state,
      'A SwipeToConfirmController can only be attached to one widget.',
    );
    _state = state;
  }

  void _detach(_SwipeToConfirmState state) {
    if (_state == state) _state = null;
  }

  void _setStatus(SwipeToConfirmStatus status) {
    if (_status == status) return;
    _status = status;
    notifyListeners();
  }
}
