import '../models/menu_action.dart';
import '../models/top_menu_item.dart';

/// Static dummy data for the POS home screen navigation menus and action toolbar.
abstract final class HomeMenuDummy {
  static const List<TopMenuItem> topMenuItems = [
    TopMenuItem(
      id: 'pos',
      label: 'POS',
      sections: [
        MenuSection(
          id: 'pos_operations',
          title: 'Operations',
          items: [
            MenuSubItem(
              id: 'pos_order',
              label: 'Order',
              icon: MenuSubIcon.receiptLong,
            ),
            MenuSubItem(
              id: 'pos_bill',
              label: 'Bill',
              icon: MenuSubIcon.pointOfSale,
            ),
            MenuSubItem(
              id: 'pos_proforma_invoice',
              label: 'Proforma Invoice',
              icon: MenuSubIcon.description,
            ),
            MenuSubItem(
              id: 'pos_sale_bardana',
              label: 'Sale Bardana',
              icon: MenuSubIcon.inventory,
            ),
            MenuSubItem(
              id: 'pos_sale_return',
              label: 'Sale Return',
              icon: MenuSubIcon.assignmentReturn,
            ),
            MenuSubItem(
              id: 'pos_bill_reprint',
              label: 'Bill Reprint',
              icon: MenuSubIcon.print,
            ),
            MenuSubItem(
              id: 'pos_cash_drawer_report',
              label: 'Cash Drawer Report',
              icon: MenuSubIcon.accountBalanceWallet,
            ),
            MenuSubItem(
              id: 'pos_z_report',
              label: 'Z Report',
              icon: MenuSubIcon.summarize,
            ),
            MenuSubItem(
              id: 'pos_rate_change',
              label: 'Rate Change',
              icon: MenuSubIcon.priceChange,
            ),
            MenuSubItem(
              id: 'pos_item_list',
              label: 'Item List',
              icon: MenuSubIcon.listAlt,
            ),
          ],
        ),
        MenuSection(
          id: 'pos_sales_reports',
          title: 'Sales Reports',
          items: [
            MenuSubItem(
              id: 'pos_item_sales_report',
              label: 'Item Sales Report',
              icon: MenuSubIcon.barChart,
            ),
            MenuSubItem(
              id: 'pos_bill_summary',
              label: 'Bill Summary',
              icon: MenuSubIcon.receipt,
            ),
            MenuSubItem(
              id: 'pos_time_sale_report',
              label: 'Time Sale Report',
              icon: MenuSubIcon.schedule,
            ),
            MenuSubItem(
              id: 'pos_group_wise_sale_report',
              label: 'Group Wise Sale Report',
              icon: MenuSubIcon.category,
            ),
            MenuSubItem(
              id: 'pos_group_item_wise_report',
              label: 'Group / Item Wise Report',
              icon: MenuSubIcon.listAlt,
            ),
            MenuSubItem(
              id: 'pos_fast_slow_moving',
              label: 'Fast / Slow Moving Item Report',
              icon: MenuSubIcon.trendingUp,
            ),
            MenuSubItem(
              id: 'pos_customer_sale_report',
              label: 'Customer Sale Report',
              icon: MenuSubIcon.person,
            ),
            MenuSubItem(
              id: 'pos_salesman_report',
              label: 'Salesman Report',
              icon: MenuSubIcon.badge,
            ),
          ],
        ),
        MenuSection(
          id: 'pos_other_reports',
          title: 'Order & Tax Reports',
          items: [
            MenuSubItem(
              id: 'pos_order_report',
              label: 'Order Report',
              icon: MenuSubIcon.shoppingBag,
            ),
            MenuSubItem(
              id: 'pos_return_kot_order_report',
              label: 'Return KOT / Order Report',
              icon: MenuSubIcon.assignmentReturn,
            ),
            MenuSubItem(
              id: 'pos_item_wise_order_report',
              label: 'Item Wise Order Report',
              icon: MenuSubIcon.receiptLong,
            ),
            MenuSubItem(
              id: 'pos_nck_report',
              label: 'NCK Report',
              icon: MenuSubIcon.block,
            ),
            MenuSubItem(
              id: 'pos_cashier_collection_report',
              label: 'Cashier Collection Report',
              icon: MenuSubIcon.payments,
            ),
            MenuSubItem(
              id: 'pos_gst_reports',
              label: 'GST Reports',
              icon: MenuSubIcon.percent,
              children: [
                MenuSubItem(
                  id: 'pos_gst_return_1',
                  label: 'GST Return 1',
                  icon: MenuSubIcon.receiptLong,
                ),
                MenuSubItem(
                  id: 'pos_gst_return_2',
                  label: 'GST Return 2',
                  icon: MenuSubIcon.receiptLong,
                ),
                MenuSubItem(
                  id: 'pos_gst_return_3',
                  label: 'GST Return 3',
                  icon: MenuSubIcon.receiptLong,
                ),
                MenuSubItem(
                  id: 'pos_gst_detail_report',
                  label: 'GST Detail Report',
                  icon: MenuSubIcon.description,
                ),
                MenuSubItem(
                  id: 'pos_gst_detail_report_1',
                  label: 'GST Detail Report -1',
                  icon: MenuSubIcon.description,
                ),
                MenuSubItem(
                  id: 'pos_composition_tax_report',
                  label: 'Composition Tax Report',
                  icon: MenuSubIcon.balance,
                ),
                MenuSubItem(
                  id: 'pos_gst_report_40col',
                  label: 'GST Report 40Col',
                  icon: MenuSubIcon.print,
                ),
              ],
            ),
            MenuSubItem(
              id: 'pos_misc_report',
              label: 'Misc Report',
              icon: MenuSubIcon.moreHoriz,
              children: [
                MenuSubItem(
                  id: 'pos_misc_free_item_sale',
                  label: 'Free Item Sale Report',
                  icon: MenuSubIcon.discount,
                ),
                MenuSubItem(
                  id: 'pos_misc_food_type',
                  label: 'Food Type Report',
                  icon: MenuSubIcon.fastfood,
                ),
                MenuSubItem(
                  id: 'pos_misc_unused_card',
                  label: 'Unused Card Report',
                  icon: MenuSubIcon.creditCard,
                ),
                MenuSubItem(
                  id: 'pos_misc_date_wise_sale',
                  label: 'Date Wise Sale Report',
                  icon: MenuSubIcon.schedule,
                ),
                MenuSubItem(
                  id: 'pos_misc_short_stock',
                  label: 'Short Stock Report',
                  icon: MenuSubIcon.trendingUp,
                ),
                MenuSubItem(
                  id: 'pos_misc_smart_card_detail',
                  label: 'Smart Card Detail Report',
                  icon: MenuSubIcon.creditCard,
                ),
                MenuSubItem(
                  id: 'pos_misc_smart_card',
                  label: 'Smart Card Report',
                  icon: MenuSubIcon.creditCard,
                ),
                MenuSubItem(
                  id: 'pos_misc_payment_collection',
                  label: 'Payment Collection Report',
                  icon: MenuSubIcon.payments,
                ),
                MenuSubItem(
                  id: 'pos_misc_profit_rpt',
                  label: 'Profit Report',
                  icon: MenuSubIcon.analytics,
                ),
                MenuSubItem(
                  id: 'pos_misc_item_wise_tax',
                  label: 'Item Wise Tax Report',
                  icon: MenuSubIcon.percent,
                ),
                MenuSubItem(
                  id: 'pos_misc_consumption_z',
                  label: 'Consumption Z Report',
                  icon: MenuSubIcon.summarize,
                ),
                MenuSubItem(
                  id: 'pos_misc_no_sale_item',
                  label: 'No Sale Item Report',
                  icon: MenuSubIcon.block,
                ),
                MenuSubItem(
                  id: 'pos_misc_group_wise_gst',
                  label: 'Group Wise GST Report',
                  icon: MenuSubIcon.category,
                ),
                MenuSubItem(
                  id: 'pos_misc_bill_summary',
                  label: 'Bill Summary',
                  icon: MenuSubIcon.receipt,
                ),
                MenuSubItem(
                  id: 'pos_misc_sale_rate_discrepancy',
                  label: 'Sale Rate Discrepancy Report',
                  icon: MenuSubIcon.priceChange,
                ),
                MenuSubItem(
                  id: 'pos_misc_dlf_ftp',
                  label: 'DLF FTP',
                  icon: MenuSubIcon.uploadFile,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    TopMenuItem(
      id: 'inventory',
      label: 'Inventory',
      sections: [
        MenuSection(
          id: 'inventory_operations',
          title: 'Stock Operations',
          items: [
            MenuSubItem(
              id: 'inv_purchase',
              label: 'Purchase',
              icon: MenuSubIcon.shoppingCart,
            ),
            MenuSubItem(
              id: 'inv_issue_waste',
              label: 'Issue / Waste',
              icon: MenuSubIcon.deleteOutline,
            ),
            MenuSubItem(
              id: 'inv_issue_with_bardana',
              label: 'Issue with Bardana',
              icon: MenuSubIcon.inventory,
            ),
            MenuSubItem(
              id: 'inv_validate_issue_items',
              label: 'Validate Issue Items',
              icon: MenuSubIcon.verified,
            ),
            MenuSubItem(
              id: 'inv_requisition',
              label: 'Requisition',
              icon: MenuSubIcon.assignment,
            ),
            MenuSubItem(
              id: 'inv_physical_stock_entry',
              label: 'Physical Stock Entry',
              icon: MenuSubIcon.factCheck,
            ),
          ],
        ),
        MenuSection(
          id: 'inventory_reports',
          title: 'Reports',
          items: [
            MenuSubItem(
              id: 'inv_stock_variance_report',
              label: 'Stock Variance Report',
              icon: MenuSubIcon.analytics,
            ),
            MenuSubItem(
              id: 'inv_stock_reports',
              label: 'Stock Reports',
              icon: MenuSubIcon.warehouse,
              children: [
                MenuSubItem(
                  id: 'inv_sr_purchase_order',
                  label: 'Purchase Order',
                  icon: MenuSubIcon.shoppingCart,
                ),
                MenuSubItem(
                  id: 'inv_sr_stock_ledger',
                  label: 'Stock Ledger',
                  icon: MenuSubIcon.menuBook,
                ),
                MenuSubItem(
                  id: 'inv_sr_barcode_stock',
                  label: 'Barcode Stock',
                  icon: MenuSubIcon.qrCode,
                ),
                MenuSubItem(
                  id: 'inv_sr_stock_summary',
                  label: 'Stock Summary',
                  icon: MenuSubIcon.summarize,
                ),
                MenuSubItem(
                  id: 'inv_sr_mrp_stock_statement',
                  label: 'MRP Stock Statement',
                  icon: MenuSubIcon.priceChange,
                ),
                MenuSubItem(
                  id: 'inv_sr_purchase_register',
                  label: 'Purchase Register',
                  icon: MenuSubIcon.receiptLong,
                ),
                MenuSubItem(
                  id: 'inv_sr_issue_waste_register',
                  label: 'Issue / Waste Register',
                  icon: MenuSubIcon.deleteOutline,
                ),
                MenuSubItem(
                  id: 'inv_sr_bardana_issue_register',
                  label: 'Bardana Issue Register',
                  icon: MenuSubIcon.inventory,
                ),
                MenuSubItem(
                  id: 'inv_sr_gst_purchase_register',
                  label: 'GST Purchase Register',
                  icon: MenuSubIcon.percent,
                ),
                MenuSubItem(
                  id: 'inv_sr_date_wise_stock_in_hand',
                  label: 'Date Wise Stock In Hand',
                  icon: MenuSubIcon.schedule,
                ),
                MenuSubItem(
                  id: 'inv_sr_item_issue_waste_report',
                  label: 'Item Issue / Waste Report',
                  icon: MenuSubIcon.analytics,
                ),
                MenuSubItem(
                  id: 'inv_sr_item_wise_purchase_report',
                  label: 'Item Wise Purchase Report',
                  icon: MenuSubIcon.barChart,
                ),
                MenuSubItem(
                  id: 'inv_sr_requisition_report',
                  label: 'Requisition Report',
                  icon: MenuSubIcon.assignment,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    TopMenuItem(
      id: 'financial_accounting',
      label: 'Financial Accounting',
      sections: [
        MenuSection(
          id: 'fa_entries',
          title: 'Entries',
          items: [
            MenuSubItem(
              id: 'fa_voucher_entry',
              label: 'Voucher Entry',
              icon: MenuSubIcon.receiptLong,
            ),
            MenuSubItem(
              id: 'fa_journal_voucher',
              label: 'Journal Voucher',
              icon: MenuSubIcon.menuBook,
            ),
            MenuSubItem(
              id: 'fa_cheque_printing',
              label: 'Cheque Printing',
              icon: MenuSubIcon.print,
            ),
          ],
        ),
        MenuSection(
          id: 'fa_reports',
          title: 'Books & Reports',
          items: [
            MenuSubItem(
              id: 'fa_ledgers',
              label: 'Ledgers',
              icon: MenuSubIcon.book,
            ),
            MenuSubItem(
              id: 'fa_debtors_creditors_report',
              label: 'Debtors / Creditors Report',
              icon: MenuSubIcon.accountBalance,
            ),
            MenuSubItem(
              id: 'fa_daybook',
              label: 'Daybook',
              icon: MenuSubIcon.description,
            ),
            MenuSubItem(
              id: 'fa_payment_register',
              label: 'Payment Register',
              icon: MenuSubIcon.creditCard,
            ),
            MenuSubItem(
              id: 'fa_balance_sheet',
              label: 'Balance Sheet',
              icon: MenuSubIcon.balance,
            ),
          ],
        ),
      ],
    ),
    TopMenuItem(
      id: 'master',
      label: 'Master',
      sections: [
        MenuSection(
          id: 'master_dining_catalog',
          title: 'Dining & Catalog',
          items: [
            MenuSubItem(
              id: 'master_salesman',
              label: 'Salesman Master',
              icon: MenuSubIcon.badge,
              route: '/master/salesman',
            ),
            MenuSubItem(
              id: 'master_table',
              label: 'Table Master',
              icon: MenuSubIcon.tableRestaurant,
              route: '/master/tables',
            ),
            MenuSubItem(
              id: 'master_floor',
              label: 'Floor Master',
              icon: MenuSubIcon.layers,
              route: '/master/floors',
            ),
            MenuSubItem(
              id: 'master_modifier',
              label: 'Modifier Master',
              icon: MenuSubIcon.tune,
              route: '/master/modifiers',
            ),
            MenuSubItem(
              id: 'master_group',
              label: 'Group Master',
              icon: MenuSubIcon.category,
            ),
            MenuSubItem(
              id: 'master_item',
              label: 'Item Master',
              icon: MenuSubIcon.inventory,
              route: '/master/items',
            ),
            MenuSubItem(
              id: 'master_combo_item',
              label: 'Combo Item',
              icon: MenuSubIcon.fastfood,
              route: '/master/combo-items',
            ),
          ],
        ),
        MenuSection(
          id: 'master_accounts_org',
          title: 'Accounts & Organization',
          items: [
            MenuSubItem(
              id: 'master_swipe_card',
              label: 'Swipe Card Master',
              icon: MenuSubIcon.creditCard,
              route: '/master/swipe-cards',
            ),
            MenuSubItem(
              id: 'master_fa_group',
              label: 'FA Group Master',
              icon: MenuSubIcon.accountBalance,
              route: '/master/fa-groups',
            ),
            MenuSubItem(
              id: 'master_account',
              label: 'Account Master',
              icon: MenuSubIcon.person,
              route: '/master/accounts',
            ),
            MenuSubItem(
              id: 'master_branch',
              label: 'Branch Master',
              icon: MenuSubIcon.store,
              route: '/master/branches',
            ),
            MenuSubItem(
              id: 'master_user',
              label: 'User Master',
              icon: MenuSubIcon.manageAccounts,
              route: '/master/users',
            ),
            MenuSubItem(
              id: 'master_payment_mode',
              label: 'Payment Mode Master',
              icon: MenuSubIcon.payments,
              route: '/master/payment-methods',
            ),
          ],
        ),
        MenuSection(
          id: 'master_pricing_barcode',
          title: 'Pricing & Barcode',
          items: [
            MenuSubItem(
              id: 'master_customer_rate',
              label: 'Customer Rate Master',
              icon: MenuSubIcon.priceChange,
              route: '/master/customer-rates',
            ),
            MenuSubItem(
              id: 'master_barcode_printing',
              label: 'Barcode Printing',
              icon: MenuSubIcon.print,
              route: '/master/barcode-printing',
            ),
            MenuSubItem(
              id: 'master_barcode_generation',
              label: 'Barcode Generation',
              icon: MenuSubIcon.qrCode,
              route: '/master/barcode-generation',
            ),
            MenuSubItem(
              id: 'master_discounts',
              label: 'Discounts',
              icon: MenuSubIcon.discount,
              route: '/master/discounts',
            ),
            MenuSubItem(
              id: 'master_random_item',
              label: 'Random Item',
              icon: MenuSubIcon.shuffle,
              route: '/master/random-items',
            ),
            MenuSubItem(
              id: 'master_units',
              label: 'Units',
              icon: MenuSubIcon.straighten,
              route: '/master/units',
            ),
          ],
        ),
      ],
    ),
    TopMenuItem(
      id: 'payroll',
      label: 'Payroll',
      sections: [
        MenuSection(
          id: 'payroll_main',
          title: 'Attendance & Salary',
          items: [
            MenuSubItem(
              id: 'payroll_absent_entry',
              label: 'Absent Entry',
              icon: MenuSubIcon.eventBusy,
            ),
            MenuSubItem(
              id: 'payroll_salary_report',
              label: 'Salary Report',
              icon: MenuSubIcon.payments,
            ),
            MenuSubItem(
              id: 'payroll_salary_report_doj',
              label: 'Salary Report (DOJ)',
              icon: MenuSubIcon.workHistory,
            ),
            MenuSubItem(
              id: 'payroll_absent_report',
              label: 'Absent Report',
              icon: MenuSubIcon.summarize,
            ),
          ],
        ),
      ],
    ),
    TopMenuItem(
      id: 'utilities',
      label: 'Utilities',
      sections: [
        MenuSection(
          id: 'util_setup',
          title: 'Setup & Rights',
          items: [
            MenuSubItem(
              id: 'util_group_setup',
              label: 'Group Setup',
              icon: MenuSubIcon.category,
              route: '/utilities/group-setup',
            ),
            MenuSubItem(
              id: 'util_data_initialization',
              label: 'Data Initialization',
              icon: MenuSubIcon.restartAlt,
            ),
            MenuSubItem(
              id: 'util_pending_order_zero',
              label: 'Pending Order Zero',
              icon: MenuSubIcon.cleaningServices,
            ),
            MenuSubItem(
              id: 'util_bill_setup',
              label: 'Bill Setup',
              icon: MenuSubIcon.settings,
              route: '/utilities/bill-setup',
            ),
            MenuSubItem(
              id: 'util_user_rights',
              label: 'User Rights',
              icon: MenuSubIcon.security,
              route: '/utilities/user-rights',
            ),
            MenuSubItem(
              id: 'util_log_report',
              label: 'Log Report',
              icon: MenuSubIcon.history,
              route: '/utilities/log-report',
            ),
            MenuSubItem(
              id: 'util_color_setup',
              label: 'Color Setup',
              icon: MenuSubIcon.palette,
            ),
          ],
        ),
        MenuSection(
          id: 'util_database',
          title: 'Database & Maintenance',
          items: [
            MenuSubItem(
              id: 'util_update_db_sql',
              label: 'Update Database (SQL)',
              icon: MenuSubIcon.storage,
            ),
            MenuSubItem(
              id: 'util_update_db_access',
              label: 'Update Database (Access)',
              icon: MenuSubIcon.storage,
            ),
            MenuSubItem(
              id: 'util_item_merging',
              label: 'Item Merging',
              icon: MenuSubIcon.merge,
              route: '/utilities/item-merging',
            ),
            MenuSubItem(
              id: 'util_stock_recalculation',
              label: 'Stock Recalculation',
              icon: MenuSubIcon.calculate,
            ),
            MenuSubItem(
              id: 'util_data_integrity_check',
              label: 'Data Integrity Check',
              icon: MenuSubIcon.healthAndSafety,
            ),
            MenuSubItem(
              id: 'util_repair_database',
              label: 'Repair Database',
              icon: MenuSubIcon.build,
            ),
            MenuSubItem(
              id: 'util_update_tax',
              label: 'Update Tax',
              icon: MenuSubIcon.percent,
              route: '/utilities/update-tax',
            ),
            MenuSubItem(
              id: 'util_sql_query',
              label: 'SQL Query',
              icon: MenuSubIcon.terminal,
              route: '/utilities/sql-query',
            ),
          ],
        ),
        MenuSection(
          id: 'util_import_sync',
          title: 'Import, Export & Sync',
          items: [
            MenuSubItem(
              id: 'util_import_master_excel',
              label: 'Import Master from Excel',
              icon: MenuSubIcon.uploadFile,
              route: '/utilities/import-master',
            ),
            MenuSubItem(
              id: 'util_export_to_tally',
              label: 'Export to Tally',
              icon: MenuSubIcon.download,
              route: '/utilities/export-tally',
            ),
            MenuSubItem(
              id: 'util_sms_gateway',
              label: 'SMS Gateway',
              icon: MenuSubIcon.sms,
            ),
            MenuSubItem(
              id: 'util_whatsapp_integration',
              label: 'WhatsApp Integration',
              icon: MenuSubIcon.chat,
            ),
            MenuSubItem(
              id: 'util_email_integration',
              label: 'Email Integration',
              icon: MenuSubIcon.email,
            ),
            MenuSubItem(
              id: 'util_import_sale',
              label: 'Import Sale',
              icon: MenuSubIcon.uploadFile,
              route: '/utilities/import-sale',
            ),
            MenuSubItem(
              id: 'util_import_other_db',
              label: 'Import Database from Other Database',
              icon: MenuSubIcon.storage,
              route: '/utilities/import-database',
            ),
            MenuSubItem(
              id: 'util_sync_master_main_pos',
              label: 'Sync Master from Main POS',
              icon: MenuSubIcon.sync,
            ),
            MenuSubItem(
              id: 'util_sync_items_branches',
              label: 'Sync Items in Branches',
              icon: MenuSubIcon.sync,
            ),
          ],
        ),
      ],
    ),
    TopMenuItem(
      id: 'help',
      label: 'Help',
      sections: [
        MenuSection(
          id: 'help_main',
          title: 'Support & Tools',
          items: [
            MenuSubItem(
              id: 'help_contents',
              label: 'Contents...',
              icon: MenuSubIcon.helpOutline,
            ),
            MenuSubItem(
              id: 'help_technical_support',
              label: 'Technical Support',
              icon: MenuSubIcon.supportAgent,
            ),
            MenuSubItem(
              id: 'help_about_smartserv',
              label: 'About SmartServ',
              icon: MenuSubIcon.infoOutline,
            ),
            MenuSubItem(
              id: 'help_on_screen_keyboard',
              label: 'On Screen Keyboard',
              icon: MenuSubIcon.keyboard,
            ),
          ],
        ),
      ],
    ),
  ];

  static const List<MenuAction> actions = [
    MenuAction(
      id: 'sale_bill',
      label: 'Sale Bill',
      icon: MenuActionIcon.shoppingCart,
    ),
    MenuAction(
      id: 'kot',
      label: 'KOT',
      icon: MenuActionIcon.restaurant,
    ),
    MenuAction(
      id: 'item_purchase',
      label: 'Item Purchase',
      icon: MenuActionIcon.inventory,
    ),
    MenuAction(
      id: 'challan',
      label: 'Challan',
      icon: MenuActionIcon.description,
    ),
    MenuAction(
      id: 'item_waste',
      label: 'Item Waste',
      icon: MenuActionIcon.delete,
    ),
    MenuAction(
      id: 'day_open',
      label: 'Day Open',
      icon: MenuActionIcon.calendarMonth,
    ),
    MenuAction(
      id: 'cash_in_out',
      label: 'Cash In/Out',
      icon: MenuActionIcon.accountBalanceWallet,
    ),
    MenuAction(
      id: 'database_repair',
      label: 'Database Repair',
      icon: MenuActionIcon.construction,
    ),
    MenuAction(
      id: 'stock_correction',
      label: 'Stock Correction',
      icon: MenuActionIcon.storage,
    ),
    MenuAction(
      id: 'stock_summary',
      label: 'Stock Summary',
      icon: MenuActionIcon.barChart,
    ),
    MenuAction(
      id: 'ledger',
      label: 'Ledger',
      icon: MenuActionIcon.menuBook,
    ),
    MenuAction(
      id: 'requisition',
      label: 'Requisition',
      icon: MenuActionIcon.assignment,
    ),
    MenuAction(
      id: 'day_close',
      label: 'Day Close',
      icon: MenuActionIcon.schedule,
    ),
    MenuAction(
      id: 'print_label',
      label: 'Print Label',
      icon: MenuActionIcon.print,
      route: '/master/barcode-printing',
    ),
    MenuAction(
      id: 'quotation',
      label: 'Quotation',
      icon: MenuActionIcon.requestQuote,
    ),
    MenuAction(
      id: 'salesman_record',
      label: 'Salesman Record',
      icon: MenuActionIcon.people,
      route: '/master/salesman',
    ),
  ];
}
