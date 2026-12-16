import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_version.dart';
import '../../core/theme/accent_choice.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/theme_preference.dart';
import '../../core/widgets/subpage_shell.dart';
import '../home/gps_speed_controller.dart';
import '../home/obd_controller.dart';
import '../home/system_controller.dart';
import '../home/telemetry_settings_controller.dart';
import '../lock/lock_controller.dart';
import 'car_data_screen.dart';
import 'general_settings_screen.dart';
import 'media_settings_screen.dart';
import 'security_settings_screen.dart';
import 'settings_widgets.dart';
import 'update_controller.dart';
import 'updates_settings_screen.dart';

class SettingsHubScreen extends StatelessWidget {
  const SettingsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.layout;
    final theme = context.watch<ThemeController>();
    final system = context.watch<SystemController>();
    final obd = context.watch<ObdController>();
    final gps = context.watch<GpsSpeedController>();
    final telemetry = context.watch<TelemetrySettingsController>();
    final lock = context.watch<LockController>();
    final update = context.watch<UpdateController>();

    final themeLabel = switch (theme.preference) {
      ThemePreference.automatic => 'Auto',
      ThemePreference.dark => 'Dark',
      ThemePreference.light => 'Light',
    };
    final speedText = _speedLabel(obd, gps, telemetry);
    final carSubtitle = obd.connected
        ? 'Connected · $speedText'
        : 'OBD-II · $speedText';

    final brightness = Theme.of(context).brightness;
    final tiles = <Widget>[
      SettingsHubTile(
        title: 'General',
        subtitle: '$themeLabel theme · ${theme.accent.label} accent',
        iconAsset: 'assets/icons/sliders-horizontal.svg',
        toneColor: context.colors.accent,
        onTap: () => _open(context, const GeneralSettingsScreen()),
      ),
      SettingsHubTile(
        title: 'Media',
        subtitle: system.hasMediaAccess
            ? 'Notification access allowed'
            : 'Grant notification access',
        iconAsset: 'assets/icons/music.svg',
        toneColor: AccentChoice.violet.accentFor(brightness),
        dotColor: system.hasMediaAccess ? context.colors.accent : null,
        onTap: () => _open(context, const MediaSettingsScreen()),
      ),
      SettingsHubTile(
        title: 'Car data',
        subtitle: carSubtitle,
        iconAsset: 'assets/icons/car.svg',
        toneColor: AccentChoice.blue.accentFor(brightness),
        dotColor: obd.connected ? context.colors.accent : null,
        onTap: () => _open(context, const CarDataScreen()),
      ),
      SettingsHubTile(
        title: 'Security',
        subtitle: lock.pinSet ? 'PIN protection on' : 'Off',
        iconAsset: 'assets/icons/lock.svg',
        toneColor: AccentChoice.rose.accentFor(brightness),
        dotColor: lock.pinSet ? context.colors.accent : null,
        onTap: () => _open(context, const SecuritySettingsScreen()),
      ),
      SettingsHubTile(
        title: 'Updates',
        subtitle: 'Version $appVersion',
        badge: update.updateAvailable && update.latestVersion != null
            ? '${update.latestVersion} ready'
            : null,
        iconAsset: 'assets/icons/cloud.svg',
        toneColor: AccentChoice.amber.accentFor(brightness),
        dotColor: update.updateAvailable ? context.colors.warning : null,
        onTap: () => _open(context, const UpdatesSettingsScreen()),
      ),
    ];

    return SubpageShell(
      title: 'Settings',
      body: LayoutBuilder(
        builder: (context, constraints) {
          final gap = l.dp(16);
          final tileWidth = (constraints.maxWidth - gap * 2) / 3;
          final tileHeight = (constraints.maxHeight - gap) / 2;
          Widget cell(Widget child) =>
              SizedBox(width: tileWidth, height: tileHeight, child: child);
          return Column(
            children: [
              Row(
                children: [
                  cell(tiles[0]),
                  SizedBox(width: gap),
                  cell(tiles[1]),
                  SizedBox(width: gap),
                  cell(tiles[2]),
                ],
              ),
              SizedBox(height: gap),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  cell(tiles[3]),
                  SizedBox(width: gap),
                  cell(tiles[4]),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  String _speedLabel(
    ObdController obd,
    GpsSpeedController gps,
    TelemetrySettingsController telemetry,
  ) {
    if (!telemetry.speedEnabled) return 'Speed off';
    final useObd = telemetry.speedUseObd && obd.hasTelemetry;
    final value = useObd ? obd.speedKmh : gps.speedKmh;
    if (value == null) return useObd ? 'OBD-II' : 'GPS speed';
    return '${value.round()} km/h';
  }
}
