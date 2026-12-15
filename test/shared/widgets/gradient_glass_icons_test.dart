import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_drone_inspection/shared/widgets/gradient_glass_icons.dart';

void main() {
  testWidgets('GradientGlassIcons renders every SVG kind in light and dark', (
    tester,
  ) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kind in GlassIconKind.values)
                    GlassIconBadge(
                      tone: defaultToneForGlassIcon(kind),
                      child: GlassSvgIcon(kind, size: 20),
                    ),
                  const GlassIconBadge(
                    muted: true,
                    child: GlassDashboardIcon(size: 20, muted: true),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    expect(
      find.byType(GlassSvgIcon),
      findsNWidgets(GlassIconKind.values.length + 1),
    );
  });

  testWidgets('GlassSvgIcon preserves size inside InputDecoration prefixIcon', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: GlassSearchIcon(size: 18),
              ),
            ),
          ),
        ),
      ),
    );

    final sizedBox = tester.widget<SizedBox>(
      find.descendant(
        of: find.byType(GlassSearchIcon),
        matching: find.byType(SizedBox),
      ),
    );
    expect(sizedBox.width, 18);
    expect(sizedBox.height, 18);
  });
}
