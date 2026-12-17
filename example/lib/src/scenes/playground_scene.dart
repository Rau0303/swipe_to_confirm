import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

/// The package defaults on an indigo theme.
ThemeData playgroundTheme() => ThemeData(colorSchemeSeed: Colors.indigo);

/// Every option side by side, with a switch between the Android and iOS
/// looks.
class PlaygroundScene extends StatefulWidget {
  const PlaygroundScene({super.key, required this.onPlatformChanged});

  final ValueChanged<TargetPlatform> onPlatformChanged;

  @override
  State<PlaygroundScene> createState() => _PlaygroundSceneState();
}

class _PlaygroundSceneState extends State<PlaygroundScene> {
  final _controller = SwipeToConfirmController();
  final _random = Random();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _fakePayment() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (_random.nextBool()) throw Exception('Card declined');
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform == TargetPlatform.iOS
        ? TargetPlatform.iOS
        : TargetPlatform.android;

    return Scaffold(
      appBar: AppBar(title: const Text('Playground')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          SegmentedButton<TargetPlatform>(
            segments: const [
              ButtonSegment(
                value: TargetPlatform.android,
                label: Text('Android'),
                icon: Icon(Icons.android),
              ),
              ButtonSegment(
                value: TargetPlatform.iOS,
                label: Text('iOS'),
                icon: Icon(Icons.phone_iphone),
              ),
            ],
            selected: {platform},
            onSelectionChanged: (value) =>
                widget.onPlatformChanged(value.single),
          ),
          const _Title('Adaptive'),
          SwipeToConfirm.adaptive(
            text: 'Swipe to confirm',
            resetAfterSuccess: const Duration(seconds: 1),
            onConfirm: () => _snack('Confirmed'),
          ),
          const _Title('Async, fails half of the time'),
          SwipeToConfirm.adaptive(
            text: 'Swipe to pay \$42',
            shimmer: true,
            resetAfterSuccess: const Duration(seconds: 2),
            onConfirm: _fakePayment,
            onError: (error, _) => _snack('$error'),
          ),
          const _Title('Custom colors, square corners'),
          SwipeToConfirm(
            text: 'Swipe to delete',
            height: 64,
            borderRadius: BorderRadius.circular(12),
            trackColor: Colors.red.shade50,
            thumbColor: Colors.red,
            progressColor: Colors.red.shade100,
            textStyle: TextStyle(color: Colors.red.shade700),
            icon: const Icon(Icons.delete_outline),
            controller: _controller,
            onConfirm: () => Future<void>.delayed(const Duration(seconds: 1)),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: _controller.reset,
              child: const Text('Reset'),
            ),
          ),
          const _Title('Styled with SwipeToConfirmTheme'),
          Theme(
            data: Theme.of(context).copyWith(
              extensions: [
                SwipeToConfirmTheme(
                  height: 64,
                  borderRadius: BorderRadius.circular(16),
                  trackColor: Colors.teal.withValues(alpha: 0.12),
                  thumbColor: Colors.teal,
                  iconColor: Colors.white,
                  textStyle: const TextStyle(color: Colors.teal),
                ),
              ],
            ),
            child: SwipeToConfirm(
              text: 'Swipe to send',
              resetAfterSuccess: const Duration(seconds: 1),
              onConfirm: () => Future<void>.delayed(const Duration(seconds: 1)),
            ),
          ),
          const _Title('Right to left'),
          Directionality(
            textDirection: TextDirection.rtl,
            child: SwipeToConfirm.adaptive(
              text: 'اسحب للتأكيد',
              resetAfterSuccess: const Duration(seconds: 1),
              onConfirm: () {},
            ),
          ),
          const _Title('Disabled'),
          const SwipeToConfirm.adaptive(text: 'Not available', onConfirm: null),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.labelLarge),
    );
  }
}
