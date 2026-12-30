import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/shortcuts/master_shortcuts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../../../data/models/item_merging.dart';
import '../../../widgets/utility_action_card.dart';
import '../providers/item_merging_provider.dart';
import '../widgets/item_merging_widgets.dart';

/// Item Merging screen under Utilities (`/utilities/item-merging`).
class ItemMergingScreen extends ConsumerStatefulWidget {
  const ItemMergingScreen({super.key});

  @override
  ConsumerState<ItemMergingScreen> createState() => _ItemMergingScreenState();
}

class _ItemMergingScreenState extends ConsumerState<ItemMergingScreen> {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  Timer? _searchDebounce;

  MergeTargetSlot _activeSlot = MergeTargetSlot.oldTarget;
  MergeCandidate? _oldRecord;
  MergeCandidate? _newRecord;
  String? _highlightedHelpId;
  MergeExecutionResult? _lastResult;
  bool _merging = false;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      ref.read(itemMergingFilterProvider.notifier).setQuery(text);
    });
  }

  void _onSubmitSearch() {
    _searchDebounce?.cancel();
    ref.read(itemMergingFilterProvider.notifier).setQuery(_searchCtrl.text);
    final candidates =
        ref.read(itemMergingCandidatesProvider).value ?? const <MergeCandidate>[];
    if (candidates.isEmpty) {
      _searchFocus.requestFocus();
      return;
    }
    final match = candidates.where((c) => c.id == _highlightedHelpId).firstOrNull ??
        candidates.first;
    _pickCandidate(match);
    _searchFocus.requestFocus();
  }

  void _focusSlot(MergeTargetSlot slot) {
    setState(() => _activeSlot = slot);
    _searchFocus.requestFocus();
  }

  void _pickCandidate(MergeCandidate candidate) {
    setState(() {
      _lastResult = null;
      _highlightedHelpId = candidate.id;
      if (_activeSlot == MergeTargetSlot.oldTarget) {
        _oldRecord = candidate;
        _activeSlot = MergeTargetSlot.newTarget;
      } else {
        _newRecord = candidate;
      }
    });
  }

  void _switchMode(MergeEntityMode mode) {
    _searchDebounce?.cancel();
    _searchCtrl.clear();
    setState(() {
      _oldRecord = null;
      _newRecord = null;
      _highlightedHelpId = null;
      _lastResult = null;
      _activeSlot = MergeTargetSlot.oldTarget;
    });
    ref.read(itemMergingFilterProvider.notifier).setMode(mode);
  }

  Future<void> _onConfirm() async {
    final oldRec = _oldRecord;
    final newRec = _newRecord;
    if (oldRec == null || newRec == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please select both Old A/c and New A/c to merge.'),
          ),
        );
      return;
    }
    if (oldRec.id == newRec.id) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Old A/c and New A/c cannot be the same record.'),
          ),
        );
      return;
    }

    final mode = ref.read(itemMergingFilterProvider).mode;
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Confirm ${mode.label} Merge',
      message:
          'Merge "${oldRec.name}" (${oldRec.code}) into "${newRec.name}" (${newRec.code})?\nThis moves linked bills/stock and removes the duplicate.',
      confirmLabel: 'Confirm Merge',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _merging = true);
    try {
      final result = await ref.read(itemMergingRepositoryProvider).mergeRecords(
            mode: mode,
            oldRecord: oldRec,
            newRecord: newRec,
          );
      if (!mounted) return;
      ref.invalidate(itemMergingAllCandidatesProvider);
      setState(() {
        _merging = false;
        _oldRecord = null;
        _newRecord = null;
        _highlightedHelpId = null;
        _activeSlot = MergeTargetSlot.oldTarget;
        _lastResult = result;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Merged "${result.oldRecord.name}" into "${result.newRecord.name}".',
            ),
          ),
        );
    } catch (err) {
      if (!mounted) return;
      setState(() => _merging = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              err
                  .toString()
                  .replaceFirst('FormatException: ', '')
                  .replaceFirst('Bad state: ', ''),
            ),
          ),
        );
    }
  }

  void _onCancelOrExit() {
    if (_oldRecord != null || _newRecord != null) {
      setState(() {
        _oldRecord = null;
        _newRecord = null;
        _activeSlot = MergeTargetSlot.oldTarget;
      });
      return;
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

    final filter = ref.watch(itemMergingFilterProvider);
    final candidatesAsync = ref.watch(itemMergingCandidatesProvider);

    final leftPane = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSizes.spaceSm),
          decoration: BoxDecoration(
            color: posColors.pageBackground.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(color: posColors.cardBorder),
          ),
          child: Wrap(
            spacing: AppSizes.spaceSm,
            runSpacing: AppSizes.spaceXs,
            children: [
              for (final option in MergeEntityMode.values)
                InkWell(
                  onTap: () => _switchMode(option),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  child: Container(
                    height: 34,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
                    decoration: BoxDecoration(
                      color: filter.mode == option
                          ? posColors.editBg
                          : colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(
                        color: filter.mode == option
                            ? posColors.editIcon
                            : posColors.fieldBorder,
                        width: filter.mode == option ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          filter.mode == option
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 16,
                          color: filter.mode == option
                              ? posColors.editIcon
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSizes.spaceXs),
                        Text(
                          option.label,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: posColors.cardContent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.spaceMd),
        MergeAccountSlotRow(
          label: 'Old A/c',
          selected: _oldRecord,
          isActiveTarget: _activeSlot == MergeTargetSlot.oldTarget,
          mode: filter.mode,
          onFocusSlot: () => _focusSlot(MergeTargetSlot.oldTarget),
          onClear: () => setState(() => _oldRecord = null),
        ),
        const SizedBox(height: AppSizes.spaceSm),
        MergeAccountSlotRow(
          label: 'New A/c',
          selected: _newRecord,
          isActiveTarget: _activeSlot == MergeTargetSlot.newTarget,
          mode: filter.mode,
          onFocusSlot: () => _focusSlot(MergeTargetSlot.newTarget),
          onClear: () => setState(() => _newRecord = null),
        ),
        const SizedBox(height: AppSizes.spaceMd),
        MergeImpactCard(
          mode: filter.mode,
          oldRecord: _oldRecord,
          newRecord: _newRecord,
          lastResult: _lastResult,
        ),
        const SizedBox(height: AppSizes.spaceMd),
        Row(
          children: [
            Expanded(
              child: UtilityActionCard(
                height: 78,
                iconSize: 26,
                icon: Icons.merge_type_rounded,
                label: _merging ? 'Merging...' : 'Confirm',
                shortcut: 'F12',
                backgroundColor: posColors.addBg,
                foregroundColor: posColors.addIcon,
                onPressed: _merging ? null : _onConfirm,
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Expanded(
              child: UtilityActionCard(
                height: 78,
                iconSize: 26,
                icon: Icons.cancel_rounded,
                label: 'Cancel',
                shortcut: 'ESC',
                backgroundColor: posColors.cancelBg,
                foregroundColor: posColors.cancelIcon,
                onPressed: _onCancelOrExit,
              ),
            ),
          ],
        ),
      ],
    );

    final rightHelp = MergeHelpPanel(
      mode: filter.mode,
      activeSlot: _activeSlot,
      searchController: _searchCtrl,
      searchFocus: _searchFocus,
      withStockOnly: filter.withStockOnly,
      candidatesAsync: candidatesAsync,
      highlightedId: _highlightedHelpId,
      onSearchChanged: _onSearchChanged,
      onSubmitSearch: _onSubmitSearch,
      onWithStockChanged: (v) =>
          ref.read(itemMergingFilterProvider.notifier).setWithStockOnly(v),
      onSwitchSlot: (slot) => setState(() => _activeSlot = slot),
      onHighlight: (id) => setState(() => _highlightedHelpId = id),
      onPick: _pickCandidate,
      onClearSearch: () {
        _searchDebounce?.cancel();
        _searchCtrl.clear();
        ref.read(itemMergingFilterProvider.notifier).setQuery('');
        _searchFocus.requestFocus();
      },
      onRetry: () => ref.invalidate(itemMergingAllCandidatesProvider),
    );

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.lookup: () => _focusSlot(_activeSlot),
        MasterShortcuts.save: _onConfirm,
        MasterShortcuts.exit: _onCancelOrExit,
      },
      child: Focus(
        autofocus: true,
        child: ColoredBox(
          color: posColors.pageBackground,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spaceSm),
            child: Container(
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusCard),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceMd,
                    ),
                    decoration: BoxDecoration(
                      color: posColors.headerBackground,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.merge_rounded,
                          size: 19,
                          color: posColors.onHeader,
                        ),
                        const SizedBox(width: AppSizes.spaceSm),
                        Expanded(
                          child: Text(
                            'ITEM / ACCOUNT MERGING',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: posColors.onHeader,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 1060) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 38, child: leftPane),
                              const SizedBox(width: AppSizes.spaceMd),
                              Expanded(flex: 62, child: rightHelp),
                            ],
                          );
                        }
                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              leftPane,
                              const SizedBox(height: AppSizes.spaceMd),
                              SizedBox(height: 320, child: rightHelp),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
