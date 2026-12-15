import 'package:cardash_launcher/features/home/widgets/night_mode_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('night screen shows a dim clock and dismisses on tap', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var dismissed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: NightModeOverlay(
          temperatureText: '18°C',
          onDismiss: () => dismissed = true,
        ),
      ),
    );
    expect(find.text('Tap anywhere to dismiss'), findsOneWidget);
    expect(find.text('18°C'), findsOneWidget);
    await tester.tap(find.byType(NightModeOverlay));
    expect(dismissed, isTrue);
  });
}
