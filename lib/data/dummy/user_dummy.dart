import '../models/pos_user.dart';

/// Cashier / user role options for User Master.
const List<String> userTypeChoicesDummy = [
  'Admin',
  'Manager',
  'Cashier',
  'Operator',
  'Accountant',
];

/// Module permission choices editable in the User Rights dialog.
const List<String> userRightsChoicesDummy = [
  'POS Billing',
  'Inventory',
  'Financial Accounting',
  'Masters',
  'Payroll',
  'Utilities',
  'Reports',
  'Day Close',
];

/// Branch lookup choices aligned with Branch Master (`0` = All Branches).
const List<BranchLookupOption> userBranchOptionsDummy = [
  BranchLookupOption(id: '0', name: 'ALL BRANCHES'),
  BranchLookupOption(id: '1', name: 'Main Branch'),
  BranchLookupOption(id: '2', name: 'Connaught Place Outlet'),
  BranchLookupOption(id: '3', name: 'Mall Road Branch'),
];

/// Initial dummy user records starting with `1: SUPER` from the reference screenshot.
final List<PosUser> initialUsersDummy = [
  PosUser(
    id: '1',
    name: 'SUPER',
    userType: 'Admin',
    password: 'super_demo_password',
    dateOfJoining: DateTime.utc(2002, 2, 10),
    branchId: '0',
    rights: List<String>.unmodifiable(userRightsChoicesDummy),
  ),
  PosUser(
    id: '2',
    name: 'MANAGER',
    userType: 'Manager',
    password: 'manager_demo_password',
    dateOfJoining: DateTime.utc(2020, 4, 1),
    branchId: '1',
    rights: const [
      'POS Billing',
      'Inventory',
      'Masters',
      'Reports',
      'Day Close',
    ],
  ),
  PosUser(
    id: '3',
    name: 'CASHIER1',
    userType: 'Cashier',
    password: 'cashier_demo_password',
    dateOfJoining: DateTime.utc(2023, 7, 15),
    branchId: '1',
    rights: const ['POS Billing'],
  ),
];
