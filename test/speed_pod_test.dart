import 'package:cardash_launcher/core/theme/app_theme.dart';
import 'package:cardash_launcher/features/home/widgets/speed_pod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Widget child,
  ThemeData? theme,
}) async {
  await tester.binding.setSurfaceSize(const Size(1280, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.dark(),
      home: Scaffold(
        body: Center(child: SizedBox(width: 500, height: 272, child: child)),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 220));
}

void main() {
  testWidgets('OBD speed pod renders speed, source and throttle', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const SpeedPod(
        speedKmh: 82,
        source: 'OBD-II',
        throttlePercent: 38,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('82'), findsOneWidget);
    expect(find.text('km/h'), findsOneWidget);
    expect(find.text('OBD-II'), findsOneWidget);
    expect(find.text('Throttle'), findsOneWidget);
    expect(find.text('38%'), findsOneWidget);
  });

  testWidgets('GPS speed pod renders caption and supports 3-digit speed', (
    tester,
  ) async {
    await _pump(
      tester,
      child: const SpeedPod(speedKmh: 128, source: 'GPS', isGps: true),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('GPS'), findsOneWidget);
    final badge = tester.renderObject<RenderBox>(find.text('GPS'));
    expect(
      badge.size.height,
      greaterThanOrEqualTo(badge.getMinIntrinsicHeight(badge.size.width)),
    );
    expect(find.text('Live speed from device GPS'), findsOneWidget);
    expect(find.text('Throttle'), findsNothing);
  });

  testWidgets('speed pod handles missing speed with a dash', (tester) async {
    await _pump(
      tester,
      child: const SpeedPod(speedKmh: null, source: 'GPS', isGps: true),
      theme: AppTheme.light(),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('—'), findsOneWidget);
  });
}
