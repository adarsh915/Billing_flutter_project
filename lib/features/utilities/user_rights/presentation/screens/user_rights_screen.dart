import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/shortcuts/master_shortcuts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../core/widgets/master/lookup_panel.dart';
import '../../../../../data/models/user_rights.dart';
import '../../../widgets/utility_action_card.dart';
import '../providers/user_rights_provider.dart';
import '../widgets/user_rights_module_card.dart';

/// User Rights screen under Utilities, hosted inside `PosShell`.
class UserRightsScreen extends ConsumerStatefulWidget {
  const UserRightsScreen({super.key});

  @override
  ConsumerState<UserRightsScreen> createState() => _UserRightsScreenState();
}

class _UserRightsScreenState extends ConsumerState<UserRightsScreen> {
  final _userCodeCtrl = TextEditingController();
  final _userCodeFocus = FocusNode();

  UserRightsProfile? _draft;
  String? _loadedUserId;
  bool _dirty = false;
  bool _saving = false;

  static const _helpShortcut = SingleActivator(LogicalKeyboardKey.f1);

  static const Map<String, IconData> _moduleIcons = {
    'pos': Icons.point_of_sale_rounded,
    'production': Icons.factory_outlined,
    'inventory': Icons.inventory_2_outlined,
    'fa': Icons.account_balance_outlined,
    'payroll': Icons.badge_outlined,
    'master': Icons.tune_rounded,
    'utility': Icons.build_circle_outlined,
  };

  @override
  void dispose() {
    _userCodeCtrl.dispose();
    _userCodeFocus.dispose();
    super.dispose();
  }

  void _syncFromLoaded(UserRightsProfile loaded) {
    _draft = loaded;
    _loadedUserId = loaded.userId;
    _dirty = false;
    _userCodeCtrl.text = loaded.userCode;
  }

  void _updateModule(
    UserRightsModule Function(UserRightsModule current) transform,
    String moduleId,
  ) {
    final current = _draft;
    if (current == null) return;
    setState(() {
      _draft = current.copyWith(
        modules: [
          for (final module in current.modules)
            if (module.id == moduleId) transform(module) else module,
        ],
      );
      _dirty = true;
    });
  }

  void _setAllRights(bool allowed) {
    final current = _draft;
    if (current == null) return;
    setState(() {
      _draft = current.copyWith(
        modules: [for (final m in current.modules) m.setAll(allowed)],
      );
      _dirty = true;
    });
  }

  Future<void> _switchUser(UserAccountSummary target) async {
    if (target.id == ref.read(selectedUserRightsIdProvider)) return;
    if (_dirty) {
      final discard = await ConfirmDialog.show(
        context,
        title: 'Discard Unsaved Changes?',
        message: 'Switch to ${target.code} (${target.name}) without saving?',
        confirmLabel: 'Switch User',
        destructive: true,
      );
      if (!discard || !mounted) return;
    }
    _loadedUserId = null;
    _draft = null;
    ref.read(selectedUserRightsIdProvider.notifier).select(target.id);
  }

  Future<void> _applyTypedUserCode(List<UserAccountSummary> users) async {
    final query = _userCodeCtrl.text.trim().toUpperCase();
    final match = users.where((u) => u.code.toUpperCase() == query).firstOrNull;
    if (match != null) {
      await _switchUser(match);
    } else {
      await _openUserLookup();
    }
  }

  Future<void> _openUserLookup() async {
    final users = await ref.read(userRightsUsersProvider.future);
    if (!mounted) return;
    String selectedId = ref.read(selectedUserRightsIdProvider);

    final chosenId = await showDialog<String>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: SizedBox(
          width: 520,
          height: 360,
          child: StatefulBuilder(
            builder: (context, setDialogState) => LookupPanel(
              title: 'LOOK-UP USER',
              selectedId: selectedId,
              autofocus: true,
              columns: const [
                AppDataColumn(label: 'User ID', width: 110),
                AppDataColumn(label: 'User Name', flex: 2),
                AppDataColumn(label: 'Role', flex: 1),
              ],
              rows: [
                for (final user in users)
                  AppDataRow(
                    id: user.id,
                    cells: [user.code, user.name, user.roleLabel],
                  ),
              ],
              onSelect: (id) => setDialogState(() => selectedId = id),
              onConfirm: (id) => Navigator.of(context).pop(id),
              onClose: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );

    if (chosenId != null && mounted) {
      final target = users.where((u) => u.id == chosenId).firstOrNull;
      if (target != null) {
        await _switchUser(target);
      }
    }
  }

  Future<void> _openHelpDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('User Rights Shortcuts & Help'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('F2 / ?  : Open User Look-Up and select a user account.'),
            SizedBox(height: 6),
            Text('Module Box (Y/N) : Toggle all permissions inside a module.'),
            SizedBox(height: 6),
            Text('Item Box (Y/N)   : Toggle an individual screen or action right.'),
            SizedBox(height: 6),
            Text('F12     : Save User Rights for the active user.'),
            SizedBox(height: 6),
            Text('ESC     : Exit User Rights screen.'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _onSave() async {
    final current = _draft;
    if (current == null || _saving) return;
    setState(() => _saving = true);
    try {
      final saved = await ref.read(userRightsProvider.notifier).save(current);
      if (!mounted) return;
      setState(() {
        _syncFromLoaded(saved);
        _saving = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('User rights saved for ${saved.userName}.')),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Failed to save user rights.')),
        );
    }
  }

  Future<void> _onExit() async {
    if (_dirty) {
      final discard = await ConfirmDialog.show(
        context,
        title: 'Discard Unsaved Changes?',
        message: 'You have unsaved changes in User Rights. Exit without saving?',
        confirmLabel: 'Discard',
        destructive: true,
      );
      if (!discard || !mounted) return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final rightsAsync = ref.watch(userRightsProvider);
    final users =
        ref.watch(userRightsUsersProvider).value ?? const <UserAccountSummary>[];

    ref.listen<AsyncValue<UserRightsProfile>>(userRightsProvider, (_, next) {
      final value = next.value;
      if (value != null && _loadedUserId != value.userId) {
        setState(() => _syncFromLoaded(value));
      }
    });

    final initial = rightsAsync.value;
    if (_draft == null && initial != null) {
      _syncFromLoaded(initial);
    }

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.lookup: _openUserLookup,
        _helpShortcut: _openHelpDialog,
        MasterShortcuts.save: _onSave,
        MasterShortcuts.exit: _onExit,
      },
      child: Focus(
        autofocus: true,
        child: ColoredBox(
          color: posColors.pageBackground,
          child: rightsAsync.when(
            loading: () =>
                const LoadingState(message: 'Loading User Rights...'),
            error: (_, _) => ErrorState(
              message: 'Unable to load User Rights configuration.',
              onRetry: () => ref.invalidate(userRightsProvider),
            ),
            data: (loaded) {
              final profile = _draft ?? loaded;
              final modulesById = {
                for (final module in profile.modules) module.id: module,
              };

              return LayoutBuilder(
                builder: (context, constraints) {
                  final metrics =
                      UserRightsMetrics.forHeight(constraints.maxHeight);

                  Widget scaledCard(String id) {
                    final module = modulesById[id]!;
                    return UserRightsModuleCard(
                      module: module,
                      metrics: metrics,
                      icon: _moduleIcons[id] ?? Icons.lock_outline_rounded,
                      onToggleModule: (allowed) =>
                          _updateModule((m) => m.setAll(allowed), id),
                      onTogglePermission: (key, allowed) => _updateModule(
                        (m) => m.setPermission(key, allowed),
                        id,
                      ),
                    );
                  }

                  final header = _UserRightsTopSection(
                    metrics: metrics,
                    profile: profile,
                    dirty: _dirty,
                    userCodeCtrl: _userCodeCtrl,
                    userCodeFocus: _userCodeFocus,
                    onSubmitCode: () => _applyTypedUserCode(users),
                    onOpenLookup: _openUserLookup,
                    onGrantAll: () => _setAllRights(true),
                    onRevokeAll: () => _setAllRights(false),
                    onOpenHelp: _openHelpDialog,
                  );

                  final actionsPanel = _UserRightsActionsPanel(
                    metrics: metrics,
                    saving: _saving,
                    onSave: _onSave,
                    onExit: _onExit,
                  );

                  if (constraints.maxWidth >= 1120) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceSm,
                        vertical: 2,
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceMd,
                          vertical: metrics.sectionGap == 6 ? 4 : AppSizes.spaceSm,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusCard),
                          border: Border.all(color: posColors.cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: posColors.cardShadow,
                              blurRadius: AppSizes.cardShadowBlur,
                              offset: const Offset(
                                0,
                                AppSizes.cardShadowOffsetY,
                              ),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            header,
                            SizedBox(height: metrics.sectionGap),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 22,
                                  child: scaledCard('pos'),
                                ),
                                const SizedBox(width: AppSizes.spaceSm),
                                Expanded(
                                  flex: 21,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      scaledCard('production'),
                                      SizedBox(height: metrics.sectionGap),
                                      scaledCard('inventory'),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSizes.spaceSm),
                                Expanded(
                                  flex: 19,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      scaledCard('fa'),
                                      SizedBox(height: metrics.sectionGap),
                                      scaledCard('payroll'),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSizes.spaceSm),
                                Expanded(
                                  flex: 19,
                                  child: scaledCard('master'),
                                ),
                                const SizedBox(width: AppSizes.spaceSm),
                                Expanded(
                                  flex: 19,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      scaledCard('utility'),
                                      SizedBox(height: metrics.sectionGap * 1.4),
                                      actionsPanel,
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Responsive stacked layout for tablet / narrow browser widths.
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSizes.spaceMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        const SizedBox(height: AppSizes.spaceMd),
                        for (final id in const [
                          'pos',
                          'production',
                          'inventory',
                          'fa',
                          'payroll',
                          'master',
                          'utility',
                        ]) ...[
                          scaledCard(id),
                          const SizedBox(height: AppSizes.spaceMd),
                        ],
                        actionsPanel,
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _UserRightsTopSection extends StatelessWidget {
  const _UserRightsTopSection({
    required this.metrics,
    required this.profile,
    required this.dirty,
    required this.userCodeCtrl,
    required this.userCodeFocus,
    required this.onSubmitCode,
    required this.onOpenLookup,
    required this.onGrantAll,
    required this.onRevokeAll,
    required this.onOpenHelp,
  });

  final UserRightsMetrics metrics;
  final UserRightsProfile profile;
  final bool dirty;
  final TextEditingController userCodeCtrl;
  final FocusNode userCodeFocus;
  final VoidCallback onSubmitCode;
  final VoidCallback onOpenLookup;
  final VoidCallback onGrantAll;
  final VoidCallback onRevokeAll;
  final VoidCallback onOpenHelp;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: metrics.bannerHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
          decoration: BoxDecoration(
            color: posColors.headerBackground,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          ),
          child: Row(
            children: [
              Icon(Icons.security_rounded, size: 18, color: posColors.onHeader),
              const SizedBox(width: AppSizes.spaceXs),
              Expanded(
                child: Text(
                  'USER RIGHTS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: metrics.fontSize + 0.5,
                    fontWeight: FontWeight.w800,
                    color: posColors.onHeader,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.spaceXs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceSm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: posColors.onHeader.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  '${profile.totalAllowed}/${profile.totalPermissions}',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: posColors.onHeader,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.spaceXs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceSm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: dirty ? posColors.deleteBg : posColors.addBg,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  dirty ? 'Unsaved Changes' : 'Saved',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: dirty ? posColors.deleteIcon : posColors.addIcon,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, barConstraints) {
            final codeInput = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'User id :',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: metrics.fontSize,
                    color: posColors.cardContent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: AppSizes.spaceSm),
                Container(
                  width: 100,
                  height: metrics.userBarHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceSm,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: posColors.fieldBackground,
                    borderRadius:
                        BorderRadius.circular(AppSizes.masterFieldRadius),
                    border: Border.all(color: posColors.fieldBorder),
                  ),
                  child: TextField(
                    controller: userCodeCtrl,
                    focusNode: userCodeFocus,
                    onSubmitted: (_) => onSubmitCode(),
                    textCapitalization: TextCapitalization.characters,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: metrics.fontSize,
                      height: 1.15,
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceXs),
                SizedBox(
                  width: 34,
                  height: metrics.userBarHeight,
                  child: Tooltip(
                    message: 'Look-Up User (F2)',
                    child: FilledButton(
                      onPressed: onOpenLookup,
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: posColors.headerBackground,
                        foregroundColor: posColors.onHeader,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.masterFieldRadius,
                          ),
                        ),
                      ),
                      child: Text(
                        '?',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: posColors.onHeader,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );

            final nameBox = InkWell(
              onTap: onOpenLookup,
              borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
              child: Container(
                height: metrics.userBarHeight,
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: posColors.fieldBackground,
                  borderRadius:
                      BorderRadius.circular(AppSizes.masterFieldRadius),
                  border: Border.all(color: posColors.fieldBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${profile.userName} (${profile.roleLabel})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: metrics.fontSize,
                          height: 1.15,
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: posColors.cardContent,
                    ),
                  ],
                ),
              ),
            );

            final actionBtns = [
              OutlinedButton.icon(
                onPressed: onGrantAll,
                icon: Icon(
                  Icons.done_all_rounded,
                  size: 16,
                  color: posColors.addIcon,
                ),
                label: const Text('Grant All'),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(0, metrics.userBarHeight),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  side: BorderSide(color: posColors.addIcon),
                  foregroundColor: posColors.cardContent,
                  textStyle: TextStyle(
                    fontSize: metrics.fontSize - 0.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: onRevokeAll,
                icon: Icon(
                  Icons.block_rounded,
                  size: 15,
                  color: posColors.cancelIcon,
                ),
                label: const Text('Clear All'),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(0, metrics.userBarHeight),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  side: BorderSide(color: posColors.cancelIcon),
                  foregroundColor: posColors.cardContent,
                  textStyle: TextStyle(
                    fontSize: metrics.fontSize - 0.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: onOpenHelp,
                icon: Icon(
                  Icons.help_outline_rounded,
                  size: 16,
                  color: posColors.accent,
                ),
                label: const Text('Help [F1]'),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(0, metrics.userBarHeight),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  side: BorderSide(color: posColors.fieldBorder),
                  foregroundColor: posColors.cardContent,
                  textStyle: TextStyle(
                    fontSize: metrics.fontSize - 0.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ];

            if (barConstraints.maxWidth >= 820) {
              return SizedBox(
                height: metrics.userBarHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    codeInput,
                    const SizedBox(width: AppSizes.spaceXs),
                    Expanded(child: nameBox),
                    const SizedBox(width: AppSizes.spaceSm),
                    actionBtns[0],
                    const SizedBox(width: AppSizes.spaceXs),
                    actionBtns[1],
                    const SizedBox(width: AppSizes.spaceXs),
                    actionBtns[2],
                  ],
                ),
              );
            }

            return Wrap(
              spacing: AppSizes.spaceXs,
              runSpacing: AppSizes.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                codeInput,
                SizedBox(
                  width: barConstraints.maxWidth,
                  child: nameBox,
                ),
                ...actionBtns,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _UserRightsActionsPanel extends StatelessWidget {
  const _UserRightsActionsPanel({
    required this.metrics,
    required this.saving,
    required this.onSave,
    required this.onExit,
  });

  final UserRightsMetrics metrics;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: UtilityActionCard(
                height: metrics.actionHeight,
                iconSize: 28,
                icon: Icons.save_rounded,
                label: saving ? 'Saving...' : 'Save',
                shortcut: 'F12',
                backgroundColor: posColors.editBg,
                foregroundColor: posColors.editIcon,
                onPressed: saving ? null : onSave,
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Expanded(
              child: UtilityActionCard(
                height: metrics.actionHeight,
                iconSize: 28,
                icon: Icons.cancel_rounded,
                label: 'Exit',
                shortcut: 'ESC',
                backgroundColor: posColors.cancelBg,
                foregroundColor: posColors.cancelIcon,
                onPressed: onExit,
              ),
            ),
          ],
        ),
        SizedBox(height: metrics.sectionGap),
        Container(
          padding: const EdgeInsets.all(AppSizes.spaceSm),
          decoration: BoxDecoration(
            color: posColors.deleteBg.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(
              color: posColors.deleteIcon.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'F2  --> Look-Up User',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: posColors.cardContent,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'F1  --> Help',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: posColors.cardContent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
