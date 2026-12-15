import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_icon_image.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/cockpit_switch.dart';
import '../../core/widgets/subpage_shell.dart';
import '../../data/models/slot_assignment.dart';
import '../../data/models/slot_type.dart';
import '../apps/app_picker_sheet.dart';
import '../home/launcher_controller.dart';
import 'settings_widgets.dart';

class HomeButtonsScreen extends StatelessWidget {
  const HomeButtonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final launcher = context.watch<LauncherController>();

    return SubpageShell(
      title: 'Home buttons',
      subtitle:
          '${launcher.homeButtonCount} of ${LauncherController.maxHomeButtons} active',
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CockpitPanel(
              padding: EdgeInsets.symmetric(
                horizontal: l.dp(20),
                vertical: l.dp(6),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < SlotType.values.length; i++) ...[
                    if (i > 0) const SettingsDivider(),
                    _FixedSlotRow(slot: SlotType.values[i], launcher: launcher),
                  ],
                ],
              ),
            ),
            SizedBox(height: l.gap),
            CockpitPanel(
              padding: EdgeInsets.symmetric(
                horizontal: l.dp(20),
                vertical: l.dp(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: l.dp(12)),
                    child: Row(
                      children: [
                        Text(
                          'Pinned apps',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(24),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            letterSpacing: l.sp(-0.2),
                            color: colors.ink,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'All apps is always shown',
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
                  if (launcher.pinnedApps.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: l.dp(18)),
                      child: Text(
                        'Long-press any app in All apps to pin it here.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(17),
                          fontWeight: FontWeight.w500,
                          fontVariations: const [FontVariation('wght', 500)],
                          color: colors.inkMuted,
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < launcher.pinnedApps.length; i++) ...[
                      if (i > 0) const SettingsDivider(),
                      _PinnedRow(
                        assignment: launcher.pinnedApps[i],
                        launcher: launcher,
                      ),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FixedSlotRow extends StatelessWidget {
  const _FixedSlotRow({required this.slot, required this.launcher});

  final SlotType slot;
  final LauncherController launcher;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final assignment = launcher.assignmentFor(slot);
    final enabled = launcher.isSlotEnabled(slot);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: l.dp(12)),
      child: Row(
        children: [
          Opacity(
            opacity: enabled ? 1 : 0.45,
            child: SettingsIconChip(iconAsset: slot.iconAsset, accent: false),
          ),
          SizedBox(width: l.dp(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot.label,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(24),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    letterSpacing: l.sp(-0.2),
                    color: enabled ? colors.ink : colors.inkDim,
                  ),
                ),
                SizedBox(height: l.dp(3)),
                Text(
                  assignment?.label ?? 'Select app',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(17),
                    fontWeight: assignment == null
                        ? FontWeight.w600
                        : FontWeight.w500,
                    fontVariations: [
                      FontVariation('wght', assignment == null ? 600 : 500),
                    ],
                    color: assignment == null ? colors.accent : colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: l.dp(10)),
          CockpitButton(
            label: assignment == null ? 'Choose' : 'Change',
            variant: CockpitButtonVariant.raised,
            height: l.dp(52),
            fontSize: l.sp(18),
            padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
            enabled: enabled,
            onTap: () => showAppPicker(context, slot),
          ),
          SizedBox(width: l.dp(10)),
          CockpitSwitch(
            value: enabled,
            semanticsLabel: enabled
                ? 'Hide ${slot.label} on Home'
                : 'Show ${slot.label} on Home',
            onChanged: (value) async {
              final error = await launcher.setSlotEnabled(slot, value);
              if (error != null && context.mounted) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(error)));
              }
            },
          ),
        ],
      ),
    );
  }
}

class _PinnedRow extends StatelessWidget {
  const _PinnedRow({required this.assignment, required this.launcher});

  final SlotAssignment assignment;
  final LauncherController launcher;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final app = launcher.appForAssignment(assignment);
    final customIcon = assignment.iconAsset;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: l.dp(12)),
      child: Row(
        children: [
          Container(
            width: l.dp(48),
            height: l.dp(48),
            decoration: BoxDecoration(
              color: colors.surfaceLayer,
              borderRadius: BorderRadius.circular(l.dp(13)),
              border: Border.all(color: colors.border, width: l.dp(1.25)),
            ),
            alignment: Alignment.center,
            child: customIcon != null
                ? AppIcon(customIcon, size: l.dp(26), color: colors.ink)
                : AppIconImage(bytes: app?.icon, size: l.dp(34)),
          ),
          SizedBox(width: l.dp(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.label.isEmpty
                      ? assignment.packageName
                      : assignment.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(24),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    letterSpacing: l.sp(-0.2),
                    color: colors.ink,
                  ),
                ),
                SizedBox(height: l.dp(3)),
                Text(
                  'Pinned app',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(17),
                    fontWeight: FontWeight.w500,
                    fontVariations: const [FontVariation('wght', 500)],
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: l.dp(10)),
          CockpitButton(
            label: 'Remove',
            variant: CockpitButtonVariant.danger,
            height: l.dp(50),
            fontSize: l.sp(18),
            padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
            onTap: () => launcher.removePinnedApp(assignment),
          ),
        ],
      ),
    );
  }
}
