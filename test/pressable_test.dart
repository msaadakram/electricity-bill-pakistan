import 'package:billchecker/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('PressableScale scales down on the first pointer down', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const PressableScale(
          child: SizedBox(width: 120, height: 48, child: Text('Tap me')),
        ),
      ),
    );

    Transform transform() => tester.widget<Transform>(
      find
          .descendant(
            of: find.byType(PressableScale),
            matching: find.byType(Transform),
          )
          .first,
    );

    expect(transform().transform.storage[0], 1.0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressableScale)),
    );
    await tester.pumpAndSettle();

    expect(transform().transform.storage[0], lessThan(1.0));

    await gesture.up();
    await tester.pumpAndSettle();

    expect(transform().transform.storage[0], 1.0);
  });

  testWidgets('PressableSlide moves on the first pointer down and resets', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const PressableSlide(
          child: SizedBox(width: 120, height: 48, child: Text('Tap me')),
        ),
      ),
    );

    Transform transform() => tester.widget<Transform>(
      find
          .descendant(
            of: find.byType(PressableSlide),
            matching: find.byType(Transform),
          )
          .first,
    );

    expect(transform().transform.storage[12], 0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressableSlide)),
    );
    await tester.pumpAndSettle();

    expect(transform().transform.storage[12], greaterThan(0));

    await gesture.up();
    await tester.pumpAndSettle();

    expect(transform().transform.storage[12], 0);
  });
}
