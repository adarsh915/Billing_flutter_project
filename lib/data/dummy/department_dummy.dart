import '../models/department.dart';

/// Counter lookup options for Department Master.
const List<CounterLookupOption> departmentCountersDummy = [
  CounterLookupOption(id: '0', name: 'Default Counter'),
  CounterLookupOption(id: '1', name: 'Main Kitchen'),
  CounterLookupOption(id: '2', name: 'Bakery Counter'),
  CounterLookupOption(id: '3', name: 'Beverages Bar'),
  CounterLookupOption(id: '4', name: 'Billing Counter'),
];

/// Initial dummy department records starting with `1: Ghee` from the reference screenshot.
const List<Department> initialDepartmentsDummy = [
  Department(
    id: '1',
    name: 'Ghee',
    kitchenPrinterName: '',
    printYourNumber: false,
    discountPercent: 0,
    updateDiscount: false,
  ),
  Department(
    id: '2',
    name: 'SNACKS',
    kitchenPrinterName: 'KITCHEN_1',
    printYourNumber: true,
    discountPercent: 5,
    updateDiscount: false,
  ),
  Department(
    id: '3',
    name: 'BEVERAGES',
    kitchenPrinterName: 'BAR_PRINTER',
    printYourNumber: false,
    discountPercent: 0,
    updateDiscount: false,
  ),
  Department(
    id: '4',
    name: 'CHOCOLATES',
    kitchenPrinterName: 'BAKERY_PRINTER',
    printYourNumber: false,
    discountPercent: 10,
    updateDiscount: true,
  ),
];
