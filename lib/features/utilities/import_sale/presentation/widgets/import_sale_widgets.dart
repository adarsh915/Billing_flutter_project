import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';

/// Legacy-inspired `SELECT FILE` row with `?` OS File Manager button and path field.
class ImportSaleFileBar extends StatefulWidget {
  const ImportSaleFileBar({
    super.key,
    required this.controller,
    required this.loading,
    required this.onPickFile,
    required this.onLoadPreview,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool loading;
  final VoidCallback onPickFile;
  final VoidCallback onLoadPreview;
  final VoidCallback onClear;

  @override
  State<ImportSaleFileBar> createState() => _ImportSaleFileBarState();
}

class _ImportSaleFileBarState extends State<ImportSaleFileBar> {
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

    return Wrap(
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
              width: constraints.maxWidth < 360 ? constraints.maxWidth : 360,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: posColors.fieldBackground,
                borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
                border: Border.all(
                  color: _focused ? posColors.accent : posColors.fieldBorder,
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
                    color: posColors.cancelIcon,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
        FilledButton.icon(
          onPressed: widget.loading ? null : widget.onLoadPreview,
          icon: const Icon(Icons.preview_rounded, size: 17),
          label: const Text('Load File [F5]'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(126, 34),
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
            minimumSize: const Size(106, 34),
            side: BorderSide(color: posColors.fieldBorder),
            foregroundColor: posColors.cardContent,
            textStyle: textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
