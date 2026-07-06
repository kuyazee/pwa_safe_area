import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pwa_safe_area/pwa_safe_area.dart';

void main() {
  testWidgets('passes its child through unchanged on non-web', (tester) async {
    const childKey = Key('child');
    await tester.pumpWidget(
      const MaterialApp(
        home: PwaSafeArea(child: SizedBox(key: childKey)),
      ),
    );

    expect(find.byKey(childKey), findsOneWidget);
  });

  testWidgets('does not alter MediaQuery padding on non-web', (tester) async {
    const original = EdgeInsets.only(top: 40, bottom: 20);
    late EdgeInsets seen;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: original, viewPadding: original),
        child: PwaSafeArea(
          child: Builder(
            builder: (context) {
              seen = MediaQuery.paddingOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    // Non-web is a pure pass-through: no extra MediaQuery is inserted.
    expect(seen, original);
  });
}
