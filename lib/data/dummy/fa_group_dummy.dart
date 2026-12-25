import '../models/fa_group.dart';

/// Standard parent group choices available in the FA Group `Under` dropdown.
const List<String> faParentGroupChoicesDummy = [
  'Primary',
  'Bank Accounts',
  'Cash-in-Hand',
  'Current Assets',
  'Current Liabilities',
  'Fixed Assets',
  'Sundry Debtors',
  'Sundry Creditors',
  'Capital Account',
  'Sales Accounts',
  'Purchase Accounts',
  'Direct Expenses',
  'Indirect Expenses',
  'Direct Incomes',
  'Indirect Incomes',
];

/// Initial dummy FA Group records starting with `116: Bank Accounts` from the reference screenshot.
const List<FaGroup> initialFaGroupsDummy = [
  FaGroup(
    id: '116',
    name: 'Bank Accounts',
    alias: '',
    underGroup: 'Bank Accounts',
    balanceSheetType: BalanceSheetType.assets,
  ),
  FaGroup(
    id: '117',
    name: 'Cash-in-Hand',
    alias: 'Cash',
    underGroup: 'Current Assets',
    balanceSheetType: BalanceSheetType.assets,
  ),
  FaGroup(
    id: '118',
    name: 'Sundry Debtors',
    alias: 'Debtors',
    underGroup: 'Current Assets',
    balanceSheetType: BalanceSheetType.assets,
  ),
  FaGroup(
    id: '119',
    name: 'Sundry Creditors',
    alias: 'Creditors',
    underGroup: 'Current Liabilities',
    balanceSheetType: BalanceSheetType.liabilities,
  ),
  FaGroup(
    id: '120',
    name: 'Capital Account',
    alias: 'Capital',
    underGroup: 'Primary',
    balanceSheetType: BalanceSheetType.liabilities,
  ),
  FaGroup(
    id: '121',
    name: 'Sales Accounts',
    alias: 'Sales',
    underGroup: 'Primary',
    balanceSheetType: BalanceSheetType.income,
  ),
  FaGroup(
    id: '122',
    name: 'Purchase Accounts',
    alias: 'Purchases',
    underGroup: 'Primary',
    balanceSheetType: BalanceSheetType.expenses,
  ),
  FaGroup(
    id: '123',
    name: 'Indirect Expenses',
    alias: 'Overheads',
    underGroup: 'Primary',
    balanceSheetType: BalanceSheetType.expenses,
  ),
];
