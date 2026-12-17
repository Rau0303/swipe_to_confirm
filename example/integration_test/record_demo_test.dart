// Plays the demo with real gestures, in real time, for the README GIF.
//
//   tool/record_demo.sh <simulator id>   (from example/)
//
// It prints RECORD_START and RECORD_END so the script records only the
// interesting part.

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';
import 'package:swipe_to_confirm_example/src/demo_app.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  // Touches are sent as if they came from the screen: the test binding draws
  // a crosshair over its own test touches, and that should not be in the GIF.
  binding.shouldPropagateDevicePointerEvents = true;

  final clock = Stopwatch()..start();
  var nextPointer = 100;

  Future<void> wait(int milliseconds) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));

  void send(PointerEvent event) => binding.handlePointerEventForSource(
    event,
    source: TestBindingEventSource.device,
  );

  /// Moves a finger from [from] by [by], easing in and out like a hand.
  Future<void> drag(Offset from, Offset by, int milliseconds) async {
    final pointer = nextPointer++;
    send(
      PointerDownEvent(
        pointer: pointer,
        position: from,
        timeStamp: clock.elapsed,
      ),
    );
    var last = from;
    const frame = 16;
    final steps = milliseconds ~/ frame;
    for (var i = 1; i <= steps; i++) {
      await wait(frame);
      final position = from + by * Curves.easeInOutCubic.transform(i / steps);
      send(
        PointerMoveEvent(
          pointer: pointer,
          position: position,
          delta: position - last,
          timeStamp: clock.elapsed,
        ),
      );
      last = position;
    }
    await wait(frame);
    send(
      PointerUpEvent(
        pointer: pointer,
        position: last,
        timeStamp: clock.elapsed,
      ),
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) =>
      drag(tester.getCenter(finder), Offset.zero, 80);

  /// Drags the thumb of the visible button from its start to the end of
  /// the track.
  Future<void> swipe(WidgetTester tester, {int milliseconds = 900}) {
    final track = tester.getRect(find.byType(SwipeToConfirm));
    final start = Offset(track.left + track.height / 2, track.center.dy);
    return drag(start, Offset(track.width - track.height, 0), milliseconds);
  }

  // `--dart-define=demo=single` swipes once on the open scene (see
  // `--dart-define=scene=N`); the default plays all three scenes.
  const mode = String.fromEnvironment('demo', defaultValue: 'story');

  testWidgets('demo', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await wait(1500);

    // ignore: avoid_print
    print('RECORD_START');
    await wait(mode == 'single' ? 700 : 1200);

    if (mode == 'single') {
      await swipe(tester);
      await wait(3200);
    } else {
      // Ticket: pay, the stamp lands.
      await swipe(tester);
      await wait(2800);

      // Account: delete, the items are crossed out.
      await tap(tester, find.text('Account'));
      await wait(1000);
      await swipe(tester, milliseconds: 1100);
      await wait(2600);

      // Door: unlock, the light spreads.
      await tap(tester, find.text('Door'));
      await wait(1000);
      await swipe(tester);
      await wait(2800);
    }

    // ignore: avoid_print
    print('RECORD_END');
    await wait(500);
  });
}
