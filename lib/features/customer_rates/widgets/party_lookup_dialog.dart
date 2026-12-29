import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_data_table.dart';
import '../../../data/models/account.dart';

/// Modal party lookup dialog (`F2`) reusing [AppDataTable] for selecting a customer or supplier.
class PartyLookupDialog extends StatefulWidget {
  const PartyLookupDialog({
    super.key,
    required this.parties,
    this.initialSelectedId,
  });

  final List<Account> parties;
  final String? initialSelectedId;

  static Future<Account?> show(
    BuildContext context, {
    required List<Account> parties,
    String? initialSelectedId,
  }) {
    return showDialog<Account>(
      context: context,
      builder: (_) => PartyLookupDialog(
        parties: parties,
        initialSelectedId: initialSelectedId,
      ),
    );
  }

  @override
  State<PartyLookupDialog> createState() => _PartyLookupDialogState();
}

class _PartyLookupDialogState extends State<PartyLookupDialog> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedId;

  static const List<AppDataColumn> _columns = [
    AppDataColumn(label: 'Code', width: 76),
    AppDataColumn(label: 'Party Name', flex: 3),
    AppDataColumn(label: 'Group', flex: 2),
    AppDataColumn(label: 'City', width: 120),
  ];

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectedId ??
        (widget.parties.isNotEmpty ? widget.parties.first.id : null);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Account> _filtered() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.parties;
    return widget.parties.where((p) {
      return p.id.toLowerCase().contains(query) ||
          p.name.toLowerCase().contains(query) ||
          p.city.toLowerCase().contains(query) ||
          p.groupName.toLowerCase().contains(query);
    }).toList();
  }

  void _confirm(List<Account> filtered) {
    if (filtered.isEmpty) return;
    final match = filtered.firstWhere(
      (p) => p.id == _selectedId,
      orElse: () => filtered.first,
    );
    Navigator.of(context).pop(match);
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filtered();
    final size = MediaQuery.sizeOf(context);
    final dialogWidth = (size.width - AppSizes.spaceXxl * 2).clamp(300.0, 720.0);
    final dialogHeight =
        (size.height - AppSizes.spaceXxl * 3).clamp(320.0, 520.0);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.enter): () =>
            _confirm(filtered),
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(AppSizes.spaceLg),
        child: Container(
          width: dialogWidth,
          height: dialogHeight,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(AppSizes.masterCardRadius),
            border: Border.all(color: posColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: posColors.cardShadow.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: AppSizes.masterTitleBarHeight,
                color: posColors.headerBackground,
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
                child: Row(
                  children: [
                    Icon(
                      Icons.people_alt_rounded,
                      color: posColors.onHeader,
                      size: 22,
                    ),
                    const SizedBox(width: AppSizes.spaceMd),
                    Expanded(
                      child: Text(
                        'PARTY LOOK-UP',
                        style: textTheme.titleSmall?.copyWith(
                          color: posColors.onHeader,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    Material(
                      color: posColors.cancelIcon,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        child: SizedBox(
                          width: 30,
                          height: 28,
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: posColors.onHeader,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                color: posColors.softBlueBar,
                padding: const EdgeInsets.all(AppSizes.spaceMd),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: AppSizes.masterFieldHeight,
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _confirm(filtered),
                          textAlignVertical: TextAlignVertical.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Search party code, name, or city...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: posColors.accent,
                            ),
                            filled: true,
                            fillColor: posColors.fieldBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.spaceMd,
                              vertical: 8,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.masterFieldRadius,
                              ),
                              borderSide:
                                  BorderSide(color: posColors.fieldBorder),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.masterFieldRadius,
                              ),
                              borderSide: BorderSide(
                                color: posColors.accent,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceMd),
                    FilledButton(
                      onPressed:
                          filtered.isEmpty ? null : () => _confirm(filtered),
                      child: const Text('Select'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AppDataTable(
                  columns: _columns,
                  rows: [
                    for (final party in filtered)
                      AppDataRow(
                        id: party.id,
                        cells: [
                          party.id,
                          party.name,
                          party.groupName,
                          party.city,
                        ],
                      ),
                  ],
                  selectedId: _selectedId,
                  onSelect: (id) {
                    final picked = filtered.firstWhere(
                      (p) => p.id == id,
                      orElse: () => filtered.first,
                    );
                    Navigator.of(context).pop(picked);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
