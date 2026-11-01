import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/display_controller.dart';
import 'core/theme/theme_controller.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/jellyfin_library_service.dart';
import 'data/services/jellyfin_playback_bridge.dart';
import 'data/services/jellyfin_service.dart';
import 'data/services/native_bridge.dart';
import 'data/services/pin_service.dart';
import 'data/services/secure_store.dart';
import 'data/services/telemetry_bridge.dart';
import 'features/home/gps_speed_controller.dart';
import 'features/home/launcher_controller.dart';
import 'features/home/obd_controller.dart';
import 'features/home/system_controller.dart';
import 'features/home/telemetry_settings_controller.dart';
import 'features/home/weather_controller.dart';
import 'features/jellyfin/jellyfin_playback_controller.dart';
import 'features/settings/jellyfin_controller.dart';
import 'features/settings/update_controller.dart';
import 'features/lock/lock_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  final preferences = await SharedPreferences.getInstance();
  final settings = SettingsRepository(preferences);
  await settings.ensureFirstLaunchAt(DateTime.now());
  await settings.ensureTelemetryDefaults();
  final platform = NativeBridge();
  final telemetry = NativeTelemetryBridge();

  final themeController = ThemeController(settings);
  final displayController = DisplayController(platform, settings);
  await displayController.initialize();
  final launcherController = LauncherController(platform, settings);
  final systemController = SystemController(platform);
  final obdController = ObdController(telemetry, settings)..initialize();
  final gpsSpeedController = GpsSpeedController(telemetry);
  final updateController = UpdateController(platform);
  final weatherController = WeatherController(telemetry);
  final telemetrySettingsController = TelemetrySettingsController(
    settings,
    weatherController,
    gpsSpeedController,
  )..initialize();
  final lockController = LockController(PinService(FlutterSecureStore()));
  await lockController.initialize();
  final jellyfinGateway = HttpJellyfinGateway();
  final jellyfinController = JellyfinController(
    settings,
    jellyfinGateway,
    FlutterSecureStore(),
  );
  await jellyfinController.initialize();
  final jellyfinLibrary = JellyfinLibraryService(
    connectionProvider: () => jellyfinController.connection,
    gateway: jellyfinGateway,
    audioQualityProvider: () => jellyfinController.audioQuality,
  );
  final jellyfinPlayback = JellyfinPlaybackController(
    NativeJellyfinPlayback(),
    jellyfinLibrary,
    jellyfinController,
  );
  // The launcher needs the Jellyfin paired state before it reads the stored
  // slot flags so an invisible slot cannot reserve one of the 16 buttons.
  await launcherController.setJellyfinConfigured(jellyfinController.configured);
  launcherController.initialize();
  jellyfinController.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeController),
        ChangeNotifierProvider.value(value: displayController),
        ChangeNotifierProvider.value(value: launcherController),
        ChangeNotifierProvider.value(value: systemController),
        ChangeNotifierProvider.value(value: obdController),
        ChangeNotifierProvider.value(value: gpsSpeedController),
        ChangeNotifierProvider.value(value: weatherController),
        ChangeNotifierProvider.value(value: telemetrySettingsController),
        ChangeNotifierProvider.value(value: jellyfinController),
        Provider<JellyfinLibraryService>.value(value: jellyfinLibrary),
        ChangeNotifierProvider.value(value: jellyfinPlayback),
        ChangeNotifierProvider.value(value: updateController),
        ChangeNotifierProvider.value(value: lockController),
      ],
      child: const CarDashApp(),
    ),
  );
}
