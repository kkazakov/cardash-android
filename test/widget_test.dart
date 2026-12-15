import 'package:cardash_launcher/core/theme/app_theme.dart';
import 'package:cardash_launcher/features/home/widgets/launch_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an unassigned shortcut invites the user to pick an app', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 357,
              height: 211,
              child: LaunchTile(
                spec: LaunchSpec(
                  title: 'Navigation',
                  subtitle: 'Select app',
                  iconAsset: 'assets/icons/navigation.svg',
                  assigned: false,
                  onTap: () {},
                ),
                style: LaunchTileStyle.pilot,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Navigation'), findsOneWidget);
    expect(find.text('Select app'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
