import 'package:flutter_test/flutter_test.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('controller reports status and resets', (tester) async {
    final controller = SwipeToConfirmController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      testApp(
        SwipeToConfirm(
          text: testText,
          controller: controller,
          onConfirm: () {},
        ),
      ),
    );
    expect(controller.isAttached, isTrue);

    await swipe(tester, 400);
    await tester.pumpAndSettle();
    expect(controller.status, SwipeToConfirmStatus.success);

    controller.reset();
    await tester.pumpAndSettle();
    expect(controller.status, SwipeToConfirmStatus.idle);
    expect(arrow, findsOneWidget);
  });

  testWidgets('controller.confirm runs the confirm flow', (tester) async {
    final controller = SwipeToConfirmController();
    addTearDown(controller.dispose);
    var calls = 0;
    await tester.pumpWidget(
      testApp(
        SwipeToConfirm(
          text: testText,
          controller: controller,
          onConfirm: () {
            calls++;
          },
        ),
      ),
    );

    await controller.confirm();
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(controller.status, SwipeToConfirmStatus.success);
  });
}
