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
          columns: mode.previewColumns,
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
                'Festive',
                'Gift Box',
                'Box',
                'Retail',
                'Veg',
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
                'Daily',
                'Loose',
                'Kg',
                'Retail',
                'Veg',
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
                'Dine-In',
                'Starter',
                'Plate',
                'Fine Dine',
                'Veg',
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
                'Dine-In',
                'Tiffin',
                'Plate',
                'Quick Serve',
                'Veg',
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
                'Cafe',
                'Cold',
                'Cup',
                'Takeaway',
                'Veg',
                '18%',
              ],
            ),
          ],
          detailsByRowId: const {
            'ITM-100': 'HSN: 210690 • Opening Stock: 42 Kg • Rate: 5% GST',
            'ITM-101': 'HSN: 210690 • Opening Stock: 65 Kg • Rate: 5% GST',
            'ITM-102': 'HSN: 996331 • KOT Printer: Tandoor • Opening Stock: 28',
            'ITM-103': 'HSN: 996331 • KOT Printer: South • Opening Stock: 50',
            'ITM-104': 'HSN: 220299 • KOT Printer: Beverages • Rate: 18% GST',
          },
        ),
      ImportMasterMode.customer => ImportMasterPreview(
          mode: mode,
          filePath: filePath,
          columns: mode.previewColumns,
          rows: const [
            (
              id: 'C001',
              cells: [
                'C001',
                'Ramesh Gupta',
                'Retail Customer',
                '12 MG Road',
                'Sanjay Place',
                'Agra',
                '9837011223',
                'ramesh.gupta@example.com',
              ],
            ),
            (
              id: 'C002',
              cells: [
                'C002',
                'Agra Sweets Distributors',
                'Sundry Debtors',
                '45 Belanganj',
                'Near Mandi',
                'Agra',
                '9837044556',
                'accounts@agrasweets.in',
              ],
            ),
            (
              id: 'C003',
              cells: [
                'C003',
                'Sharma Caterers & Events',
                'Catering Party',
                '88 Krishna Nagar',
                'NH-2 Highway',
                'Mathura',
                '9837077889',
                'sharma.events@example.com',
              ],
            ),
          ],
        ),
      ImportMasterMode.combos => ImportMasterPreview(
          mode: mode,
          filePath: filePath,
          columns: mode.previewColumns,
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
              ],
            ),
          ],
        ),
      ImportMasterMode.recipe => ImportMasterPreview(
          mode: mode,
          filePath: filePath,
          columns: mode.previewColumns,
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
