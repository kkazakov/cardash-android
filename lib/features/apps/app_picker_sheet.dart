import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/overlay_sheet.dart';
import '../../data/models/app_entry.dart';
import '../../data/models/slot_assignment.dart';
import '../../data/models/slot_type.dart';
import '../home/launcher_controller.dart';

Future<void> showAppPicker(BuildContext context, SlotType slot) {
  return showHorizonOverlay<void>(context, (_) => AppPickerSheet(slot: slot));
}

class AppPickerSheet extends StatefulWidget {
  const AppPickerSheet({super.key, required this.slot});

  final SlotType slot;

  @override
  State<AppPickerSheet> createState() => _AppPickerSheetState();
}

class _AppPickerSheetState extends State<AppPickerSheet>
    with WidgetsBindingObserver {
  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<LauncherController>();
      if (!controller.isLoadingApps) controller.loadApps(force: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _search.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final launcher = context.read<LauncherController>();
      launcher.loadApps(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final launcher = context.watch<LauncherController>();
    final current = launcher.assignmentFor(widget.slot);
    final query = _query.trim().toLowerCase();
    final apps = launcher.apps
        .where(
          (app) => query.isEmpty || app.label.toLowerCase().contains(query),
        )
        .toList(growable: false);

    return CockpitPanel(
      radius: 24,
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
                      'Choose ${widget.slot.label.toLowerCase()} app',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(42),
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                        height: 1.06,
                        letterSpacing: l.sp(-1),
                        color: colors.ink,
                      ),
                    ),
                    SizedBox(height: l.dp(4)),
                    Text(
                      current == null
                          ? 'Pick any installed app · Tap to assign'
                          : 'Currently ${current.label} · Tap an app to assign',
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
              if (current != null) ...[
                CockpitButton(
                  label: 'Clear slot',
                  variant: CockpitButtonVariant.danger,
                  height: l.dp(80),
                  fontSize: l.sp(26),
                  onTap: () async {
                    await launcher.clearSlot(widget.slot);
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
                SizedBox(width: l.dp(12)),
              ],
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
          SizedBox(
            height: l.dp(76),
            child: TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(25),
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
                color: colors.ink,
              ),
              decoration: InputDecoration(
                hintText: 'Search apps…',
                hintStyle: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: l.sp(25),
                  fontWeight: FontWeight.w600,
                  color: colors.inkMuted,
                ),
                filled: true,
                fillColor: colors.surfaceStrong,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: l.dp(14)),
                  child: AppIcon(
                    'assets/icons/search.svg',
                    size: l.dp(30),
                    color: colors.inkMuted,
                  ),
                ),
                prefixIconConstraints: BoxConstraints(
                  minWidth: l.dp(58),
                  minHeight: l.dp(30),
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          size: l.dp(30),
                          color: colors.inkMuted,
                        ),
                      ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: l.dp(22),
                  vertical: l.dp(20),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(l.dp(16)),
                  borderSide: BorderSide(
                    color: colors.borderStrong,
                    width: l.dp(2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(l.dp(16)),
                  borderSide: BorderSide(
                    color: colors.accent,
                    width: l.dp(2.5),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: l.dp(16)),
          Expanded(child: _buildBody(context, launcher, apps, current)),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    LauncherController launcher,
    List<AppEntry> apps,
    SlotAssignment? current,
  ) {
    final colors = context.colors;
    final l = context.layout;
    if (apps.isEmpty && launcher.isLoadingApps) {
      return Center(
        child: SizedBox(
          width: l.dp(36),
          height: l.dp(36),
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: colors.accent,
          ),
        ),
      );
    }
    if (apps.isEmpty && launcher.appsError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Could not read installed apps.',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(28),
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation('wght', 700)],
                color: colors.ink,
              ),
            ),
            SizedBox(height: l.dp(16)),
            CockpitButton(
              label: 'Try again',
              height: l.dp(72),
              fontSize: l.sp(24),
              onTap: () => launcher.loadApps(force: true),
            ),
          ],
        ),
      );
    }
    if (apps.isEmpty) {
      return Center(
        child: Text(
          'No apps match “${_query.trim()}”.',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: l.sp(26),
            fontWeight: FontWeight.w600,
            fontVariations: const [FontVariation('wght', 600)],
            color: colors.inkMuted,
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
            mainAxisExtent: l.dp(156),
            crossAxisSpacing: l.dp(14),
            mainAxisSpacing: l.dp(14),
          ),
          itemCount: apps.length,
          itemBuilder: (context, index) {
            final app = apps[index];
            final selected =
                current != null &&
                current.packageName == app.packageName &&
                current.activityName == app.activityName;
            return CockpitPanel(
              raised: true,
              radius: 18,
              borderColor: selected ? colors.accent : colors.borderStrong,
              borderWidth: selected ? 3 : 2,
              color: selected ? colors.accentSoft : null,
              padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
              onTap: () async {
                await launcher.assign(widget.slot, app);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: Row(
                children: [
                  AppChip(
                    size: l.dp(74),
                    iconBytes: app.icon,
                    seed: app.packageName,
                  ),
                  SizedBox(width: l.dp(16)),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: l.sp(27),
                            fontWeight: FontWeight.w700,
                            fontVariations: const [FontVariation('wght', 700)],
                            height: 1.12,
                            color: colors.ink,
                          ),
                        ),
                        if (selected) ...[
                          SizedBox(height: l.dp(5)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: l.dp(10),
                              vertical: l.dp(3),
                            ),
                            decoration: BoxDecoration(
                              color: colors.accent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Current',
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: l.sp(17),
                                fontWeight: FontWeight.w700,
                                fontVariations: const [
                                  FontVariation('wght', 700),
                                ],
                                height: 1.1,
                                color: colors.accentInk,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: l.dp(10)),
                  if (selected)
                    Container(
                      width: l.dp(40),
                      height: l.dp(40),
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        'assets/icons/check.svg',
                        size: l.dp(24),
                        color: colors.accentInk,
                      ),
                    )
                  else
                    Container(
                      width: l.dp(40),
                      height: l.dp(40),
                      decoration: BoxDecoration(
                        color: colors.surfaceLayer,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.border),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        'assets/icons/chevron-right.svg',
                        size: l.dp(22),
                        color: colors.inkDim,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
