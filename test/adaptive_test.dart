import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import 'helpers/test_app.dart';

void main() {
  group('adaptive', () {
    Finder chevron() => find.byIcon(Icons.chevron_right_rounded);

    testWidgets('uses the iOS look on iOS', (tester) async {
      final completer = Completer<void>();
      await tester.pumpWidget(
        testApp(
          SwipeToConfirm.adaptive(
            text: testText,
            onConfirm: () => completer.future,
          ),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(chevron(), findsOneWidget);
      expect(arrow, findsNothing);

      await tester.drag(chevron(), const Offset(400, 0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
      expect(spinner, findsNothing);

      completer.complete();
      await tester.pumpAndSettle();
      expect(check, findsOneWidget);
    });

    testWidgets('uses the Material look on Android', (tester) async {
      final completer = Completer<void>();
      await tester.pumpWidget(
        testApp(
          SwipeToConfirm.adaptive(
            text: testText,
            onConfirm: () => completer.future,
          ),
        ),
      );
      expect(arrow, findsOneWidget);

      await swipe(tester, 400);
      await tester.pump(const Duration(milliseconds: 300));
      expect(spinner, findsOneWidget);
      expect(find.byType(CupertinoActivityIndicator), findsNothing);

      completer.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('the default constructor stays Material on iOS',
        (tester) async {
      await tester.pumpWidget(
        testApp(
          SwipeToConfirm(text: testText, onConfirm: () {}),
          platform: TargetPlatform.iOS,
        ),
      );
      expect(arrow, findsOneWidget);
      expect(chevron(), findsNothing);
    });
  });

  testWidgets('the iOS icon stays readable on the white thumb in dark mode',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          platform: TargetPlatform.iOS,
          brightness: Brightness.dark,
          colorSchemeSeed: Colors.indigo,
        ),
        home: Scaffold(
          body: SwipeToConfirm.adaptive(text: testText, onConfirm: () {}),
        ),
      ),
    );
    final icon = find.byIcon(Icons.chevron_right_rounded);
    final color = IconTheme.of(tester.element(icon)).color!;
    final l = color.computeLuminance();
    final contrast = (1 + 0.05) / (l + 0.05);
    expect(contrast, greaterThanOrEqualTo(3));
  });
}
