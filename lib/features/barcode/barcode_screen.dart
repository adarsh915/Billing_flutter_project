import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/item_help_dialog.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/master/master_action_button.dart';
import '../../core/widgets/master/master_scaffold.dart';
import '../../core/widgets/master/record_navigator.dart';
import '../../data/models/pos_item.dart';
import 'providers/barcode_provider.dart';
import 'widgets/barcode_form.dart';

/// Barcode Printing screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class BarcodeScreen extends ConsumerStatefulWidget {
  const BarcodeScreen({super.key});

  @override
  ConsumerState<BarcodeScreen> createState() => _BarcodeScreenState();
}

class _BarcodeScreenState extends ConsumerState<BarcodeScreen> {
  final TextEditingController _searchCodeController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _mrpController = TextEditingController();
  final TextEditingController _saleRateController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _bestBeforeController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController(text: '1');

  bool _addWeightToBarcode = false;
  DateTime _printDate = DateTime.now().toUtc();
  String? _loadedItemId;
  final Map<String, String> _generatedBarcodes = {};

  @override
  void dispose() {
    _searchCodeController.dispose();
    _barcodeController.dispose();
    _itemNameController.dispose();
    _codeController.dispose();
    _weightController.dispose();
    _mrpController.dispose();
    _saleRateController.dispose();
    _ingredientsController.dispose();
    _bestBeforeController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  void _populateFromItem(PosItem? item) {
    if (item == null) {
      _searchCodeController.clear();
      _barcodeController.clear();
      _itemNameController.clear();
      _codeController.clear();
      _weightController.clear();
      _mrpController.clear();
      _saleRateController.clear();
      _ingredientsController.clear();
      _bestBeforeController.clear();
      _qtyController.text = '1';
      _loadedItemId = null;
      return;
    }

    _searchCodeController.text = item.id;
    _barcodeController.text = _generatedBarcodes[item.id] ?? '';
    _itemNameController.text = item.name;
    _codeController.text = item.id;
    _weightController.text = item.weight;
    _mrpController.text = Money.toInputString(item.mrpPaise);
    _saleRateController.text = Money.toInputString(item.saleRatePaise);
    _ingredientsController.text = item.ingredient;
    _bestBeforeController.text =
        item.expiryApplied ? '${item.validityDays} Days' : '';
    _qtyController.text = '1';
    _loadedItemId = item.id;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _onSelectItem(PosItem item) {
    ref.read(selectedBarcodeItemIdProvider.notifier).select(item.id);
    setState(() => _populateFromItem(item));
  }

  Future<void> _openItemHelp(List<PosItem> items, PosItem? selected) async {
    final chosen = await ItemHelpDialog.show(
      context,
      items: items,
      initialSelectedId: selected?.id,
      onPrint: (item) => _showMessage(
        'Queued barcode print for ${item.name} (${item.id}).',
      ),
    );
    if (chosen != null && mounted) {
      _onSelectItem(chosen);
    }
  }

  void _onSearchCodeSubmitted(List<PosItem> items, String raw) {
    final query = raw.trim().toLowerCase();
    if (query.isEmpty) {
      _openItemHelp(items, ref.read(selectedBarcodeItemProvider));
      return;
    }

    for (final item in items) {
      if (item.id.toLowerCase() == query ||
          item.name.toLowerCase().contains(query)) {
        _onSelectItem(item);
        return;
      }
    }
    _showMessage('No item found for "$raw".');
  }

  void _onGenerateBarcode() {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      _showMessage('Select an item first.');
      return;
    }
    final generated = generateDummyBarcode(
      code,
      weight: _weightController.text,
      includeWeight: _addWeightToBarcode,
    );
    setState(() {
      _generatedBarcodes[code] = generated;
      _barcodeController.text = generated;
    });
    _showMessage('Generated barcode: $generated');
  }

  void _onGenerateAllBarcodes(List<PosItem> items) {
    var count = 0;
    for (final item in items) {
      if (!_generatedBarcodes.containsKey(item.id)) {
        _generatedBarcodes[item.id] = generateDummyBarcode(
          item.id,
          weight: item.weight,
          includeWeight: _addWeightToBarcode,
        );
        count++;
      }
    }
    final selected = ref.read(selectedBarcodeItemProvider);
    if (selected != null) {
      setState(
        () => _barcodeController.text = _generatedBarcodes[selected.id] ?? '',
      );
    }
    _showMessage('Generated barcodes for $count item(s).');
  }

  void _onPrintBarcode({required bool receiptPrinter}) {
    final itemName = _itemNameController.text.trim();
    if (itemName.isEmpty) {
      _showMessage('Select an item before printing.');
      return;
    }
    final qty = int.tryParse(_qtyController.text.trim()) ?? 1;
    final target = receiptPrinter ? 'receipt printer' : 'barcode printer';
    _showMessage('Sent $qty label(s) of $itemName to $target.');
  }

  void _onExit() {
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(barcodeItemsProvider);
    final selected = ref.watch(selectedBarcodeItemProvider);

    return itemsAsync.when(
      loading: () => const LoadingState(message: 'Loading barcode items...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load items for barcode printing.',
        onRetry: () => ref.invalidate(barcodeItemsProvider),
      ),
      data: (items) {
        if (_loadedItemId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() => _populateFromItem(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : items.indexWhere((item) => item.id == selected.id);

        final formBody = items.isEmpty
            ? const EmptyState(
                title: 'No items available',
                subtitle: 'Add items in Item Master to print barcodes.',
                icon: Icons.qr_code_2_outlined,
              )
            : BarcodeForm(
                searchCodeController: _searchCodeController,
                barcodeController: _barcodeController,
                itemNameController: _itemNameController,
                codeController: _codeController,
                weightController: _weightController,
                mrpController: _mrpController,
                saleRateController: _saleRateController,
                ingredientsController: _ingredientsController,
                bestBeforeController: _bestBeforeController,
                qtyController: _qtyController,
                addWeightToBarcode: _addWeightToBarcode,
                printDate: _printDate,
                onOpenItemHelp: () => _openItemHelp(items, selected),
                onSearchCodeSubmitted: (value) =>
                    _onSearchCodeSubmitted(items, value),
                onAddWeightChanged: (value) =>
                    setState(() => _addWeightToBarcode = value),
                onDateChanged: (picked) => setState(() => _printDate = picked),
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () => _openItemHelp(items, selected),
            MasterShortcuts.exit: _onExit,
          },
          child: Focus(
            autofocus: true,
            child: MasterScaffold(
              titleIcon: Icons.qr_code_2_rounded,
              title: 'Barcode Printing',
              subtitle: 'Print Barcodes',
              formBody: formBody,
              actions: [
                _BarcodeActionButton(
                  icon: Icons.print_rounded,
                  label: 'Print Barcode on\nBarcode Printer',
                  onPressed: () => _onPrintBarcode(receiptPrinter: false),
                ),
                _BarcodeActionButton(
                  icon: Icons.qr_code_2_rounded,
                  label: 'Generate Barcode on\nBarcode Printer',
                  onPressed: _onGenerateBarcode,
                ),
                _BarcodeActionButton(
                  icon: Icons.receipt_long_rounded,
                  label: 'Print Barcode on\nReceipt Printer',
                  onPressed: () => _onPrintBarcode(receiptPrinter: true),
                ),
                _BarcodeActionButton(
                  icon: Icons.auto_awesome_motion_rounded,
                  label: 'Generate All Barcode\non Barcode Printer',
                  onPressed: () => _onGenerateAllBarcodes(items),
                ),
              ],
              navigator: RecordNavigator(
                enabled: items.isNotEmpty,
                onFirst:
                    currentIndex > 0 ? () => _onSelectItem(items.first) : null,
                onPrev: currentIndex > 0
                    ? () => _onSelectItem(items[currentIndex - 1])
                    : null,
                onNext: currentIndex >= 0 && currentIndex < items.length - 1
                    ? () => _onSelectItem(items[currentIndex + 1])
                    : null,
                onLast: currentIndex >= 0 && currentIndex < items.length - 1
                    ? () => _onSelectItem(items.last)
                    : null,
              ),
              exitButton: MasterActionButton(
                icon: Icons.exit_to_app_rounded,
                label: 'Exit',
                shortcut: 'ESC',
                variant: MasterActionVariant.exit,
                compactHorizontal: true,
                onPressed: _onExit,
              ),
              isLookupOpen: false,
              onDismissLookup: () {},
              lookupPanel: const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}

class _BarcodeActionButton extends StatelessWidget {
  const _BarcodeActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final borderRadius = BorderRadius.circular(AppSizes.radiusCard);

    return SizedBox(
      width: AppSizes.masterActionButtonWidth,
      height: 68,
      child: Material(
        color: posColors.editBg,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: posColors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          hoverColor: posColors.cardHoverBackground,
          borderRadius: borderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
            child: Row(
              children: [
                Icon(icon, size: 28, color: posColors.cardContent),
                const SizedBox(width: AppSizes.spaceSm),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: posColors.cardContent,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
