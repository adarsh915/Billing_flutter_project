import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../data/models/import_master.dart';

/// `SELECT FILE` + `?` File Manager picker + 4 master mode radio selectors.
class ImportMasterControlsBar extends StatefulWidget {
  const ImportMasterControlsBar({
    super.key,
    required this.controller,
    required this.mode,
    required this.loading,
    required this.onPickFile,
    required this.onLoadPreview,
    required this.onClear,
    required this.onModeChanged,
  });

  final TextEditingController controller;
  final ImportMasterMode mode;
  final bool loading;
  final VoidCallback onPickFile;
  final VoidCallback onLoadPreview;
  final VoidCallback onClear;
  final ValueChanged<ImportMasterMode> onModeChanged;

  @override
  State<ImportMasterControlsBar> createState() =>
      _ImportMasterControlsBarState();
}

class _ImportMasterControlsBarState extends State<ImportMasterControlsBar> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSizes.spaceSm,
          runSpacing: AppSizes.spaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'SELECT FILE :',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: posColors.cardContent,
              ),
            ),
            SizedBox(
              width: 36,
              height: 34,
              child: Tooltip(
                message: 'Browse Excel / CSV File (F2)',
                child: FilledButton(
                  onPressed: widget.loading ? null : widget.onPickFile,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: posColors.addBg,
                    foregroundColor: posColors.addIcon,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.masterFieldRadius),
                      side: BorderSide(color: posColors.addIcon),
                    ),
                  ),
                  child: Text(
                    '?',
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: posColors.addIcon,
                    ),
                  ),
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _focusNode.requestFocus(),
                child: Container(
                  width: constraints.maxWidth < 330 ? constraints.maxWidth : 330,
                  height: 34,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceSm,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: posColors.fieldBackground,
                    borderRadius:
                        BorderRadius.circular(AppSizes.masterFieldRadius),
                    border: Border.all(
                      color:
                          _focused ? posColors.accent : posColors.fieldBorder,
                      width: _focused ? 1.4 : 1.0,
                    ),
                  ),
                  child: TextField(
                    focusNode: _focusNode,
                    controller: widget.controller,
                    onSubmitted: (_) => widget.onLoadPreview(),
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 1.15,
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: '*.XLS / *.XLSX / *.CSV',
                      hintStyle: textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            for (final option in ImportMasterMode.values)
              InkWell(
                onTap: widget.loading
                    ? null
                    : () => widget.onModeChanged(option),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                child: Container(
                  height: 34,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
                  decoration: BoxDecoration(
                    color: widget.mode == option
                        ? posColors.editBg
                        : colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: widget.mode == option
                          ? posColors.editIcon
                          : posColors.fieldBorder,
                      width: widget.mode == option ? 1.4 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.mode == option
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 16,
                        color: widget.mode == option
                            ? posColors.editIcon
                            : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSizes.spaceXs),
                      Flexible(
                        child: Text(
                          option.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: posColors.cardContent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            FilledButton.icon(
              onPressed: widget.loading ? null : widget.onLoadPreview,
              icon: const Icon(Icons.preview_rounded, size: 17),
              label: const Text('Load [F5]'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(106, 34),
                backgroundColor: posColors.editBg,
                foregroundColor: posColors.editIcon,
                textStyle: textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: widget.loading ? null : widget.onClear,
              icon: const Icon(Icons.cleaning_services_outlined, size: 16),
              label: const Text('Clear [F8]'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(98, 34),
                side: BorderSide(color: posColors.fieldBorder),
                foregroundColor: posColors.cardContent,
                textStyle: textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Toggle chip matching `Update Stock` and `Delete Previous Master`.
class ImportMasterToggleChip extends StatelessWidget {
  const ImportMasterToggleChip({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.destructiveTint = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool destructiveTint;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final activeBg = destructiveTint ? posColors.deleteBg : posColors.addBg;
    final activeFg =
        destructiveTint ? posColors.deleteIcon : posColors.addIcon;

    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
        decoration: BoxDecoration(
          color: value ? activeBg : colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(
            color: value ? activeFg : posColors.fieldBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              value
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 18,
              color: value ? activeFg : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSizes.spaceXs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: value ? activeFg : posColors.cardContent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
