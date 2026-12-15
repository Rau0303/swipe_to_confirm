# swipe_to_confirm example

A demo app with three real situations for a swipe to confirm button, each with
its own look, and a playground with every option.

| Scene | What it shows |
| --- | --- |
| Ticket | `SwipeToConfirm.adaptive`: loading, success and a declined card, `SwipeToConfirmController` |
| Account | Custom colors, corners and icon, a strict `threshold` |
| Door | A custom `thumbBuilder`, `shimmer` and `resetAfterSuccess` |
| Playground | Android and iOS looks, `SwipeToConfirmTheme`, right-to-left, disabled |

```sh
flutter run
flutter run --dart-define=scene=2   # open the Door scene first
```

## The short version

```dart
import 'package:flutter/material.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

class PayButton extends StatelessWidget {
  const PayButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SwipeToConfirm.adaptive(
      text: 'Swipe to pay',
      onConfirm: () async {
        await Future<void>.delayed(const Duration(seconds: 1));
        // Throw here to show the failure state.
      },
      onError: (error, stackTrace) => debugPrint('$error'),
      resetAfterSuccess: const Duration(seconds: 2),
    );
  }
}
```
