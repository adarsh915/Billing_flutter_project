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
import '../../../../../data/models/group_setup.dart';
import '../../../widgets/utility_action_card.dart';
import '../providers/group_setup_provider.dart';

/// Group Setup screen (`Group 1..8` specifications) under Utilities (`/utilities/group-setup`).
class GroupSetupScreen extends ConsumerStatefulWidget {
  const GroupSetupScreen({super.key});

  @override
  ConsumerState<GroupSetupScreen> createState() => _GroupSetupScreenState();
}

class _GroupSetupScreenState extends ConsumerState<GroupSetupScreen> {
  final List<TextEditingController> _controllers =
      List.generate(8, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(8, (_) => FocusNode());

  GroupSetupConfig? _loaded;
  bool _dirty = false;
  bool _saving = false;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    for (final ctrl in _controllers) {
      ctrl.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (_syncing || _dirty) return;
    setState(() => _dirty = true);
  }

  void _syncFromConfig(GroupSetupConfig config) {
    _syncing = true;
    try {
      for (int i = 0; i < _controllers.length; i++) {
        _controllers[i].text = i < config.labels.length ? config.labels[i] : '';
      }
      _loaded = config;
      _dirty = false;
    } finally {
      _syncing = false;
    }
  }

  @override
  void dispose() {
    for (final ctrl in _controllers) {
      ctrl.removeListener(_onFieldChanged);
      ctrl.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _onSave() async {
    final base = _loaded;
    if (base == null || _saving) return;

    final updated = base.copyWith(
      labels: [for (final c in _controllers) c.text.trim()],
    );
    setState(() => _saving = true);
    try {
      final saved =
          await ref.read(groupSetupNotifierProvider.notifier).save(updated);
      if (!mounted) return;
      setState(() {
        _syncFromConfig(saved);
        _saving = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Group specifications saved.')),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Failed to save Group Setup.')),
        );
    }
  }

  Future<void> _onExit() async {
    if (_dirty) {
      final discard = await ConfirmDialog.show(
        context,
        title: 'Discard Unsaved Changes?',
        message: 'You have unsaved changes in Group Setup. Exit without saving?',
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final configAsync = ref.watch(groupSetupNotifierProvider);

    ref.listen<AsyncValue<GroupSetupConfig>>(
      groupSetupNotifierProvider,
      (_, next) {
        final value = next.value;
        if (value != null && _loaded == null) {
          setState(() => _syncFromConfig(value));
        }
      },
    );

    if (_loaded == null && configAsync.value != null) {
      _syncFromConfig(configAsync.value!);
    }

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.save: _onSave,
        MasterShortcuts.exit: _onExit,
      },
      child: Focus(
        child: ColoredBox(
          color: posColors.pageBackground,
          child: configAsync.when(
            loading: () =>
                const LoadingState(message: 'Loading Group Setup...'),
            error: (_, _) => ErrorState(
              message: 'Unable to load Group Setup configuration.',
              onRetry: () => ref.invalidate(groupSetupNotifierProvider),
            ),
            data: (_) => LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxHeight < 620;
                final fieldHeight = isCompact ? 32.0 : 36.0;
                final rowSpacing = isCompact ? 5.0 : 7.0;

                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.spaceMd),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Container(
                        padding: const EdgeInsets.all(AppSizes.spaceMd),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusCard),
                          border: Border.all(color: posColors.cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: posColors.cardShadow,
                              blurRadius: AppSizes.cardShadowBlur,
                              offset: const Offset(0, AppSizes.cardShadowOffsetY),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.spaceMd,
                              ),
                              decoration: BoxDecoration(
                                color: posColors.headerBackground,
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusSm),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.category_outlined,
                                    size: 19,
                                    color: posColors.onHeader,
                                  ),
                                  const SizedBox(width: AppSizes.spaceSm),
                                  Text(
                                    'GROUP SETUP',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: posColors.onHeader,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.spaceSm,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _dirty
                                          ? posColors.deleteBg
                                          : posColors.addBg,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusSm,
                                      ),
                                    ),
                                    child: Text(
                                      _dirty ? 'Unsaved Changes' : 'Saved',
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: _dirty
                                            ? posColors.deleteIcon
                                            : posColors.addIcon,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: isCompact ? 8 : AppSizes.spaceMd),
                            Text(
                              'Group Specifications :',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: posColors.cardContent,
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceXs),
                            Container(
                              padding: const EdgeInsets.all(AppSizes.spaceSm),
                              decoration: BoxDecoration(
                                color: posColors.pageBackground
                                    .withValues(alpha: 0.4),
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusSm),
                                border: Border.all(color: posColors.cardBorder),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (int i = 0; i < 8; i++) ...[
                                    if (i > 0) SizedBox(height: rowSpacing),
                                    _GroupSpecFieldRow(
                                      index: i + 1,
                                      controller: _controllers[i],
                                      focusNode: _focusNodes[i],
                                      height: fieldHeight,
                                      onSubmitted: () {
                                        if (i < 7) {
                                          _focusNodes[i + 1].requestFocus();
                                        } else {
                                          _onSave();
                                        }
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(height: isCompact ? 10 : AppSizes.spaceMd),
                            Row(
                              children: [
                                Expanded(
                                  child: UtilityActionCard(
                                    height: 76,
                                    iconSize: 26,
                                    icon: Icons.save_rounded,
                                    label: _saving ? 'Saving...' : 'Save',
                                    shortcut: 'F12',
                                    backgroundColor: posColors.editBg,
                                    foregroundColor: posColors.editIcon,
                                    onPressed: _saving ? null : _onSave,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.spaceMd),
                                Expanded(
                                  child: UtilityActionCard(
                                    height: 76,
                                    iconSize: 26,
                                    icon: Icons.cancel_rounded,
                                    label: 'Exit',
                                    shortcut: 'ESC',
                                    backgroundColor: posColors.cancelBg,
                                    foregroundColor: posColors.cancelIcon,
                                    onPressed: _onExit,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupSpecFieldRow extends StatefulWidget {
  const _GroupSpecFieldRow({
    required this.index,
    required this.controller,
    required this.focusNode,
    required this.height,
    required this.onSubmitted,
  });

  final int index;
  final TextEditingController controller;
  final FocusNode focusNode;
  final double height;
  final VoidCallback onSubmitted;

  @override
  State<_GroupSpecFieldRow> createState() => _GroupSpecFieldRowState();
}

class _GroupSpecFieldRowState extends State<_GroupSpecFieldRow> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted && _focused != widget.focusNode.hasFocus) {
      setState(() => _focused = widget.focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: widget.height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              'Group ${widget.index} :',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: posColors.cardContent,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceSm),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.focusNode.requestFocus(),
              child: Container(
                height: widget.height,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceSm,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: posColors.fieldBackground,
                  borderRadius:
                      BorderRadius.circular(AppSizes.masterFieldRadius),
                  border: Border.all(
                    color: _focused ? posColors.accent : posColors.fieldBorder,
                    width: _focused ? 1.4 : 1.0,
                  ),
                ),
                child: TextField(
                  focusNode: widget.focusNode,
                  controller: widget.controller,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: widget.index == 8
                      ? TextInputAction.done
                      : TextInputAction.next,
                  onSubmitted: (_) => widget.onSubmitted(),
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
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
            ),
          ),
        ],
      ),
    );
  }
}
