import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/display_controller.dart';
import '../../core/theme/accent_choice.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/theme_preference.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/cockpit_switch.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/subpage_shell.dart';
import '../home/launcher_controller.dart';
import 'home_buttons_screen.dart';

class GeneralSettingsScreen extends StatelessWidget {
  const GeneralSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final theme = context.watch<ThemeController>();
    final display = context.watch<DisplayController>();
    final launcher = context.watch<LauncherController>();

    return SubpageShell(
      title: 'General',
      subtitle: 'Home & display',
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 574,
            child: CockpitPanel(
              padding: EdgeInsets.all(l.dp(24)),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('Theme', style: _titleStyle(context, 30)),
                        const Spacer(),
                        Text(
                          theme.preference == ThemePreference.automatic
                              ? 'Auto schedule'
                              : (theme.preference == ThemePreference.dark
                                    ? 'Dark'
                                    : 'Light'),
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(21),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            color: colors.accent,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: l.dp(14)),
                    Row(
                      children: [
                        Expanded(
                          child: _ThemeChoiceCard(
                            label: 'Light',
                            iconAsset: 'assets/icons/sun.svg',
                            selected: theme.preference == ThemePreference.light,
                            onTap: () =>
                                theme.setPreference(ThemePreference.light),
                          ),
                        ),
                        SizedBox(width: l.dp(12)),
                        Expanded(
                          child: _ThemeChoiceCard(
                            label: 'Dark',
                            iconAsset: 'assets/icons/moon.svg',
                            selected: theme.preference == ThemePreference.dark,
                            onTap: () =>
                                theme.setPreference(ThemePreference.dark),
                          ),
                        ),
                        SizedBox(width: l.dp(12)),
                        Expanded(
                          child: _ThemeChoiceCard(
                            label: 'Auto',
                            iconAsset: 'assets/icons/clock.svg',
                            selected:
                                theme.preference == ThemePreference.automatic,
                            onTap: () =>
                                theme.setPreference(ThemePreference.automatic),
                          ),
                        ),
                      ],
                    ),
                    if (theme.preference == ThemePreference.automatic) ...[
                      SizedBox(height: l.dp(12)),
                      Row(
                        children: [
                          Expanded(
                            child: _SchedulePill(
                              label: 'Dark',
                              iconAsset: 'assets/icons/moon.svg',
                              time: _formatMinutes(
                                context,
                                theme.nightStartMinutes,
                              ),
                              onTap: () =>
                                  _pickTime(context, theme, start: true),
                            ),
                          ),
                          SizedBox(width: l.dp(12)),
                          Expanded(
                            child: _SchedulePill(
                              label: 'Light',
                              iconAsset: 'assets/icons/sun.svg',
                              time: _formatMinutes(
                                context,
                                theme.nightEndMinutes,
                              ),
                              onTap: () =>
                                  _pickTime(context, theme, start: false),
                            ),
                          ),
                        ],
                      ),
                    ],
                    SizedBox(height: l.dp(18)),
                    Divider(color: colors.border, thickness: l.dp(2)),
                    SizedBox(height: l.dp(18)),
                    Row(
                      children: [
                        Text('Accent color', style: _titleStyle(context, 30)),
                        const Spacer(),
                        Text(
                          theme.accent.label,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(21),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            color: colors.accent,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: l.dp(14)),
                    _AccentSelector(
                      selected: theme.accent,
                      onSelected: theme.setAccent,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: l.dp(16)),
          Expanded(
            flex: 540,
            child: CockpitPanel(
              padding: EdgeInsets.symmetric(
                horizontal: l.dp(24),
                vertical: l.dp(8),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _GeneralToggleRow(
                      iconAsset: 'assets/icons/clock.svg',
                      title: 'Keep screen awake',
                      subtitle: 'Prevent display sleep while driving',
                      child: CockpitSwitch(
                        value: display.keepScreenOn,
                        semanticsLabel: display.keepScreenOn
                            ? 'Allow the display to sleep'
                            : 'Prevent CarDash from sleeping',
                        onChanged: display.setKeepScreenOn,
                      ),
                    ),
                    const SettingsDividerSpacer(),
                    _GeneralToggleRow(
                      iconAsset: 'assets/icons/battery-charging.svg',
                      title: 'Show battery status',
                      subtitle: 'Battery level and charging bolt in top bar',
                      child: CockpitSwitch(
                        value: theme.showBattery,
                        semanticsLabel: theme.showBattery
                            ? 'Hide battery and charging status'
                            : 'Show battery and charging status',
                        onChanged: theme.setShowBattery,
                      ),
                    ),
                    const SettingsDividerSpacer(),
                    _GeneralActionRow(
                      iconAsset: 'assets/icons/layout-grid.svg',
                      title: 'Home buttons',
                      subtitle:
                          '${launcher.homeButtonCount} of ${LauncherController.maxHomeButtons} slots active',
                      trailing: CockpitButton(
                        label: 'Edit',
                        variant: CockpitButtonVariant.raised,
                        height: l.dp(68),
                        fontSize: l.sp(24),
                        padding: EdgeInsets.symmetric(horizontal: l.dp(24)),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const HomeButtonsScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SettingsDividerSpacer(),
                    _HomeRoleRow(launcher: launcher),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _titleStyle(BuildContext context, double size) {
    final l = context.layout;
    return TextStyle(
      fontFamily: 'Manrope',
      fontSize: l.sp(size),
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
      height: 1.1,
      color: context.colors.ink,
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    ThemeController controller, {
    required bool start,
  }) async {
    final minutes = start
        ? controller.nightStartMinutes
        : controller.nightEndMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      helpText: start ? 'Dark from' : 'Light from',
      builder: (pickerContext, child) {
        final theme = Theme.of(pickerContext);
        return Theme(
          data: theme.copyWith(
            textTheme: theme.textTheme.copyWith(
              headlineMedium: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 32,
              ),
              titleLarge: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: theme.colorScheme.surface,
              dialBackgroundColor: theme.colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null || !context.mounted) return;
    final newValue = picked.hour * 60 + picked.minute;
    await controller.setNightWindow(
      startMinutes: start ? newValue : controller.nightStartMinutes,
      endMinutes: start ? controller.nightEndMinutes : newValue,
    );
  }

  String _formatMinutes(BuildContext context, int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  }
}

class _ThemeChoiceCard extends StatelessWidget {
  const _ThemeChoiceCard({
    required this.label,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Theme ${label.toLowerCase()}',
      pressedScale: 0.97,
      child: Container(
        height: l.dp(128),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surfaceStrong,
          borderRadius: BorderRadius.circular(l.dp(16)),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
            width: l.dp(selected ? 2.5 : 2),
          ),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                iconAsset,
                size: l.dp(32),
                color: selected ? colors.accent : colors.ink,
              ),
              SizedBox(height: l.dp(10)),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(25),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  color: colors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SchedulePill extends StatelessWidget {
  const _SchedulePill({
    required this.label,
    required this.iconAsset,
    required this.time,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Pressable(
      onTap: onTap,
      semanticLabel: '$label from $time',
      pressedScale: 0.97,
      child: Container(
        height: l.dp(74),
        padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
        decoration: BoxDecoration(
          color: colors.surfaceStrong,
          borderRadius: BorderRadius.circular(l.dp(16)),
          border: Border.all(color: colors.borderStrong, width: l.dp(2)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(iconAsset, size: l.dp(26), color: colors.inkMuted),
              SizedBox(width: l.dp(10)),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(21),
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  color: colors.inkMuted,
                ),
              ),
              SizedBox(width: l.dp(12)),
              Text(
                time,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(25),
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  color: colors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentSelector extends StatelessWidget {
  const _AccentSelector({required this.selected, required this.onSelected});

  final AccentChoice selected;
  final ValueChanged<AccentChoice> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final brightness = Theme.of(context).brightness;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final choice in AccentChoice.values)
          Semantics(
            button: true,
            selected: choice == selected,
            label: '${choice.label} accent',
            child: Pressable(
              onTap: () => onSelected(choice),
              pressedScale: 0.94,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: l.dp(66),
                    height: l.dp(66),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: choice.accentFor(brightness),
                      border: Border.all(
                        color: choice == selected ? colors.ink : colors.border,
                        width: l.dp(choice == selected ? 3.5 : 2),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: choice == selected
                        ? Icon(
                            Icons.check_rounded,
                            size: l.dp(32),
                            color: choice.inkFor(brightness),
                          )
                        : null,
                  ),
                  SizedBox(height: l.dp(6)),
                  SizedBox(
                    width: l.dp(66),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        choice.label,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: l.sp(19),
                          fontWeight: choice == selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          fontVariations: [
                            FontVariation(
                              'wght',
                              choice == selected ? 700 : 600,
                            ),
                          ],
                          color: choice == selected
                              ? colors.ink
                              : colors.inkMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _GeneralToggleRow extends StatelessWidget {
  const _GeneralToggleRow({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String iconAsset;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: l.dp(20)),
      child: Row(
        children: [
          Container(
            width: l.dp(56),
            height: l.dp(56),
            decoration: BoxDecoration(
              color: colors.accentSoft,
              borderRadius: BorderRadius.circular(l.dp(12)),
              border: Border.all(color: colors.border),
            ),
            alignment: Alignment.center,
            child: AppIcon(iconAsset, size: l.dp(28), color: colors.accent),
          ),
          SizedBox(width: l.dp(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(26),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    height: 1.12,
                    color: colors.ink,
                  ),
                ),
                SizedBox(height: l.dp(3)),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(19),
                    height: 1.15,
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: l.dp(12)),
          child,
        ],
      ),
    );
  }
}

class _GeneralActionRow extends StatelessWidget {
  const _GeneralActionRow({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final String iconAsset;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: l.dp(20)),
      child: Row(
        children: [
          Container(
            width: l.dp(56),
            height: l.dp(56),
            decoration: BoxDecoration(
              color: colors.accentSoft,
              borderRadius: BorderRadius.circular(l.dp(12)),
              border: Border.all(color: colors.border),
            ),
            alignment: Alignment.center,
            child: AppIcon(iconAsset, size: l.dp(28), color: colors.accent),
          ),
          SizedBox(width: l.dp(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(26),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    height: 1.12,
                    color: colors.ink,
                  ),
                ),
                SizedBox(height: l.dp(3)),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(19),
                    height: 1.15,
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: l.dp(12)),
          trailing,
        ],
      ),
    );
  }
}

class _HomeRoleRow extends StatelessWidget {
  const _HomeRoleRow({required this.launcher});

  final LauncherController launcher;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final isDefault = launcher.isDefaultHome;
    final subtitle = launcher.defaultHomeKnown
        ? (isDefault ? 'CarDash is your home app' : 'Not set')
        : 'Checking…';
    return Padding(
      padding: EdgeInsets.symmetric(vertical: l.dp(20)),
      child: Row(
        children: [
          Container(
            width: l.dp(56),
            height: l.dp(56),
            decoration: BoxDecoration(
              color: colors.accentSoft,
              borderRadius: BorderRadius.circular(l.dp(12)),
              border: Border.all(color: colors.border),
            ),
            alignment: Alignment.center,
            child: AppIcon(
              'assets/icons/smartphone.svg',
              size: l.dp(28),
              color: colors.accent,
            ),
          ),
          SizedBox(width: l.dp(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Home app',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(26),
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 700)],
                    height: 1.12,
                    color: colors.ink,
                  ),
                ),
                SizedBox(height: l.dp(3)),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(19),
                    height: 1.15,
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                    color: isDefault ? colors.accent : colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: l.dp(12)),
          if (launcher.defaultHomeKnown && !isDefault)
            CockpitButton(
              label: 'Set as default',
              height: l.dp(68),
              fontSize: l.sp(22),
              padding: EdgeInsets.symmetric(horizontal: l.dp(22)),
              onTap: () async {
                final launched = await launcher.requestDefaultHome();
                if (!launched && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not open the home app settings.'),
                    ),
                  );
                }
              },
            )
          else if (isDefault)
            Container(
              height: l.dp(60),
              padding: EdgeInsets.symmetric(horizontal: l.dp(20)),
              decoration: BoxDecoration(
                color: colors.accentSoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.accent, width: l.dp(2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(
                    'assets/icons/check.svg',
                    size: l.dp(24),
                    color: colors.accent,
                  ),
                  SizedBox(width: l.dp(8)),
                  Text(
                    'Default',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: l.sp(22),
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                      color: colors.accent,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class SettingsDividerSpacer extends StatelessWidget {
  const SettingsDividerSpacer({super.key});

  @override
  Widget build(BuildContext context) => const Divider(height: 2, thickness: 2);
}
