import '../models/department.dart';

/// Initial dummy Menu Master records starting with `1: BASKET` from the reference screenshot.
const List<Department> initialMenusDummy = [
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
    name: 'BREAKFAST',
    displayOnScreen: true,
    displayLocation: 2,
    colorValue: 0xFFFFF8E1,
    counterId: '1',
  ),
  Department(
    id: '3',
    name: 'LUNCH',
    displayOnScreen: true,
    displayLocation: 3,
    colorValue: 0xFFE8F5E9,
    counterId: '1',
  ),
  Department(
    id: '4',
    name: 'DINNER',
    displayOnScreen: true,
    displayLocation: 4,
    colorValue: 0xFFE3F2FD,
    counterId: '1',
  ),
  Department(
    id: '5',
    name: 'BEVERAGES',
    displayOnScreen: true,
    displayLocation: 5,
    colorValue: 0xFFEDE7F6,
    counterId: '3',
  ),
];
