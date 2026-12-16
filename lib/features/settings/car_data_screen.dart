import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/cockpit_segmented.dart';
import '../../core/widgets/cockpit_switch.dart';
import '../../core/widgets/subpage_shell.dart';
import '../home/gps_speed_controller.dart';
import '../home/obd_controller.dart';
import '../home/telemetry_settings_controller.dart';
import '../home/weather_controller.dart';
import 'bluetooth_picker_sheet.dart';

class CarDataScreen extends StatefulWidget {
  const CarDataScreen({super.key});

  @override
  State<CarDataScreen> createState() => _CarDataScreenState();
}

class _CarDataScreenState extends State<CarDataScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        context.read<ObdController>().refreshDevices(
          requestPermission: false,
          force: true,
        ),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    unawaited(context.read<ObdController>().refreshDevices(dueToResume: true));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final obd = context.watch<ObdController>();
    final gps = context.watch<GpsSpeedController>();
    final weather = context.watch<WeatherController>();
    final telemetry = context.watch<TelemetrySettingsController>();

    final selectedAddress = obd.selectedAddress;
    final selectedDevice = obd.devices
        .where((device) => device.address == selectedAddress)
        .map((device) => device.label)
        .firstOrNull;
    final deviceLine = selectedAddress == null
        ? 'No adapter selected'
        : (selectedDevice ?? 'Saved adapter · $selectedAddress');
    final statusColor = obd.connected
        ? colors.accent
        : (obd.error != null ? colors.danger : colors.inkDim);

    final useObdSpeed = telemetry.speedUseObd && obd.hasTelemetry;
    final currentSpeed = useObdSpeed ? obd.speedKmh : gps.speedKmh;
    final speedText = currentSpeed == null
        ? '--'
        : currentSpeed.round().toString();

    final useObdTemperature =
        telemetry.temperatureUseObd && obd.ambientCelsius != null;
    final currentTemperature = useObdTemperature
        ? obd.ambientCelsius
        : (weather.hasTemperature ? weather.temperatureCelsius : null);
    final temperatureAlert =
        currentTemperature != null && currentTemperature < 3;
    final temperatureText = currentTemperature == null
        ? '--°C'
        : '${currentTemperature.round()}°C';

    return SubpageShell(
      title: 'Car data',
      subtitle: 'OBD-II · Speed · Temperature',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: l.dp(116),
            child: CockpitPanel(
              padding: EdgeInsets.symmetric(
                horizontal: l.dp(20),
                vertical: l.dp(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: l.dp(60),
                    height: l.dp(60),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.alphaBlend(
                            colors.accent.withValues(
                              alpha: colors.isDark ? 0.22 : 0.14,
                            ),
                            colors.accentSoft,
                          ),
                          colors.accentSoft,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(l.dp(17)),
                      border: Border.all(
                        color: colors.accent.withValues(
                          alpha: colors.isDark ? 0.30 : 0.22,
                        ),
                        width: l.dp(1.0),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      'assets/icons/car.svg',
                      size: l.dp(32),
                      color: colors.accent,
                    ),
                  ),
                  SizedBox(width: l.dp(16)),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'OBD-II adapter',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(26),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            height: 1.1,
                            letterSpacing: l.sp(-0.3),
                            color: colors.ink,
                          ),
                        ),
                        SizedBox(height: l.dp(3)),
                        Row(
                          children: [
                            Container(
                              width: l.dp(9),
                              height: l.dp(9),
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: l.dp(7)),
                            Flexible(
                              child: Text(
                                obd.connected
                                    ? '${obd.statusLabel} · Read-only'
                                    : obd.statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: l.sp(17),
                                  fontWeight: FontWeight.w600,
                                  fontVariations: const [
                                    FontVariation('wght', 600),
                                  ],
                                  height: 1.15,
                                  color: obd.connected
                                      ? colors.accent
                                      : colors.inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: l.dp(2)),
                        Text(
                          deviceLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(16),
                            fontWeight: FontWeight.w500,
                            fontVariations: const [FontVariation('wght', 500)],
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: l.dp(12)),
                  CockpitButton(
                    label: 'Change',
                    iconAsset: 'assets/icons/search.svg',
                    variant: CockpitButtonVariant.raised,
                    height: l.dp(56),
                    fontSize: l.sp(19),
                    padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                    onTap: () => showBluetoothPicker(context),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: l.gap),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: CockpitPanel(
                    padding: EdgeInsets.all(l.dp(18)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const _HeaderChip(
                              iconAsset: 'assets/icons/gauge.svg',
                            ),
                            SizedBox(width: l.dp(10)),
                            Expanded(
                              child: Text(
                                'Show speed',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _panelTitle(context),
                              ),
                            ),
                            SizedBox(width: l.dp(8)),
                            CockpitSwitch(
                              value: telemetry.speedEnabled,
                              semanticsLabel: telemetry.speedEnabled
                                  ? 'Hide the speed card'
                                  : 'Show the speed card',
                              onChanged: (value) async {
                                final ok = await telemetry.setSpeedEnabled(
                                  value,
                                );
                                if (!ok && context.mounted) {
                                  _message(
                                    context,
                                    'Location permission is required for GPS speed.',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    speedText,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: l.sp(88),
                                      fontWeight: FontWeight.w800,
                                      fontVariations: const [
                                        FontVariation('wght', 800),
                                      ],
                                      height: 0.9,
                                      letterSpacing: l.sp(-3.5),
                                      color: telemetry.speedEnabled
                                          ? colors.ink
                                          : colors.inkDim,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: l.dp(10)),
                                  Text(
                                    'km/h',
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: l.sp(23),
                                      fontWeight: FontWeight.w600,
                                      fontVariations: const [
                                        FontVariation('wght', 600),
                                      ],
                                      color: colors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (obd.hasConfiguredAdapter) ...[
                          Text(
                            'Source',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(16),
                              fontWeight: FontWeight.w600,
                              fontVariations: const [
                                FontVariation('wght', 600),
                              ],
                              color: colors.inkMuted,
                            ),
                          ),
                          SizedBox(height: l.dp(6)),
                          CockpitSegmented(
                            options: const [
                              CockpitSegmentOption(
                                value: 'obd',
                                label: 'OBD-II',
                              ),
                              CockpitSegmentOption(value: 'gps', label: 'GPS'),
                            ],
                            selected: telemetry.speedUseObd ? 'obd' : 'gps',
                            labelSize: l.sp(19),
                            onSelected: (value) async {
                              final ok = await telemetry.setSpeedUseObd(
                                value == 'obd',
                              );
                              if (!ok && context.mounted) {
                                _message(
                                  context,
                                  'Location permission is required for GPS speed.',
                                );
                              }
                            },
                          ),
                        ] else
                          Text(
                            'GPS speed · No OBD adapter selected',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(16),
                              fontWeight: FontWeight.w500,
                              fontVariations: const [
                                FontVariation('wght', 500),
                              ],
                              color: colors.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: l.gap),
                Expanded(
                  child: CockpitPanel(
                    padding: EdgeInsets.all(l.dp(18)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const _HeaderChip(
                              iconAsset: 'assets/icons/thermometer.svg',
                            ),
                            SizedBox(width: l.dp(10)),
                            Expanded(
                              child: Text(
                                'Temperature',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _panelTitle(context),
                              ),
                            ),
                            SizedBox(width: l.dp(8)),
                            CockpitSwitch(
                              value: telemetry.temperatureEnabled,
                              semanticsLabel: telemetry.temperatureEnabled
                                  ? 'Hide the outside temperature'
                                  : 'Show the outside temperature',
                              onChanged: (value) async {
                                final ok = await telemetry
                                    .setTemperatureEnabled(value);
                                if (!ok && context.mounted) {
                                  _message(
                                    context,
                                    telemetry.weatherError ?? 'Location permission is required for weather.',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  temperatureText,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: l.sp(86),
                                    fontWeight: FontWeight.w800,
                                    fontVariations: const [
                                      FontVariation('wght', 800),
                                    ],
                                    height: 0.9,
                                    letterSpacing: l.sp(-3.5),
                                    color: temperatureAlert
                                        ? colors.danger
                                        : (telemetry.temperatureEnabled
                                              ? colors.ink
                                              : colors.inkDim),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: l.dp(4)),
                              Text(
                                'Turns red below 3°C as ice warning',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: l.sp(16),
                                  fontWeight: FontWeight.w500,
                                  fontVariations: const [
                                    FontVariation('wght', 500),
                                  ],
                                  color: colors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (obd.hasConfiguredAdapter &&
                            telemetry.temperatureEnabled) ...[
                          Text(
                            'Source',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(16),
                              fontWeight: FontWeight.w600,
                              fontVariations: const [
                                FontVariation('wght', 600),
                              ],
                              color: colors.inkMuted,
                            ),
                          ),
                          SizedBox(height: l.dp(6)),
                          CockpitSegmented(
                            options: const [
                              CockpitSegmentOption(
                                value: 'obd',
                                label: 'OBD-II',
                              ),
                              CockpitSegmentOption(
                                value: 'weather',
                                label: 'Weather',
                              ),
                            ],
                            selected: telemetry.temperatureUseObd
                                ? 'obd'
                                : 'weather',
                            labelSize: l.sp(19),
                            onSelected: (value) async {
                              final ok = await telemetry.setTemperatureUseObd(
                                value == 'obd',
                              );
                              if (!ok && context.mounted) {
                                _message(
                                  context,
                                  telemetry.weatherError ?? 'Location permission is required for weather.',
                                );
                              }
                            },
                          ),
                        ],
                        if (telemetry.temperatureEnabled &&
                            telemetry.weatherError != null &&
                            (!telemetry.weatherEnabled ||
                                !telemetry.temperatureUseObd)) ...[
                          SizedBox(height: l.dp(5)),
                          Text(
                            telemetry.weatherError!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(15),
                              fontWeight: FontWeight.w500,
                              fontVariations: const [
                                FontVariation('wght', 500),
                              ],
                              color: colors.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _panelTitle(BuildContext context) {
    final l = context.layout;
    return TextStyle(
      fontFamily: 'Manrope',
      fontSize: l.sp(23),
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
      height: 1.12,
      letterSpacing: l.sp(-0.2),
      color: context.colors.ink,
    );
  }

  void _message(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.iconAsset});

  final String iconAsset;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Container(
      width: l.dp(42),
      height: l.dp(42),
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(l.dp(12)),
        border: Border.all(
          color: colors.accent.withValues(alpha: colors.isDark ? 0.28 : 0.20),
          width: l.dp(1.0),
        ),
      ),
      alignment: Alignment.center,
      child: AppIcon(iconAsset, size: l.dp(22), color: colors.accent),
    );
  }
}
