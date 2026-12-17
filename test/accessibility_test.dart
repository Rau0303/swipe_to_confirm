// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('is disabled when onConfirm is null', (tester) async {
    await tester.pumpWidget(
      testApp(const SwipeToConfirm(text: testText, onConfirm: null)),
    );

    final before = tester.getTopLeft(arrow);
    await tester.drag(arrow, const Offset(400, 0));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(arrow), before);
    expect(check, findsNothing);
  });

  testWidgets('a screen reader tap confirms', (tester) async {
    final handle = tester.ensureSemantics();
    var calls = 0;
    await tester.pumpWidget(
      testApp(SwipeToConfirm(
          text: testText,
          onConfirm: () {
            calls++;
          })),
    );

    expect(
      tester.getSemantics(find.byType(SwipeToConfirm)),
      matchesSemantics(
        label: testText,
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );

    final semantics = tester.widget<Semantics>(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == testText,
      ),
    );
    semantics.properties.onTap!();
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(check, findsOneWidget);
    handle.dispose();
  });

  group('keyboard', () {
    testWidgets('Enter confirms when focused', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(SwipeToConfirm(
          text: testText,
          autofocus: true,
          onConfirm: () {
            calls++;
          },
        )),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(check, findsOneWidget);
    });

    testWidgets('a disabled button does not take the focus', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        testApp(SwipeToConfirm(
          text: testText,
          focusNode: node,
          autofocus: true,
          onConfirm: null,
        )),
      );
      await tester.pump();
      expect(node.hasFocus, isFalse);
    });
  });
}
