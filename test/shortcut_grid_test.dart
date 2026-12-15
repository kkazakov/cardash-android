import 'package:cardash_launcher/core/theme/app_theme.dart';
import 'package:cardash_launcher/features/home/widgets/launch_grid.dart';
import 'package:cardash_launcher/features/home/widgets/launch_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

List<LaunchSpec> _specs(int count) {
  return List.generate(
    count,
    (index) => LaunchSpec(
      title: 'App $index',
      subtitle: index < 5 ? 'Select app' : null,
      iconAsset: 'assets/icons/app-window.svg',
      assigned: true,
      onTap: () {},
      onLongPress: () {},
      longPressHint: 'remove from Home',
    ),
  );
}

Future<void> _pumpGrid(
  WidgetTester tester, {
  required Size surface,
  required Size box,
  int count = 16,
  ThemeData? theme,
}) async {
  await tester.binding.setSurfaceSize(surface);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: box.width,
            height: box.height,
            child: LaunchGrid(specs: _specs(count)),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('16 buttons fit at 1280x800 without overflow', (tester) async {
    await _pumpGrid(
      tester,
      surface: const Size(1280, 800),
      box: const Size(728, 650),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(LaunchTile), findsNWidgets(16));
    final tile = tester.widget<LaunchTile>(find.byType(LaunchTile).first);
    expect(tile.style, LaunchTileStyle.dense);
  });

  testWidgets('16 buttons fit at 1280x720 and 1024x600', (tester) async {
    await _pumpGrid(
      tester,
      surface: const Size(1280, 720),
      box: const Size(755, 560),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(LaunchTile), findsNWidgets(16));

    await _pumpGrid(
      tester,
      surface: const Size(1024, 600),
      box: const Size(570, 480),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(LaunchTile), findsNWidgets(16));
  });

  testWidgets('six buttons use the 2x3 horizontal pilot tile layout', (
    tester,
  ) async {
    await _pumpGrid(
      tester,
      surface: const Size(1280, 800),
      box: const Size(728, 650),
      count: 6,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(LaunchTile), findsNWidgets(6));
    final tile = tester.widget<LaunchTile>(find.byType(LaunchTile).first);
    expect(tile.style, LaunchTileStyle.pilot);
    final firstRect = tester.getRect(find.byType(LaunchTile).first);
    final secondRect = tester.getRect(find.byType(LaunchTile).at(1));
    final thirdRect = tester.getRect(find.byType(LaunchTile).at(2));
    expect(secondRect.top, moreOrLessEquals(firstRect.top, epsilon: 0.5));
    expect(thirdRect.left, moreOrLessEquals(firstRect.left, epsilon: 0.5));
    expect(thirdRect.top, greaterThan(firstRect.bottom));
  });

  testWidgets(
    'seven shortcuts show complete titles and app names on a tablet',
    (tester) async {
      const labels = [
        'Navigation',
        'Music',
        'YouTube',
        'Deezer',
        'eBay',
        'Weather',
        'All apps',
      ];
      const captions = ['Google Maps', 'Music player', '91 installed'];
      final specs = [
        for (final (i, label) in labels.indexed)
          LaunchSpec(
            title: label,
            subtitle: i < 2
                ? captions[i]
                : i == 6
                ? captions.last
                : null,
            iconAsset: 'assets/icons/app-window.svg',
            assigned: true,
            onTap: _ignore,
          ),
      ];
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final (surface, deck) in const [
        (Size(1164, 777), Size(614, 623)),
        (Size(1024, 600), Size(570, 480)),
      ]) {
        await tester.binding.setSurfaceSize(surface);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: Center(
                child: SizedBox.fromSize(
                  size: deck,
                  child: LaunchGrid(specs: specs),
                ),
              ),
            ),
          ),
        );
        for (final label in [...labels, ...captions]) {
          final text = tester.renderObject<RenderParagraph>(find.text(label));
          expect(text.didExceedMaxLines, isFalse, reason: '$label at $surface');
        }
      }
    },
  );

  testWidgets('a partial grid stays anchored to the bottom edge', (
    tester,
  ) async {
    await _pumpGrid(
      tester,
      surface: const Size(1280, 800),
      box: const Size(728, 500),
      count: 4,
    );
    expect(tester.takeException(), isNull);
    final grid = tester.getRect(find.byType(LaunchGrid));
    final last = tester.getRect(find.byType(LaunchTile).last);
    expect(last.bottom, moreOrLessEquals(grid.bottom, epsilon: 0.5));
  });

  testWidgets('long subtitle fits inside a pilot tile without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 357,
              height: 211,
              child: LaunchTile(
                spec: const LaunchSpec(
                  title: 'Navigation',
                  subtitle: 'Paradise Lost — Drown In Darkness',
                  iconAsset: 'assets/icons/navigation.svg',
                  assigned: true,
                  onTap: _ignore,
                ),
                style: LaunchTileStyle.pilot,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Navigation'), findsOneWidget);
  });
}

void _ignore() {}
