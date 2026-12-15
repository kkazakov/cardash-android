import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/overlay_sheet.dart';
import '../../core/widgets/pressable.dart';
import '../../data/models/slot_assignment.dart';
import 'launcher_controller.dart';
import 'style_icon_choices.dart';

Future<void> showPinnedAppMenu(
  BuildContext context,
  SlotAssignment assignment,
) async {
  await showHorizonOverlay<void>(
    context,
    (_) => _PinnedAppMenu(assignment: assignment),
  );
}

class _PinnedAppMenu extends StatelessWidget {
  const _PinnedAppMenu({required this.assignment});

  final SlotAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final launcher = context.read<LauncherController>();
    final app = launcher.appForAssignment(assignment);
    final title = assignment.label.isEmpty
        ? assignment.packageName
        : assignment.label;

    Future<void> closeThen(Future<void> Function() action) async {
      Navigator.of(context).pop();
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!context.mounted) return;
      await action();
    }

    return CockpitPanel(
      radius: 34,
      borderColor: colors.borderBright,
      borderWidth: 2.5,
      padding: EdgeInsets.all(l.dp(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (assignment.iconAsset != null)
                Container(
                  width: l.dp(76),
                  height: l.dp(76),
                  decoration: BoxDecoration(
                    color: colors.surfaceLayer,
                    borderRadius: BorderRadius.circular(l.dp(22)),
                    border: Border.all(color: colors.border),
                  ),
                  alignment: Alignment.center,
                  child: AppIcon(
                    assignment.iconAsset!,
                    size: l.dp(40),
                    color: colors.ink,
                  ),
                )
              else
                AppChip(
                  size: l.dp(76),
                  iconBytes: app?.icon,
                  seed: assignment.packageName,
                ),
              SizedBox(width: l.dp(20)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(42),
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        height: 1.06,
                        letterSpacing: l.sp(-1),
                        color: colors.ink,
                      ),
                    ),
                    SizedBox(height: l.dp(4)),
                    Text(
                      'Home shortcut',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(21),
                        fontWeight: FontWeight.w600,
                        fontVariations: const [FontVariation('wght', 600)],
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: l.dp(16)),
              CockpitButton(
                label: 'Close',
                iconAsset: 'assets/icons/x.svg',
                variant: CockpitButtonVariant.raised,
                height: l.dp(80),
                fontSize: l.sp(26),
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          SizedBox(height: l.dp(20)),
          Divider(color: colors.border, thickness: l.dp(2)),
          SizedBox(height: l.dp(12)),
          _MenuAction(
            iconAsset: 'assets/icons/pencil.svg',
            title: 'Rename',
            onTap: () => closeThen(() async {
              final name = await _showRenameDialog(context, assignment);
              if (name != null) {
                await launcher.renamePinnedApp(assignment, name);
              }
            }),
          ),
          _MenuAction(
            iconAsset: 'assets/icons/image.svg',
            title: 'Change icon',
            onTap: () =>
                closeThen(() => showPinnedIconPicker(context, assignment)),
          ),
          _MenuAction(
            iconAsset: 'assets/icons/delete.svg',
            title: 'Remove',
            danger: true,
            onTap: () => closeThen(() async {
              await launcher.removePinnedApp(assignment);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        '${assignment.label.isEmpty ? 'App' : assignment.label} moved off Home',
                      ),
                    ),
                  );
              }
            }),
          ),
        ],
      ),
    );
  }
}

Future<String?> _showRenameDialog(
  BuildContext context,
  SlotAssignment assignment,
) {
  return showDialog<String>(
    context: context,
    barrierColor: const Color(0xB3000000),
    builder: (_) => _RenameDialog(assignment: assignment),
  );
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.assignment});

  final SlotAssignment assignment;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.assignment.label,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.all(l.dp(24)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: l.dp(620)),
        child: CockpitPanel(
          radius: 32,
          borderColor: colors.borderBright,
          borderWidth: 2.5,
          padding: EdgeInsets.all(l.dp(26)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Rename shortcut',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(36),
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  color: colors.ink,
                ),
              ),
              SizedBox(height: l.dp(6)),
              Text(
                'Only the Home label changes.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(21),
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                  color: colors.inkMuted,
                ),
              ),
              SizedBox(height: l.dp(18)),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLength: 32,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(26),
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                  color: colors.ink,
                ),
                decoration: InputDecoration(
                  hintText: 'Home label',
                  filled: true,
                  fillColor: colors.surfaceStrong,
                  counterStyle: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(17),
                    color: colors.inkMuted,
                  ),
                ),
              ),
              SizedBox(height: l.dp(16)),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CockpitButton(
                    label: 'Cancel',
                    variant: CockpitButtonVariant.raised,
                    height: l.dp(72),
                    fontSize: l.sp(24),
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(width: l.dp(12)),
                  CockpitButton(
                    label: 'Save',
                    height: l.dp(72),
                    fontSize: l.sp(24),
                    onTap: _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showPinnedIconPicker(
  BuildContext context,
  SlotAssignment assignment,
) {
  return showHorizonOverlay<void>(
    context,
    (_) => _PinnedIconPicker(assignment: assignment),
  );
}

class _PinnedIconPicker extends StatelessWidget {
  const _PinnedIconPicker({required this.assignment});

  final SlotAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final selectedAsset = assignment.iconAsset;
    return CockpitPanel(
      radius: 34,
      borderColor: colors.borderBright,
      borderWidth: 2.5,
      padding: EdgeInsets.all(l.dp(24)),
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
                      'Change icon',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(42),
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        height: 1.06,
                        letterSpacing: l.sp(-1),
                        color: colors.ink,
                      ),
                    ),
                    SizedBox(height: l.dp(4)),
                    Text(
                      'Choose a stylized icon for ${assignment.label}.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(21),
                        fontWeight: FontWeight.w600,
                        fontVariations: const [FontVariation('wght', 600)],
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: l.dp(16)),
              CockpitButton(
                label: 'Close',
                iconAsset: 'assets/icons/x.svg',
                variant: CockpitButtonVariant.raised,
                height: l.dp(80),
                fontSize: l.sp(26),
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          SizedBox(height: l.dp(18)),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 900 ? 3 : 2;
                return GridView.builder(
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisExtent: l.dp(146),
                    crossAxisSpacing: l.dp(14),
                    mainAxisSpacing: l.dp(14),
                  ),
                  itemCount: styleIconChoices.length + 1,
                  itemBuilder: (context, index) {
                    final isDefault = index == 0;
                    final choice = isDefault
                        ? null
                        : styleIconChoices[index - 1];
                    final asset = isDefault
                        ? 'assets/icons/app-window.svg'
                        : choice!.asset;
                    final label = isDefault ? 'Default' : choice!.label;
                    final selected = isDefault
                        ? !assignment.hasCustomIcon
                        : selectedAsset == asset;
                    return CockpitPanel(
                      raised: true,
                      radius: 24,
                      borderColor: selected
                          ? colors.accent
                          : colors.borderStrong,
                      borderWidth: selected ? 3 : 2,
                      color: selected ? colors.accentSoft : null,
                      padding: EdgeInsets.all(l.dp(12)),
                      onTap: () async {
                        final launcher = context.read<LauncherController>();
                        await launcher.setPinnedIcon(
                          assignment,
                          isDefault ? null : asset,
                        );
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppIcon(
                            asset,
                            size: l.dp(56),
                            color: selected ? colors.accent : colors.ink,
                          ),
                          SizedBox(height: l.dp(12)),
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: l.sp(24),
                              fontWeight: FontWeight.w800,
                              fontVariations: const [
                                FontVariation('wght', 800),
                              ],
                              color: selected ? colors.accent : colors.ink,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuAction extends StatelessWidget {
  const _MenuAction({
    required this.iconAsset,
    required this.title,
    required this.onTap,
    this.danger = false,
  });

  final String iconAsset;
  final String title;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final color = danger ? colors.danger : colors.ink;
    return Pressable(
      onTap: onTap,
      semanticLabel: title,
      pressedScale: 0.985,
      child: SizedBox(
        height: l.dp(96),
        child: Row(
          children: [
            Container(
              width: l.dp(64),
              height: l.dp(64),
              decoration: BoxDecoration(
                color: danger ? colors.dangerSoft : colors.surfaceLayer,
                borderRadius: BorderRadius.circular(l.dp(18)),
                border: Border.all(
                  color: danger
                      ? colors.danger.withValues(alpha: 0.35)
                      : colors.border,
                ),
              ),
              alignment: Alignment.center,
              child: AppIcon(
                iconAsset,
                size: l.dp(36),
                color: danger ? colors.danger : colors.inkMuted,
              ),
            ),
            SizedBox(width: l.dp(18)),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(28),
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  color: color,
                ),
              ),
            ),
            AppIcon(
              'assets/icons/chevron-right.svg',
              size: l.dp(26),
              color: danger
                  ? colors.danger.withValues(alpha: 0.7)
                  : colors.inkDim,
            ),
          ],
        ),
      ),
    );
  }
}
