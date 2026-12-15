import 'package:cardash_launcher/core/display_controller.dart';
import 'package:cardash_launcher/core/theme/app_theme.dart';
import 'package:cardash_launcher/core/theme/theme_controller.dart';
import 'package:cardash_launcher/core/theme/theme_preference.dart';
import 'package:cardash_launcher/core/widgets/brand_dots.dart';
import 'package:cardash_launcher/core/widgets/cockpit_switch.dart';
import 'package:cardash_launcher/data/repositories/settings_repository.dart';
import 'package:cardash_launcher/data/services/pin_service.dart';
import 'package:cardash_launcher/features/home/gps_speed_controller.dart';
import 'package:cardash_launcher/features/home/launcher_controller.dart';
import 'package:cardash_launcher/features/home/obd_controller.dart';
import 'package:cardash_launcher/features/home/system_controller.dart';
import 'package:cardash_launcher/features/home/telemetry_settings_controller.dart';
import 'package:cardash_launcher/features/home/weather_controller.dart';
import 'package:cardash_launcher/features/lock/lock_controller.dart';
import 'package:cardash_launcher/features/settings/car_data_screen.dart';
import 'package:cardash_launcher/features/settings/general_settings_screen.dart';
import 'package:cardash_launcher/features/settings/media_settings_screen.dart';
import 'package:cardash_launcher/features/settings/security_settings_screen.dart';
import 'package:cardash_launcher/features/settings/settings_hub_screen.dart';
import 'package:cardash_launcher/features/settings/update_controller.dart';
import 'package:cardash_launcher/features/settings/updates_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_fakes.dart';

class _SettingsHarness {
  _SettingsHarness({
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

  static Future<_SettingsHarness> create() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsRepository(prefs);
    await settings.setThemePreference(ThemePreference.light);
    final platform = FakeLauncherPlatform(apps: testApps(18));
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
    return _SettingsHarness(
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

  Widget wrap(Widget child, {bool dark = true}) {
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
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: child,
      ),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'settings hub shows five categories without Jellyfin and opens detail screens',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final harness = await _SettingsHarness.create();
      addTearDown(harness.dispose);

      await tester.pumpWidget(harness.wrap(const SettingsHubScreen()));
      await tester.pumpAndSettle();

      expect(find.text('General'), findsOneWidget);
      expect(find.text('Media'), findsOneWidget);
      expect(find.text('Car data'), findsOneWidget);
      expect(find.text('Security'), findsOneWidget);
      expect(find.text('Updates'), findsOneWidget);
      expect(find.text('Jellyfin'), findsNothing);
      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(find.byType(BrandDots), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('General'));
      await tester.pumpAndSettle();
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Accent color'), findsOneWidget);
      expect(find.text('Keep screen awake'), findsOneWidget);
      expect(find.text('Show battery status'), findsOneWidget);
      expect(find.text('Home buttons'), findsOneWidget);
      expect(find.text('Home app'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Car data'));
      await tester.pumpAndSettle();
      expect(find.text('OBD-II adapter'), findsOneWidget);
      expect(find.text('Show speed'), findsOneWidget);
      expect(find.text('Temperature'), findsOneWidget);
      expect(find.text('Turns red below 3°C as ice warning'), findsOneWidget);
      expect(find.byType(CockpitSwitch), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('all settings screens fit compact 1024x600 without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final harness = await _SettingsHarness.create();
    addTearDown(harness.dispose);

    final screens = <Widget>[
      const SettingsHubScreen(),
      const GeneralSettingsScreen(),
      const MediaSettingsScreen(),
      const CarDataScreen(),
      const SecuritySettingsScreen(),
      const UpdatesSettingsScreen(),
    ];
    for (final screen in screens) {
      await tester.pumpWidget(harness.wrap(screen, dark: false));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'overflow on ${screen.runtimeType}',
      );
    }
  });
}
