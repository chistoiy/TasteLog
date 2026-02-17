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

  @HiveField(5)
  String category;

  Tag({
    required this.id,
    required this.name,
    int? usageCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? category,
  })  : usageCount = usageCount ?? 0,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        category = category ?? '其他';

  void incrementUsageCount() {
    usageCount++;
    updatedAt = DateTime.now();
  }

  Tag copyWith({
    String? id,
    String? name,
    int? usageCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? category,
  }) {
    return Tag(
      id: id ?? this.id,
      name: name ?? this.name,
      usageCount: usageCount ?? this.usageCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
    );
  }
}
