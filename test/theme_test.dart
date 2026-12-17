// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import 'helpers/test_app.dart';

void main() {
  group('theme', () {
    Finder box(Color color) => find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == color,
        );

    testWidgets('SwipeToConfirmTheme sets the defaults', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              SwipeToConfirmTheme(height: 72, trackColor: Colors.green),
            ],
          ),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: SwipeToConfirm(text: testText, onConfirm: () {}),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(SwipeToConfirm)).height, 72);
      expect(box(Colors.green), findsOneWidget);
    });

    testWidgets('widget values win over the theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              SwipeToConfirmTheme(height: 72, trackColor: Colors.green),
            ],
          ),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: SwipeToConfirm(
                  text: testText,
                  height: 48,
                  trackColor: Colors.orange,
                  onConfirm: () {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(SwipeToConfirm)).height, 48);
      expect(box(Colors.orange), findsOneWidget);
      expect(box(Colors.green), findsNothing);
    });

    test('lerp and copyWith', () {
      const a = SwipeToConfirmTheme(height: 40);
      const b = SwipeToConfirmTheme(height: 80);
      expect(a.lerp(b, 0.5).height, 60);
      expect(
          a.copyWith(thumbPadding: 2),
          const SwipeToConfirmTheme(
            height: 40,
            thumbPadding: 2,
          ));
    });
  });
}
