// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('shows the text and the arrow', (tester) async {
    await tester.pumpWidget(
      testApp(SwipeToConfirm(text: testText, onConfirm: () {})),
    );

    expect(find.text(testText), findsOneWidget);
    expect(arrow, findsOneWidget);
  });

  testWidgets('a short swipe snaps back and does not confirm', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      testApp(SwipeToConfirm(
          text: testText,
          onConfirm: () {
            calls++;
          })),
    );

    final start = tester.getTopLeft(arrow);
    await swipe(tester, 80);
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(tester.getTopLeft(arrow), start);
  });

  testWidgets('a full swipe to the left confirms in RTL', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      testApp(
        SwipeToConfirm(
            text: testText,
            onConfirm: () {
              calls++;
            }),
        direction: TextDirection.rtl,
      ),
    );

    await swipe(tester, 400);
    await tester.pumpAndSettle();
    expect(calls, 0, reason: 'swiping right in RTL goes the wrong way');

    await swipe(tester, -400);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  group('tap hint', () {
    testWidgets('a tap nudges the thumb and does not confirm', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(SwipeToConfirm(
          text: testText,
          onConfirm: () {
            calls++;
          },
        )),
      );
      final start = tester.getTopLeft(arrow);

      await tester.tap(find.text(testText));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.getTopLeft(arrow).dx, greaterThan(start.dx));

      await tester.pumpAndSettle();
      expect(tester.getTopLeft(arrow), start);
      expect(calls, 0);
    });

    testWidgets('tapHint: false keeps the thumb still', (tester) async {
      await tester.pumpWidget(
        testApp(
            SwipeToConfirm(text: testText, tapHint: false, onConfirm: () {})),
      );
      final start = tester.getTopLeft(arrow);
      await tester.tap(find.text(testText));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.getTopLeft(arrow), start);
    });
  });

  testWidgets('a swipe to the very end passes a high threshold',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      testApp(
        SwipeToConfirm(
          text: testText,
          threshold: 0.95,
          onConfirm: () {
            calls++;
          },
        ),
      ),
    );

    // The thumb travels the track width minus its own size (the height).
    final track = tester.getRect(find.byType(SwipeToConfirm));
    await tester.drag(arrow, Offset(track.width - track.height, 0));
    await tester.pumpAndSettle();

    expect(calls, 1);
  });
}
