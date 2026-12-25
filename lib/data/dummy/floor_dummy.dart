import '../models/floor.dart';

/// Initial dummy floor records aligned with Table Master floor codes (`1`..`5`).
const List<Floor> initialFloorsDummy = [
  Floor(id: '1', name: 'REST', colorValue: 0xFFFFFFFF),
  Floor(id: '2', name: 'AC HALL', colorValue: 0xFFE3F2FD),
  Floor(id: '3', name: 'ROOFTOP', colorValue: 0xFFE8F5E9),
  Floor(id: '4', name: 'GARDEN', colorValue: 0xFFFFF8E1),
  Floor(id: '5', name: 'DELIVERY', colorValue: 0xFFFCE4EC),
];
