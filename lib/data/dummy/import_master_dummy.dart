import '../../core/utils/money.dart';
import '../models/import_master.dart';

/// Sample Excel/CSV master sheets and realistic Indian POS rows per mode.
abstract final class ImportMasterDummy {
  static const Map<ImportMasterMode, List<String>> sampleFilesByMode = {
    ImportMasterMode.item: [
      r'C:\SmartServ\Imports\Items_Master_Dec2026.xlsx',
      r'D:\POS_Masters\Mithai_Bakery_Items.xls',
    ],
    ImportMasterMode.customer: [
      r'C:\SmartServ\Imports\Customers_Master.xlsx',
      r'D:\POS_Masters\Wholesale_Parties.csv',
    ],
    ImportMasterMode.combos: [
      r'C:\SmartServ\Imports\Festival_Combos.xlsx',
    ],
    ImportMasterMode.recipe: [
      r'C:\SmartServ\Imports\Kitchen_Recipe_BOM.xlsx',
    ],
  };

  static ImportMasterPreview previewFor(ImportMasterMode mode, String filePath) {
    return switch (mode) {
      ImportMasterMode.item => ImportMasterPreview(
          mode: mode,
          filePath: filePath,
          columns: const [
            'CODE',
            'ITEMNAME',
            'MRP',
            'SALE RATE',
            'GROUP1',
            'GROUP2',
            'GROUP3',
            'GST %',
          ],
          rows: [
            (
              id: 'ITM-100',
              cells: [
                '100',
                'Kaju Katli (1 Kg)',
                Money.format(110000),
                Money.format(104000),
                'Sweets',
                'Dry Fruit',
                'Counter-1',
                '5%',
              ],
            ),
            (
              id: 'ITM-101',
              cells: [
                '101',
                'Motichoor Laddu (1 Kg)',
                Money.format(56000),
                Money.format(52000),
                'Sweets',
                'Desi Ghee',
                'Counter-1',
                '5%',
              ],
            ),
            (
              id: 'ITM-102',
              cells: [
                '102',
                'Paneer Tikka Platter',
                Money.format(26000),
                Money.format(24000),
                'Restaurant',
                'Tandoor',
                'Kitchen-1',
                '5%',
              ],
            ),
            (
              id: 'ITM-103',
              cells: [
                '103',
                'Masala Dosa',
                Money.format(18000),
                Money.format(16000),
                'Restaurant',
                'South Indian',
                'Kitchen-2',
                '5%',
              ],
            ),
            (
              id: 'ITM-104',
              cells: [
                '104',
                'Cold Coffee (Large)',
                Money.format(12000),
                Money.format(11000),
                'Beverages',
                'Shake',
                'Bar',
                '18%',
              ],
            ),
          ],
          detailsByRowId: const {
            'ITM-100': 'GROUP4: Festive • GROUP5: Gift Box • HSN: 210690 • Opening Stock: 42 Kg',
            'ITM-101': 'GROUP4: Daily • GROUP5: Loose • HSN: 210690 • Opening Stock: 65 Kg',
            'ITM-102': 'GROUP4: Dine-In • GROUP5: Starter • HSN: 996331 • KOT Printer: Tandoor',
            'ITM-103': 'GROUP4: Dine-In • GROUP5: Tiffin • HSN: 996331 • KOT Printer: South',
            'ITM-104': 'GROUP4: Cafe • GROUP5: Cold • HSN: 220299 • KOT Printer: Beverages',
          },
        ),
      ImportMasterMode.customer => ImportMasterPreview(
          mode: mode,
          filePath: filePath,
          columns: const [
            'CODE',
            'CUSTOMER NAME',
            'MOBILE',
            'CITY',
            'GSTIN',
            'OPENING BAL',
          ],
          rows: [
            (
              id: 'C001',
              cells: [
                'C001',
                'Ramesh Gupta',
                '9837011223',
                'Agra',
                'URD',
                Money.format(0),
              ],
            ),
            (
              id: 'C002',
              cells: [
                'C002',
                'Agra Sweets Distributors',
                '9837044556',
                'Agra',
                '09AAACA1234B1Z5',
                Money.format(1450000),
              ],
            ),
            (
              id: 'C003',
              cells: [
                'C003',
                'Sharma Caterers & Events',
                '9837077889',
                'Mathura',
                '09AABCS9876K1Z2',
                Money.format(820000),
              ],
            ),
          ],
        ),
      ImportMasterMode.combos => ImportMasterPreview(
          mode: mode,
          filePath: filePath,
          columns: const [
            'COMBO CODE',
            'COMBO NAME',
            'ITEM CODE',
            'ITEM NAME',
            'QTY',
            'COMBO RATE',
            'GST %',
          ],
          rows: [
            (
              id: 'CMB-1',
              cells: [
                'CB01',
                'Diwali Mithai Hamper',
                '100',
                'Kaju Katli (500g)',
                '1',
                Money.format(79900),
                '5%',
              ],
            ),
            (
              id: 'CMB-2',
              cells: [
                'CB01',
                'Diwali Mithai Hamper',
                '101',
                'Motichoor Laddu (500g)',
                '1',
                Money.format(79900),
                '5%',
              ],
            ),
            (
              id: 'CMB-3',
              cells: [
                'CB02',
                'South Indian Lunch Combo',
                '103',
                'Masala Dosa + Filter Coffee',
                '1',
                Money.format(19900),
                '5%',
              ],
            ),
          ],
        ),
      ImportMasterMode.recipe => ImportMasterPreview(
          mode: mode,
          filePath: filePath,
          columns: const [
            'RECIPE CODE',
            'FINISHED ITEM',
            'RAW MATERIAL',
            'QTY',
            'UNIT',
            'COST',
          ],
          rows: [
            (
              id: 'RCP-1',
              cells: [
                'RC01',
                'Kaju Katli (1 Kg)',
                'Cashew Whole W320',
                '750',
                'GM',
                Money.format(64000),
              ],
            ),
            (
              id: 'RCP-2',
              cells: [
                'RCP-1',
                'Kaju Katli (1 Kg)',
                'Refined Sugar',
                '350',
                'GM',
                Money.format(1600),
              ],
            ),
            (
              id: 'RCP-3',
              cells: [
                'RC02',
                'Paneer Tikka Platter',
                'Malai Paneer',
                '250',
                'GM',
                Money.format(9500),
              ],
            ),
          ],
        ),
    };
  }
}
