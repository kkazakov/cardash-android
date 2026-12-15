import 'package:cardash_launcher/core/display_controller.dart';
import 'package:cardash_launcher/core/theme/app_theme.dart';
import 'package:cardash_launcher/core/theme/theme_controller.dart';
import 'package:cardash_launcher/core/theme/theme_preference.dart';
import 'package:cardash_launcher/data/models/media_playback.dart';
import 'package:cardash_launcher/data/repositories/settings_repository.dart';
import 'package:cardash_launcher/data/services/pin_service.dart';
import 'package:cardash_launcher/features/home/gps_speed_controller.dart';
import 'package:cardash_launcher/features/home/home_screen.dart';
import 'package:cardash_launcher/features/home/launcher_controller.dart';
import 'package:cardash_launcher/features/home/obd_controller.dart';
import 'package:cardash_launcher/features/home/system_controller.dart';
import 'package:cardash_launcher/features/home/telemetry_settings_controller.dart';
import 'package:cardash_launcher/features/home/weather_controller.dart';
import 'package:cardash_launcher/features/lock/lock_controller.dart';
import 'package:cardash_launcher/features/settings/update_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_fakes.dart';

class _HomeHarness {
  _HomeHarness({
    required this.theme,
    required this.display,
    required this.launcher,
    required this.system,
    required this.obd,
    required this.gps,
    required this.weather,
    required this.telemetry,
    required this.update,
    required this.lock,
  });

  final ThemeController theme;
  final DisplayController display;
  final LauncherController launcher;
  final SystemController system;
  final ObdController obd;
  final GpsSpeedController gps;
  final WeatherController weather;
  final TelemetrySettingsController telemetry;
  final UpdateController update;
  final LockController lock;

  static Future<_HomeHarness> create() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsRepository(prefs);
    await settings.setThemePreference(ThemePreference.light);
    final platform = FakeLauncherPlatform(
      apps: testApps(18),
      media: const MediaPlayback(
        hasAccess: true,
        hasSession: true,
        playing: false,
        title: 'Night Drive',
        artist: 'The Dashboard',
      ),
    );
    final telemetryPlatform = FakeTelemetryPlatform();
    final theme = ThemeController(settings);
    final display = DisplayController(platform, settings);
    await display.initialize();
    final launcher = LauncherController(platform, settings);
    launcher.initialize();
    final system = SystemController(platform);
    final obd = ObdController(telemetryPlatform, settings)..initialize();
    final gps = GpsSpeedController(telemetryPlatform);
    final weather = WeatherController(telemetryPlatform);
    final telemetry = TelemetrySettingsController(settings, weather, gps)
      ..initialize();
    final update = UpdateController(platform);
    final lock = LockController(
      PinService(MemorySecureStore(), iterations: 10),
    );
    await lock.initialize();
    return _HomeHarness(
      theme: theme,
      display: display,
      launcher: launcher,
      system: system,
      obd: obd,
      gps: gps,
      weather: weather,
      telemetry: telemetry,
      update: update,
      lock: lock,
    );
  }

  Widget wrap(ThemeData themeData) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: display),
        ChangeNotifierProvider.value(value: launcher),
        ChangeNotifierProvider.value(value: system),
        ChangeNotifierProvider.value(value: obd),
        ChangeNotifierProvider.value(value: gps),
        ChangeNotifierProvider.value(value: weather),
        ChangeNotifierProvider.value(value: telemetry),
        ChangeNotifierProvider.value(value: update),
        ChangeNotifierProvider.value(value: lock),
      ],
      child: MaterialApp(theme: themeData, home: const HomeScreen()),
    );
  }

  void dispose() {
    theme.dispose();
    display.dispose();
    launcher.dispose();
    system.dispose();
    obd.dispose();
    gps.dispose();
    weather.dispose();
    telemetry.dispose();
    update.dispose();
    lock.dispose();
  }
}

Future<void> _pumpHome(
  WidgetTester tester,
  _HomeHarness harness,
  ThemeData theme,
) async {
  await tester.pumpWidget(harness.wrap(theme));
  await tester.pump(const Duration(milliseconds: 40));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Home fits 1280x800, 1280x720 and 1024x600 for 6 and 16 buttons',
    (tester) async {
      const sizes = [Size(1280, 800), Size(1280, 720), Size(1024, 600)];
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final harness = await _HomeHarness.create();
      addTearDown(harness.dispose);

      for (final size in sizes) {
        await tester.binding.setSurfaceSize(size);
        for (final theme in [AppTheme.dark(), AppTheme.light()]) {
          await _pumpHome(tester, harness, theme);
          expect(find.text('Settings'), findsOneWidget);
          expect(find.text('All apps'), findsOneWidget);
          expect(tester.takeException(), isNull, reason: '6 buttons at $size');
        }
      }

      final apps = testApps(12);
      for (final app in apps) {
        expect(await harness.launcher.addPinnedApp(app), isNull);
      }
      expect(harness.launcher.homeButtonCount, 16);

      for (final size in sizes) {
        await tester.binding.setSurfaceSize(size);
        for (final theme in [AppTheme.dark(), AppTheme.light()]) {
          await _pumpHome(tester, harness, theme);
          expect(find.text('App 11'), findsOneWidget);
          expect(tester.takeException(), isNull, reason: '16 buttons at $size');
        }
      }
    },
  );

  testWidgets('Settings button opens the Settings hub', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final harness = await _HomeHarness.create();
    addTearDown(harness.dispose);
    await _pumpHome(tester, harness, AppTheme.dark());

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('General'), findsOneWidget);
    expect(find.text('Car data'), findsOneWidget);
    expect(find.text('Jellyfin'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  Future<_HomeHarness> pinnedHarness(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final harness = await _HomeHarness.create();
    addTearDown(harness.dispose);
    expect(await harness.launcher.addPinnedApp(testApps(1).first), isNull);
    await _pumpHome(tester, harness, AppTheme.dark());
    return harness;
  }

  Future<void> openPinnedMenu(WidgetTester tester) async {
    await tester.longPress(find.text('App 0'));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    expect(find.text('Change icon'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
  }

  Future<void> runMenuAction(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
  }

  testWidgets('long-press Rename opens the rename dialog', (tester) async {
    final harness = await pinnedHarness(tester);
    await openPinnedMenu(tester);

    await runMenuAction(tester, 'Rename');
    expect(find.text('Rename shortcut'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Cockpit');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(harness.launcher.pinnedApps.single.label, 'Cockpit');
    expect(find.text('Cockpit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long-press Change icon opens the icon picker', (tester) async {
    final harness = await pinnedHarness(tester);
    await openPinnedMenu(tester);

    await runMenuAction(tester, 'Change icon');
    expect(find.text('Choose a stylized icon for App 0.'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(GridView),
        matching: find.text('Navigation'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      harness.launcher.pinnedApps.single.iconAsset,
      'assets/icons/navigation.svg',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('long-press Remove unpins the app', (tester) async {
    final harness = await pinnedHarness(tester);
    await openPinnedMenu(tester);

    await runMenuAction(tester, 'Remove');

    expect(harness.launcher.pinnedApps, isEmpty);
    expect(find.text('App 0 moved off Home'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });
}
