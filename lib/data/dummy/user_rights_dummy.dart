import '../models/user_rights.dart';

/// Realistic Indian POS user accounts and full module permissions for dummy mode.
abstract final class UserRightsDummy {
  static const List<UserAccountSummary> users = [
    UserAccountSummary(
      id: 'USR_ADMIN',
      code: 'ADMIN',
      name: 'Administrator',
      roleLabel: 'Owner / Admin',
    ),
    UserAccountSummary(
      id: 'USR_MGR1',
      code: 'MGR1',
      name: 'Ramesh Sharma',
      roleLabel: 'Floor Manager',
    ),
    UserAccountSummary(
      id: 'USR_CASH1',
      code: 'CASH1',
      name: 'Pooja Verma',
      roleLabel: 'Cashier Counter 1',
    ),
    UserAccountSummary(
      id: 'USR_KOT1',
      code: 'KOT1',
      name: 'Suresh Kumar',
      roleLabel: 'Kitchen Operator',
    ),
  ];

  static UserRightsProfile _buildProfile(
    UserAccountSummary user,
    Set<String> allowedKeys,
  ) {
    UserRightsModule buildModule(
      String id,
      String title,
      List<(String, String)> defs,
    ) {
      final items = [
        for (final (key, label) in defs)
          UserPermissionItem(
            key: key,
            label: label,
            allowed: allowedKeys.contains(key),
          ),
      ];
      return UserRightsModule(
        id: id,
        title: title,
        moduleEnabled: items.any((p) => p.allowed),
        permissions: items,
      );
    }

    return UserRightsProfile(
      userId: user.id,
      userCode: user.code,
      userName: user.name,
      roleLabel: user.roleLabel,
      updatedAtUtc: DateTime.utc(2026, 12, 25, 10, 0),
      modules: [
        buildModule('pos', 'POS', _posItems),
        buildModule('production', 'PRODUCTION', _productionItems),
        buildModule('inventory', 'INVENTORY', _inventoryItems),
        buildModule('fa', 'FA', _faItems),
        buildModule('payroll', 'PAYROLL', _payrollItems),
        buildModule('master', 'MASTER', _masterItems),
        buildModule('utility', 'UTILITY', _utilityItems),
      ],
    );
  }

  static Map<String, UserRightsProfile> initialProfiles() {
    final allKeys = {
      for (final list in [
        _posItems,
        _productionItems,
        _inventoryItems,
        _faItems,
        _payrollItems,
        _masterItems,
        _utilityItems,
      ])
        for (final (k, _) in list) k,
    };

    const managerAllowed = {
      'pos_order',
      'pos_bill',
      'pos_bill_of_supply',
      'pos_display_sale',
      'pos_order_cancel',
      'pos_cash_drawer',
      'pos_bill_reprint',
      'pos_discount',
      'pos_sale_reports',
      'pos_day_open',
      'pos_whole_sale',
      'pos_plu',
      'pos_credit_bill',
      'pos_cash_bill',
      'prod_recipe',
      'prod_bom',
      'inv_goods_receipt',
      'inv_goods_return',
      'inv_goods_issue',
      'inv_goods_waste',
      'inv_reports',
      'fa_voucher_entry',
      'fa_expense_entry',
      'fa_reports',
      'pay_absent_entry',
      'mst_salesman',
      'mst_group',
      'mst_item',
      'mst_customer_rate',
      'mst_smart_card',
      'util_group_setup',
    };

    const cashierAllowed = {
      'pos_order',
      'pos_bill',
      'pos_bill_of_supply',
      'pos_display_sale',
      'pos_cash_drawer',
      'pos_bill_reprint',
      'pos_plu',
      'pos_credit_bill',
      'pos_cash_bill',
    };

    const kitchenAllowed = {
      'pos_order',
      'pos_display_sale',
      'prod_recipe',
      'prod_product_cost',
      'prod_bom',
      'inv_goods_issue',
      'inv_goods_waste',
    };

    return {
      users[0].id: _buildProfile(users[0], allKeys),
      users[1].id: _buildProfile(users[1], managerAllowed),
      users[2].id: _buildProfile(users[2], cashierAllowed),
      users[3].id: _buildProfile(users[3], kitchenAllowed),
    };
  }

  static const List<(String, String)> _posItems = [
    ('pos_order', 'Order'),
    ('pos_bill', 'Bill'),
    ('pos_bill_of_supply', 'Bill Of Supply'),
    ('pos_display_sale', 'Display Sale'),
    ('pos_bill_refund', 'Bill Refund'),
    ('pos_order_cancel', 'Order Cancel'),
    ('pos_cash_drawer', 'Cash Drawer'),
    ('pos_bill_reprint', 'Bill Reprint'),
    ('pos_discount', 'Discount'),
    ('pos_sale_reports', 'Sale Reports'),
    ('pos_day_open', 'Day Open'),
    ('pos_daily_change', 'Daily Change'),
    ('pos_whole_sale', 'Whole Sale'),
    ('pos_plu', 'PLU'),
    ('pos_credit_bill', 'Credit Bill'),
    ('pos_change', 'Change'),
    ('pos_cash_bill', 'Cash Bill'),
  ];

  static const List<(String, String)> _productionItems = [
    ('prod_recipe', 'Recipe'),
    ('prod_product_cost', 'Product Cost'),
    ('prod_bom', 'Bill Of Material'),
  ];

  static const List<(String, String)> _inventoryItems = [
    ('inv_goods_receipt', 'Goods Receipt'),
    ('inv_goods_return', 'Goods Return'),
    ('inv_goods_issue', 'Goods Issue'),
    ('inv_goods_waste', 'Goods Waste'),
    ('inv_purchase_edit', 'Purchase Edit'),
    ('inv_issue_waste_edit', 'Issue/Waste Edit'),
    ('inv_reports', 'Reports'),
  ];

  static const List<(String, String)> _faItems = [
    ('fa_voucher_entry', 'Voucher Entry'),
    ('fa_expense_entry', 'Expense Entry'),
    ('fa_journal_voucher', 'Journal Voucher'),
    ('fa_reports', 'Reports'),
  ];

  static const List<(String, String)> _payrollItems = [
    ('pay_absent_entry', 'Absent Entry'),
    ('pay_salary_report', 'Salary Report'),
    ('pay_salary_report_doj', 'Salary Report (DOJ)'),
    ('pay_absent_report', 'Absent Report'),
  ];

  static const List<(String, String)> _masterItems = [
    ('mst_salesman', 'Salesman'),
    ('mst_group', 'Group'),
    ('mst_item', 'Item'),
    ('mst_customer_rate', 'Customer Rate'),
    ('mst_fa_group', 'FA Group'),
    ('mst_account', 'Account'),
    ('mst_smart_card', 'Smart Card'),
    ('mst_user', 'User'),
  ];

  static const List<(String, String)> _utilityItems = [
    ('util_group_setup', 'Group Setup'),
    ('util_company_init', 'Company Initialize'),
    ('util_item_merge', 'Item Merge'),
    ('util_bill_setup', 'Bill Setup'),
    ('util_user_right', 'User Right'),
  ];
}
