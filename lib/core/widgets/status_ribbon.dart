import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../features/home/gps_speed_controller.dart';
import '../../features/home/obd_controller.dart';
import '../../features/home/telemetry_settings_controller.dart';
import '../../features/home/weather_controller.dart';
import '../theme/app_colors.dart';
import '../theme/layout_scale.dart';
import 'app_icon.dart';

/// Framed top-right telemetry ribbon: time, speed and temperature.
class StatusRibbon extends StatefulWidget {
  const StatusRibbon({super.key});

  @override
  State<StatusRibbon> createState() => _StatusRibbonState();
}

class _StatusRibbonState extends State<StatusRibbon> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleTick();
  }

  void _scheduleTick() {
    _timer?.cancel();
    final now = DateTime.now();
    final next = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).add(const Duration(minutes: 1));
    _timer = Timer(next.difference(now) + const Duration(milliseconds: 80), () {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      _scheduleTick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final telemetry = context.watch<TelemetrySettingsController>();
    final obd = context.watch<ObdController>();
    final gps = context.watch<GpsSpeedController>();
    final weather = context.watch<WeatherController>();

    final locale = Localizations.localeOf(context).toLanguageTag();
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final time = (use24Hour ? DateFormat.Hm(locale) : DateFormat.jm(locale))
        .format(_now);

    int? speed;
    if (telemetry.speedEnabled) {
      final useObd = telemetry.speedUseObd && obd.hasTelemetry;
      if (useObd) {
        speed = obd.speedKmh?.round();
      } else if (gps.hasSpeed) {
        speed = gps.speedKmh?.round();
      }
    }

    double? temperature;
    if (telemetry.temperatureEnabled) {
      if (telemetry.temperatureUseObd && obd.ambientCelsius != null) {
        temperature = obd.ambientCelsius;
      } else if (weather.hasTemperature) {
        temperature = weather.temperatureCelsius;
      }
    }
    final temperatureAlert = temperature != null && temperature < 3;
    final tempColor = temperatureAlert ? colors.danger : colors.ink;

    return SizedBox(
      height: l.ribbonHeight,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: l.dp(22)),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(l.dp(26)),
          border: Border.all(color: colors.borderStrong, width: l.dp(2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(36),
                fontWeight: FontWeight.w800,
                fontVariations: const [FontVariation('wght', 800)],
                height: 1,
                color: colors.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (speed != null) ...[
              _divider(context),
              Text(
                '$speed',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(34),
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  height: 1,
                  color: colors.accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              SizedBox(width: l.dp(6)),
              Text(
                'km/h',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(18),
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  height: 1,
                  color: colors.inkMuted,
                ),
              ),
            ],
            if (temperature != null) ...[
              _divider(context),
              AppIcon(
                'assets/icons/thermometer.svg',
                size: l.dp(25),
                color: tempColor,
              ),
              SizedBox(width: l.dp(6)),
              Text(
                '${temperature.round()}°C',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(32),
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  height: 1,
                  color: tempColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _divider(BuildContext context) {
    final l = context.layout;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: l.dp(16)),
      child: Container(
        width: l.dp(2),
        height: l.dp(32),
        color: context.colors.borderStrong,
      ),
    );
  }
}
