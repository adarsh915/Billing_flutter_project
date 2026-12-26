import '../models/department.dart';

/// Counter lookup options for Department Master.
const List<CounterLookupOption> departmentCountersDummy = [
  CounterLookupOption(id: '0', name: 'Default Counter'),
  CounterLookupOption(id: '1', name: 'Main Kitchen'),
  CounterLookupOption(id: '2', name: 'Bakery Counter'),
  CounterLookupOption(id: '3', name: 'Beverages Bar'),
  CounterLookupOption(id: '4', name: 'Billing Counter'),
];

/// Initial dummy department records starting with `1: BASKET` from the reference screenshot.
const List<Department> initialDepartmentsDummy = [
  Department(
    id: '1',
    name: 'BASKET',
    displayOnScreen: true,
    displayLocation: 1,
    colorValue: 0xFFFFFFFF,
    counterId: '0',
  ),
  Department(
    id: '2',
    name: 'SNACKS',
    displayOnScreen: true,
    displayLocation: 2,
    colorValue: 0xFFFFF8E1,
    counterId: '1',
  ),
  Department(
    id: '3',
    name: 'BEVERAGES',
    displayOnScreen: true,
    displayLocation: 3,
    colorValue: 0xFFE3F2FD,
    counterId: '3',
  ),
  Department(
    id: '4',
    name: 'CHOCOLATES',
    displayOnScreen: true,
    displayLocation: 4,
    colorValue: 0xFFEDE7F6,
    counterId: '2',
  ),
];
