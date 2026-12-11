import 'package:billchecker/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FadeSlideIn renders immediately when it has no duration', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FadeSlideIn(duration: Duration.zero, child: Text('ready')),
      ),
    );

    expect(find.text('ready'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FadeSlideIn treats negative timing as no animation', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FadeSlideIn(
          delay: Duration(milliseconds: -10),
          duration: Duration.zero,
          child: Text('ready'),
        ),
      ),
    );

    expect(find.text('ready'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
