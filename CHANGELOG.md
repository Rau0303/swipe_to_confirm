## 0.1.0

- First release.
- `SwipeToConfirm` with idle, dragging, loading, success and failure states.
- Async `onConfirm`: a thrown error shows the failure state; `onError` receives it.
- `SwipeToConfirmController` to read the status, reset and confirm from code.
- Haptic feedback, optional shimmer, custom thumb, right-to-left support.
- Screen readers can confirm with a double tap.
- `SwipeToConfirm.adaptive` with an iOS look on iOS and macOS.
- `SwipeToConfirmTheme` for app-wide defaults.
- Keyboard support: Enter or Space confirms when focused.
- A tap nudges the thumb to show that a swipe is needed.
