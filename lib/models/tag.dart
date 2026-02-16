import 'package:hive/hive.dart';

part 'tag.g.dart';

@HiveType(typeId: 3)
class Tag extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int usageCount;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  Tag({
    required this.id,
    required this.name,
    int? usageCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : usageCount = usageCount ?? 0,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  void incrementUsageCount() {
    usageCount++;
    updatedAt = DateTime.now();
  }
}
