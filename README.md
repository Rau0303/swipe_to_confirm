# swipe_to_confirm

[![pub package](https://img.shields.io/pub/v/swipe_to_confirm.svg)](https://pub.dev/packages/swipe_to_confirm)
[![CI](https://github.com/Rau0303/swipe_to_confirm/actions/workflows/ci.yml/badge.svg)](https://github.com/Rau0303/swipe_to_confirm/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A "swipe to confirm" button for Flutter. The user drags a thumb along a track
to confirm an action that should not happen by an accidental tap: a payment,
a deletion, sending an order.

<p align="center">
  <img src="https://raw.githubusercontent.com/Rau0303/swipe_to_confirm/main/screenshots/looks.gif" width="720" alt="Three swipe to confirm buttons in three different looks: paying for a train ticket, deleting an account and unlocking a front door">
</p>

## Features

- **Async out of the box.** Return a `Future` from `onConfirm` and the thumb
  shows a spinner, then a check mark or a cross.
- **Failure handling.** A thrown error shows the failure state, sends the
  error to `onError` and brings the thumb back.
- **Native look.** `SwipeToConfirm.adaptive` looks like iOS on iOS and like
  Material elsewhere.
- **App-wide theme** with `SwipeToConfirmTheme`, on top of your `ThemeData`.
- **Controller.** Read the status, `reset()` or `confirm()` from code.
- **Accessible.** Screen reader users confirm with a double tap. Keyboard users
  focus the button with Tab and confirm with Enter or Space.
- **Feels right.** The thumb stays under the finger, haptic feedback marks the
  threshold and the result, and a tap nudges the thumb to show that a swipe
  is needed.
- **Right-to-left** text direction is supported.
- **Customizable**: colors, size, corners, icons, a shimmer hint or a fully
  custom thumb.
- No dependencies besides Flutter. Works on Android, iOS, web, macOS, Windows
  and Linux with Flutter 3.27 or later.

## Getting started

```sh
flutter pub add swipe_to_confirm
```

## Usage

```dart
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

SwipeToConfirm(
  text: 'Swipe to pay',
  onConfirm: () async {
    await api.pay(); // throw to show the failure state
  },
  onError: (error, stackTrace) => showError(error),
  resetAfterSuccess: const Duration(seconds: 2),
)
```

Pass `onConfirm: null` to disable the button.

### Native look on iOS and Android

```dart
SwipeToConfirm.adaptive(
  text: 'Swipe to pay',
  onConfirm: pay,
)
```

Like `Switch.adaptive`, it follows `ThemeData.platform`. On iOS and macOS it
gets an iOS look: a white round thumb with a shadow on a translucent track,
a `CupertinoActivityIndicator` and iOS system colors. On Android and other
platforms it looks like the default `SwipeToConfirm`. Colors, icons and
styles you pass still win.

<p align="center">
  <img src="https://raw.githubusercontent.com/Rau0303/swipe_to_confirm/main/screenshots/adaptive.gif" width="480" alt="The same payment button in the Android look and in the iOS look">
</p>

### Theme

Set the look once for the whole app with a `ThemeExtension`:

```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [
      SwipeToConfirmTheme(height: 64, thumbColor: Colors.teal),
    ],
  ),
)
```

A value passed to the widget wins over the theme, and the theme wins over the
platform defaults.

### Controller

```dart
final controller = SwipeToConfirmController();

SwipeToConfirm(
  text: 'Swipe to delete',
  controller: controller,
  onConfirm: deleteItem,
);

controller.status;    // idle, dragging, loading, success or failure
controller.reset();   // move the thumb back
controller.confirm(); // run onConfirm as if the user swiped
```

`SwipeToConfirmController` is a `ChangeNotifier`, so you can listen to it with
`ListenableBuilder`. Dispose it with the `State` that created it.

### Custom thumb

```dart
import 'dart:math' show pi;

SwipeToConfirm(
  text: 'Swipe to unlock',
  onConfirm: unlock,
  thumbBuilder: (context, status, progress) => Transform.rotate(
    angle: progress * pi,
    child: CircleAvatar(
      child: Icon(
        status == SwipeToConfirmStatus.success ? Icons.lock_open : Icons.lock,
      ),
    ),
  ),
)
```

`progress` goes from `0.0` to `1.0` as the thumb travels. Without a
`thumbBuilder`, change single parts with `icon`, `loadingIndicator`,
`successIcon` and `failureIcon`.

## Parameters

| Parameter | Default | Description |
| --- | --- | --- |
| `text` | required | Hint shown on the track. |
| `onConfirm` | required | Called after a full swipe. `null` disables the button. |
| `onError` | `null` | Receives errors from `onConfirm`. Without it they go to `FlutterError.reportError`. |
| `threshold` | `0.85` | Share of the track the thumb must pass to confirm. |
| `height` | `56` | Height of the track. |
| `thumbPadding` | `4` | Space between the track and the thumb. |
| `borderRadius` | fully rounded | Corners of the track and the thumb. |
| `textStyle` | `titleMedium` in `onSurfaceVariant` | Style of `text`. |
| `trackColor` | `surfaceContainerHighest` | Color of the track. |
| `thumbColor` | `primary` | Color of the thumb. |
| `iconColor` | `onPrimary` | Color of the icons on the thumb. |
| `progressColor` | `thumbColor` at 24% | Fill that follows the thumb. |
| `successColor`, `failureColor` | `thumbColor`, `error` | Thumb color after the result. |
| `icon`, `loadingIndicator`, `successIcon`, `failureIcon` | arrow, spinner, check, cross | Thumb content for each state. |
| `thumbBuilder` | `null` | Replaces the whole thumb. |
| `shimmer`, `shimmerColor` | `false`, `surface` | Light running over the text while idle. |
| `enableHaptics` | `true` | Haptic feedback. |
| `tapHint` | `true` | A tap nudges the thumb. A tap never confirms. |
| `resetAfterSuccess` | `null` | Go back to idle after this delay. `null` keeps the success state. |
| `failureDuration` | `900 ms` | How long the failure state is shown. |
| `resetDuration` | `300 ms` | How long the thumb takes to go back. |
| `controller` | `null` | A `SwipeToConfirmController`. |
| `onStatusChanged` | `null` | Called on every status change. |
| `semanticLabel` | `text` | Label for screen readers. |
| `focusNode`, `autofocus` | `null`, `false` | Keyboard focus. Enter or Space confirms. |

The colors come from your `ColorScheme`. In the iOS look of
`SwipeToConfirm.adaptive` the defaults are iOS ones instead: a white thumb,
`systemGreen` and `systemRed` for the result and no fill behind the thumb.

`height`, `thumbPadding`, `borderRadius`, `textStyle` and the colors fall back
to `SwipeToConfirmTheme` before these defaults.

## Apps on material_ui

Flutter 3.50 moved Material and Cupertino into the `material_ui` and
`cupertino_ui` packages. This package still uses the built-in libraries, so it
works with Flutter 3.27 and later and with apps that have not migrated.

If your app already uses `material_ui`, wrap it in
`MaterialUiCompatibilityBridge`, as the
[migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
describes, so the button picks up your theme. A version built on `material_ui`
will come as a new major release.

## Example app

The [example](example) has three real scenes, each with its own look, and a
playground with every option.

<p align="center">
  <img src="https://raw.githubusercontent.com/Rau0303/swipe_to_confirm/main/screenshots/demo.gif" width="300" alt="Paying for a ticket, deleting an account and unlocking a door, one after another">
</p>

## Testing your app

`shimmer` is off by default because an endless animation keeps
`pumpAndSettle` from finishing. If you turn it on, use `pump(duration)` in
widget tests while the button is idle. The same applies to the default
loading spinner while `onConfirm` is running.

## Feedback

Found a bug or missing an option?
[Open an issue](https://github.com/Rau0303/swipe_to_confirm/issues).

## License

[MIT](LICENSE)
