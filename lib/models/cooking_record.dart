import 'package:hive/hive.dart';

part 'cooking_record.g.dart';

@HiveType(typeId: 5)
class CookingRecord extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime cookedAt;

  @HiveField(2)
  int? actualTime;

  @HiveField(3)
  String? notes;

  @HiveField(4)
  DateTime createdAt;

  CookingRecord({
    required this.id,
    required this.cookedAt,
    this.actualTime,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  CookingRecord copyWith({
    String? id,
    DateTime? cookedAt,
    int? actualTime,
    String? notes,
    DateTime? createdAt,
  }) {
    return CookingRecord(
      id: id ?? this.id,
      cookedAt: cookedAt ?? this.cookedAt,
      actualTime: actualTime ?? this.actualTime,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
