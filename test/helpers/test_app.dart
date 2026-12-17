// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The hint text used by the tests.
const testText = 'Swipe to pay';

Widget testApp(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  TargetPlatform platform = TargetPlatform.android,
}) {
  return MaterialApp(
    theme: ThemeData(platform: platform),
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: Center(child: SizedBox(width: 300, child: child)),
      ),
    ),
  );
}

Finder get arrow => find.byIcon(Icons.arrow_forward_rounded);
Finder get check => find.byIcon(Icons.check_rounded);
Finder get cross => find.byIcon(Icons.close_rounded);
Finder get spinner => find.byType(CircularProgressIndicator);

Future<void> swipe(WidgetTester tester, double dx) async {
  await tester.drag(arrow, Offset(dx, 0));
  await tester.pump();
}
