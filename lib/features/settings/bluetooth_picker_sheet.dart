import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/overlay_sheet.dart';
import '../../data/models/bluetooth_device_info.dart';
import '../../data/models/bluetooth_power_state.dart';
import '../home/obd_controller.dart';

Future<void> showBluetoothPicker(BuildContext context) {
  return showHorizonOverlay<void>(
    context,
    (_) => const _BluetoothPickerDialog(),
  );
}

class _BluetoothPickerDialog extends StatefulWidget {
  const _BluetoothPickerDialog();

  @override
  State<_BluetoothPickerDialog> createState() => _BluetoothPickerDialogState();
}

class _BluetoothPickerDialogState extends State<_BluetoothPickerDialog> {
  bool _showAllDevices = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ObdController>().refreshDevices(
        requestPermission: false,
        force: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final obd = context.watch<ObdController>();
    final selected = obd.selectedAddress;
    final options = <BluetoothDeviceInfo>[
      ...obd.obdDevices,
      if (_showAllDevices) ...obd.otherDevices,
    ];
    if (selected != null && !options.any((d) => d.address == selected)) {
      options.add(
        BluetoothDeviceInfo(name: 'Saved adapter', address: selected),
      );
    }
    final currentLabel = selected == null
        ? 'None selected'
        : (options
                  .where((d) => d.address == selected)
                  .map((d) => d.label)
                  .firstOrNull ??
              selected);

    return SizedBox.expand(
      child: CockpitPanel(
        raised: true,
        radius: 24,
        color: colors.surface,
        borderColor: colors.borderStrong,
        borderWidth: 1.0,
        padding: EdgeInsets.all(l.dp(20)),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose OBD-II adapter',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(34),
                          fontWeight: FontWeight.w700,
                          fontVariations: const [FontVariation('wght', 700)],
                          height: 1.06,
                          letterSpacing: l.sp(-0.8),
                          color: colors.ink,
                        ),
                      ),
                      SizedBox(height: l.dp(3)),
                      Text(
                        'Current: $currentLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(18),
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
                  label: obd.needsBluetoothPermission ? 'Allow' : 'Find',
                  iconAsset: 'assets/icons/search.svg',
                  variant: obd.needsBluetoothPermission
                      ? CockpitButtonVariant.primary
                      : CockpitButtonVariant.raised,
                  height: l.dp(58),
                  fontSize: l.sp(20),
                  padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                  enabled: !obd.loadingDevices,
                  onTap: () async {
                    final ok = await obd.refreshDevices(
                      requestPermission: true,
                      force: true,
                    );
                    if (!ok && context.mounted) {
                      _message(
                        context,
                        obd.devicesError ??
                            'Could not read paired Bluetooth devices.',
                      );
                    }
                  },
                ),
                SizedBox(width: l.dp(10)),
                CockpitButton(
                  label: 'Close',
                  iconAsset: 'assets/icons/x.svg',
                  variant: CockpitButtonVariant.raised,
                  height: l.dp(58),
                  fontSize: l.sp(20),
                  padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            SizedBox(height: l.gap),
            if (obd.bluetoothOff)
              Padding(
                padding: EdgeInsets.only(bottom: l.dp(10)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Bluetooth is off. Turn it on to see paired adapters.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(18),
                          fontWeight: FontWeight.w500,
                          fontVariations: const [FontVariation('wght', 500)],
                          color: colors.inkMuted,
                        ),
                      ),
                    ),
                    SizedBox(width: l.dp(12)),
                    CockpitButton(
                      label: 'Open Bluetooth settings',
                      iconAsset: 'assets/icons/settings.svg',
                      height: l.dp(52),
                      fontSize: l.sp(18),
                      onTap: () async {
                        final opened = await obd.openBluetoothSettings();
                        if (!opened && context.mounted) {
                          _message(
                            context,
                            'Could not open Bluetooth settings.',
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            if (obd.devicesError != null &&
                !obd.needsBluetoothPermission &&
                (obd.bluetoothState.isOn ||
                    obd.bluetoothState == BluetoothPowerState.unavailable))
              Padding(
                padding: EdgeInsets.only(bottom: l.dp(8)),
                child: Text(
                  obd.devicesError!,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(17),
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                    color: colors.danger,
                  ),
                ),
              ),
            if (obd.canRetry)
              Padding(
                padding: EdgeInsets.only(bottom: l.dp(10)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'The saved adapter stopped responding.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(17),
                          fontWeight: FontWeight.w500,
                          fontVariations: const [FontVariation('wght', 500)],
                          color: colors.inkMuted,
                        ),
                      ),
                    ),
                    SizedBox(width: l.dp(12)),
                    CockpitButton(
                      label: 'Retry connection',
                      variant: CockpitButtonVariant.raised,
                      height: l.dp(52),
                      fontSize: l.sp(18),
                      onTap: () async {
                        await obd.retryConnection();
                        if (obd.error != null && context.mounted) {
                          _message(context, obd.error!);
                        }
                      },
                    ),
                  ],
                ),
              ),
            Expanded(child: _buildGrid(context, obd, options)),
            SizedBox(height: l.dp(10)),
            Row(
              children: [
                if (obd.otherDevices.isNotEmpty) ...[
                  CockpitButton(
                    label: _showAllDevices
                        ? 'Show only OBD-II adapters'
                        : 'Show all paired devices',
                    variant: CockpitButtonVariant.raised,
                    height: l.dp(50),
                    fontSize: l.sp(17),
                    padding: EdgeInsets.symmetric(horizontal: l.dp(16)),
                    onTap: () =>
                        setState(() => _showAllDevices = !_showAllDevices),
                  ),
                  SizedBox(width: l.dp(12)),
                ],
                Expanded(
                  child: Text(
                    _showAllDevices
                        ? 'Phones and headsets usually cannot act as an OBD-II adapter.'
                        : 'Pair adapters in Android Bluetooth settings first.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(16),
                      fontWeight: FontWeight.w500,
                      fontVariations: const [FontVariation('wght', 500)],
                      color: colors.inkMuted,
                    ),
                  ),
                ),
                if (obd.loadingDevices)
                  SizedBox(
                    width: l.dp(24),
                    height: l.dp(24),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: colors.accent,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context,
    ObdController obd,
    List<BluetoothDeviceInfo> options,
  ) {
    final colors = context.colors;
    final l = context.layout;
    final entries = <_PickerEntry>[
      _PickerEntry.none(),
      for (final device in options) _PickerEntry.device(device),
    ];
    if (obd.loadingDevices && options.isEmpty) {
      return Center(
        child: SizedBox(
          width: l.dp(30),
          height: l.dp(30),
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: colors.accent,
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900 ? 3 : 2;
        return GridView.builder(
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisExtent: l.dp(88),
            crossAxisSpacing: l.gap,
            mainAxisSpacing: l.gap,
          ),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            final isSelected = obd.selectedAddress == entry.address;
            return CockpitPanel(
              raised: true,
              radius: 16,
              color: isSelected ? colors.accentSoft : null,
              borderColor: isSelected ? colors.accent : null,
              glowColor: isSelected ? colors.accent : null,
              padding: EdgeInsets.symmetric(horizontal: l.dp(14)),
              onTap: () => _select(context, obd, entry.address),
              child: Row(
                children: [
                  Container(
                    width: l.dp(52),
                    height: l.dp(52),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.surfaceStrong.withValues(alpha: 0.55)
                          : colors.surfaceLayer,
                      borderRadius: BorderRadius.circular(l.dp(14)),
                      border: Border.all(color: colors.border, width: l.dp(1)),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      entry.address == null
                          ? 'assets/icons/x.svg'
                          : (entry.isLikelyObd
                                ? 'assets/icons/car.svg'
                                : 'assets/icons/smartphone.svg'),
                      size: l.dp(28),
                      color: isSelected ? colors.accent : colors.inkMuted,
                    ),
                  ),
                  SizedBox(width: l.dp(14)),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(22),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            height: 1.15,
                            letterSpacing: l.sp(-0.2),
                            color: colors.ink,
                          ),
                        ),
                        SizedBox(height: l.dp(2)),
                        Text(
                          entry.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(16),
                            fontWeight: FontWeight.w500,
                            fontVariations: const [FontVariation('wght', 500)],
                            color: isSelected ? colors.accent : colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected) ...[
                    SizedBox(width: l.dp(8)),
                    Container(
                      width: l.dp(30),
                      height: l.dp(30),
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        'assets/icons/check.svg',
                        size: l.dp(18),
                        color: colors.accentInk,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _select(
    BuildContext context,
    ObdController obd,
    String? address,
  ) async {
    await obd.selectAdapter(address);
    if (!context.mounted) return;
    if (obd.error != null) {
      _message(context, obd.error!);
      return;
    }
    Navigator.of(context).pop();
  }

  void _message(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _PickerEntry {
  const _PickerEntry({
    required this.address,
    required this.title,
    required this.subtitle,
    required this.isLikelyObd,
  });

  factory _PickerEntry.none() => const _PickerEntry(
    address: null,
    title: 'None',
    subtitle: 'Disconnect adapter',
    isLikelyObd: false,
  );

  factory _PickerEntry.device(BluetoothDeviceInfo device) => _PickerEntry(
    address: device.address,
    title: device.name,
    subtitle: device.address,
    isLikelyObd: device.isLikelyObd,
  );

  final String? address;
  final String title;
  final String subtitle;
  final bool isLikelyObd;
}
