import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('custom thumbBuilder gets status and progress', (tester) async {
    final completer = Completer<void>();
    final seen = <(SwipeToConfirmStatus, double)>[];
    await tester.pumpWidget(
      testApp(
        SwipeToConfirm(
          text: testText,
          onConfirm: () => completer.future,
          thumbBuilder: (context, status, progress) {
            seen.add((status, progress));
            return const Icon(Icons.arrow_forward_rounded);
          },
        ),
      ),
    );
    expect(seen.last, (SwipeToConfirmStatus.idle, 0.0));

    final gesture = await tester.startGesture(tester.getCenter(arrow));
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(100, 0));
    await tester.pump();
    expect(seen.last.$1, SwipeToConfirmStatus.dragging);
    expect(seen.last.$2, greaterThan(0));

    await gesture.moveBy(const Offset(300, 0));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    expect(seen.last, (SwipeToConfirmStatus.loading, 1.0));

    completer.complete();
    await tester.pumpAndSettle();
    expect(seen.last.$1, SwipeToConfirmStatus.success);
  });

  testWidgets('shimmer stops after confirm so the tree settles',
      (tester) async {
    await tester.pumpWidget(
      testApp(SwipeToConfirm(text: testText, onConfirm: () {}, shimmer: true)),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await swipe(tester, 400);
    await tester.pumpAndSettle();
    expect(check, findsOneWidget);
  });
}
