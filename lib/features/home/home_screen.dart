import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/theme/theme_controller.dart';
import '../../data/models/slot_assignment.dart';
import '../../data/models/slot_type.dart';
import '../apps/all_apps_screen.dart';
import '../apps/app_picker_sheet.dart';
import '../settings/settings_hub_screen.dart';
import '../settings/update_controller.dart';
import 'gps_speed_controller.dart';
import 'home_media_state.dart';
import 'launcher_controller.dart';
import 'obd_controller.dart';
import 'pinned_app_actions.dart';
import 'system_controller.dart';
import 'telemetry_settings_controller.dart';
import 'weather_controller.dart';
import 'widgets/clock_bar.dart';
import 'widgets/home_hint.dart';
import 'widgets/launch_grid.dart';
import 'widgets/launch_tile.dart';
import 'widgets/media_deck.dart';
import 'widgets/night_mode_overlay.dart';
import 'widgets/speed_pod.dart';
import 'widgets/status_cluster.dart';

/// The single Home cockpit: instrument stack on the left, launch deck on the
/// right, full-width top bar with a standalone Settings button.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _nightMode = false;

  void _enterNightMode() {
    setState(() => _nightMode = true);
  }

  void _leaveNightMode() {
    setState(() => _nightMode = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final theme = Theme.of(context);
    final launcher = context.watch<LauncherController>();
    final system = context.watch<SystemController>();
    final appearance = context.watch<ThemeController>();
    final obd = context.watch<ObdController>();
    final gps = context.watch<GpsSpeedController>();
    final weather = context.watch<WeatherController>();
    final telemetrySettings = context.watch<TelemetrySettingsController>();
    final update = context.watch<UpdateController>();

    final obdTemperature = obd.ambientCelsius;
    final useObdTemperature =
        telemetrySettings.temperatureUseObd && obdTemperature != null;
    final temperature = !telemetrySettings.temperatureEnabled
        ? null
        : useObdTemperature
        ? obdTemperature
        : (weather.hasTemperature ? weather.temperatureCelsius : null);
    final temperatureText = temperature == null
        ? null
        : '${temperature.round()}°C';
    final temperatureSemantic = temperature == null
        ? null
        : useObdTemperature
        ? 'Outside, ${temperature.round()}°C'
        : '${weather.locationName}, ${temperature.round()}°C';
    final temperatureAlert = temperature != null && temperature < 3;

    final speedEnabled = telemetrySettings.speedEnabled;
    final useObdSpeed = telemetrySettings.speedUseObd && obd.hasTelemetry;
    final speedKmh = useObdSpeed ? obd.speedKmh : gps.speedKmh;
    final throttle = useObdSpeed ? obd.throttlePercent : null;
    final speedSource = useObdSpeed ? 'OBD-II' : 'GPS';

    final otherMusicPlaying = shouldShowMusicEqualizer(
      systemMusicPlaying: system.isMusicPlaying,
      systemMedia: system.media,
    );

    LaunchSpec slotSpec(SlotType slot) {
      final assignment = launcher.assignmentFor(slot);
      final playing =
          slot == SlotType.music && otherMusicPlaying && assignment != null;
      return LaunchSpec(
        title: slot.label,
        subtitle: assignment?.label ?? 'Select app',
        iconAsset: slot.iconAsset,
        assigned: assignment != null,
        showEqualizer: playing,
        onTap: () => _openSlot(context, slot),
        onLongPress: () => showAppPicker(context, slot),
        longPressHint: 'change the app',
      );
    }

    LaunchSpec pinnedSpec(SlotAssignment pinned) {
      final app = launcher.appForAssignment(pinned);
      final customIcon = pinned.iconAsset;
      return LaunchSpec(
        title: pinned.label.isEmpty ? pinned.packageName : pinned.label,
        subtitle: null,
        iconAsset: customIcon ?? 'assets/icons/app-window.svg',
        iconBytes: customIcon == null ? app?.icon : null,
        assigned: true,
        onTap: () => _openPinned(context, pinned),
        onLongPress: () => showPinnedAppMenu(context, pinned),
        longPressHint: 'open app options',
      );
    }

    final specs = <LaunchSpec>[
      for (final slot in SlotType.values)
        if (launcher.isSlotEnabled(slot)) slotSpec(slot),
      for (final pinned in launcher.pinnedApps) pinnedSpec(pinned),
      LaunchSpec(
        title: 'All apps',
        subtitle: launcher.appsLoaded
            ? '${launcher.apps.length} installed'
            : 'Installed apps',
        iconAsset: 'assets/icons/layout-grid.svg',
        assigned: true,
        onTap: () => _openAllApps(context),
      ),
    ];

    final showHintSlot = !l.isCompact && launcher.firstLaunchAt != null;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: colors.canvas,
        body: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: homeBackground(colors, theme.brightness),
              ),
            ),
            if (!_nightMode)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onLongPress: _enterNightMode,
                ),
              ),
            const _FirstRunLauncherTip(),
            Positioned(
              top: -260,
              right: -160,
              child: IgnorePointer(
                child: Container(
                  width: 720,
                  height: 720,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        colors.accent.withValues(
                          alpha: theme.brightness == Brightness.dark
                              ? 0.075
                              : 0.045,
                        ),
                        colors.accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -280,
              left: -180,
              child: IgnorePointer(
                child: Container(
                  width: 640,
                  height: 640,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (theme.brightness == Brightness.dark
                                ? const Color(0xFF60A5FA)
                                : colors.accent)
                            .withValues(
                              alpha: theme.brightness == Brightness.dark
                                  ? 0.045
                                  : 0.03,
                            ),
                        colors.accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: l.outerHorizontal,
                  vertical: l.outerVertical,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: l.dp(88),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: ClockBar(
                                      temperatureText: temperatureText,
                                      temperatureSemanticLabel:
                                          temperatureSemantic,
                                      temperatureAlert: temperatureAlert,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: l.dp(12)),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth * 0.58,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: StatusCluster(
                                    status: system.status,
                                    showBattery: appearance.showBattery,
                                    showUpdateAvailable: update.updateAvailable,
                                    onOpenSettings: () =>
                                        _openSettings(context),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    SizedBox(height: l.gap),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: l.homeLeftWidth,
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: showHintSlot ? l.dp(22) : 0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (speedEnabled) ...[
                                    SizedBox(
                                      height: l.dp(264),
                                      child: SpeedPod(
                                        speedKmh: speedKmh,
                                        source: speedSource,
                                        throttlePercent: throttle,
                                        isGps: !useObdSpeed,
                                      ),
                                    ),
                                    SizedBox(height: l.dp(12)),
                                  ],
                                  Expanded(
                                    child: MediaDeck(
                                      volume: system.volume,
                                      onSetVolume: system.setVolume,
                                      onToggleMute: system.toggleMute,
                                      isMusicPlaying: system.isMusicPlaying,
                                      onPlayPause: () =>
                                          unawaited(_toggleMusic(context)),
                                      onPrevious: () =>
                                          unawaited(system.previousMusic()),
                                      onNext: () =>
                                          unawaited(system.nextMusic()),
                                      media: system.media,
                                      diagnostics: system.volumeDiagnostics,
                                      onToggleDiagnostics:
                                          system.toggleVolumeDiagnostics,
                                      unconfirmed: system.volumeUnconfirmed,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: l.gap),
                          Expanded(
                            child: Column(
                              children: [
                                Expanded(child: LaunchGrid(specs: specs)),
                                if (showHintSlot)
                                  SizedBox(
                                    height: l.dp(22),
                                    child: Center(
                                      child: HomeHint(
                                        firstLaunchAt: launcher.firstLaunchAt!,
                                        text: launcher.pinnedApps.isEmpty
                                            ? 'Hold a shortcut to change the app'
                                            : 'Hold a slot to change · hold an added app for options',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.inkMuted,
                                              fontSize: l.sp(16),
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_nightMode)
              Positioned.fill(
                child: NightModeOverlay(
                  onDismiss: _leaveNightMode,
                  temperatureText: temperatureText,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPinned(
    BuildContext context,
    SlotAssignment assignment,
  ) async {
    final error = await context.read<LauncherController>().launchAssignment(
      assignment,
    );
    if (error != null && context.mounted) {
      _showMessage(context, error);
    }
  }

  Future<void> _toggleMusic(BuildContext context) async {
    final system = context.read<SystemController>();
    final launcher = context.read<LauncherController>();

    if (system.isMusicPlaying) {
      await system.pauseMusic();
      return;
    }

    final started = await system.playMusic();
    if (started || !context.mounted) return;

    final assignment = launcher.assignmentFor(SlotType.music);
    if (assignment == null) {
      await showAppPicker(context, SlotType.music);
      return;
    }
    final error = await launcher.launchSlot(SlotType.music);
    if (error != null && context.mounted) {
      _showMessage(context, error);
    }
  }

  Future<void> _openSlot(BuildContext context, SlotType slot) async {
    final launcher = context.read<LauncherController>();
    if (launcher.assignmentFor(slot) == null) {
      await showAppPicker(context, slot);
      return;
    }
    final error = await launcher.launchSlot(slot);
    if (error != null && context.mounted) {
      _showMessage(context, error);
    }
  }

  void _openSettings(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SettingsHubScreen()));
  }

  void _openAllApps(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AllAppsScreen()));
  }

  void _showMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _FirstRunLauncherTip extends StatefulWidget {
  const _FirstRunLauncherTip();

  @override
  State<_FirstRunLauncherTip> createState() => _FirstRunLauncherTipState();
}

class _FirstRunLauncherTipState extends State<_FirstRunLauncherTip> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final launcher = context.read<LauncherController>();
      if (launcher.homeRoleHintShown) return;
      await launcher.markHomeRoleHintShown();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'You can set CarDash as your default launcher in Settings.',
          ),
          duration: Duration(seconds: 5),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
