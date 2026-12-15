import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('a full swipe confirms and shows success', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      testApp(SwipeToConfirm(
          text: testText,
          onConfirm: () {
            calls++;
          })),
    );

    await swipe(tester, 400);
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(check, findsOneWidget);
  });

  testWidgets('shows loading until the future completes', (tester) async {
    final completer = Completer<void>();
    await tester.pumpWidget(
      testApp(
          SwipeToConfirm(text: testText, onConfirm: () => completer.future)),
    );

    await swipe(tester, 400);
    await tester.pump(const Duration(milliseconds: 300));
    expect(spinner, findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();
    expect(spinner, findsNothing);
    expect(check, findsOneWidget);
  });

  testWidgets('onError receives the error, failure then resets',
      (tester) async {
    final statuses = <SwipeToConfirmStatus>[];
    await tester.pumpWidget(
      testApp(
        SwipeToConfirm(
          text: testText,
          onConfirm: () async => throw Exception('declined'),
          onError: (_, __) {},
          onStatusChanged: statuses.add,
        ),
      ),
    );

    await swipe(tester, 400);
    await tester.pump(const Duration(milliseconds: 300));
    expect(cross, findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(arrow, findsOneWidget);
    expect(statuses, [
      SwipeToConfirmStatus.dragging,
      SwipeToConfirmStatus.loading,
      SwipeToConfirmStatus.failure,
      SwipeToConfirmStatus.idle,
    ]);
  });

  testWidgets('without onError the error is reported and shows failure',
      (tester) async {
    await tester.pumpWidget(
      testApp(
        SwipeToConfirm(
          text: testText,
          onConfirm: () => throw StateError('payment failed'),
        ),
      ),
    );

    await swipe(tester, 400);
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isA<StateError>());
    expect(cross, findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });

  testWidgets('resetAfterSuccess goes back to idle', (tester) async {
    await tester.pumpWidget(
      testApp(
        SwipeToConfirm(
          text: testText,
          onConfirm: () {},
          resetAfterSuccess: const Duration(seconds: 1),
        ),
      ),
    );

    await swipe(tester, 400);
    await tester.pump(const Duration(milliseconds: 300));
    expect(check, findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(arrow, findsOneWidget);
  });
}
