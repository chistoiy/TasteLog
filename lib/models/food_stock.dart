import 'package:hive/hive.dart';

part 'food_stock.g.dart';

@HiveType(typeId: 4)
class FoodItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? expiryDate;

  @HiveField(3)
  int quantity;

  @HiveField(4)
  String? unit;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime updatedAt;

  FoodItem({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.expiryDate,
    this.unit,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get expiryDateDisplay {
    if (expiryDate != null) return expiryDate!;
    return '';
  }
}
