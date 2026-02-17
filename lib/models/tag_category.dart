import 'package:hive/hive.dart';

part 'tag_category.g.dart';

@HiveType(typeId: 6)
class TagCategoryItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int sortOrder;

  @HiveField(3)
  DateTime createdAt;

  TagCategoryItem({
    required this.id,
    required this.name,
    int? sortOrder,
    DateTime? createdAt,
  })  : sortOrder = sortOrder ?? 0,
        createdAt = createdAt ?? DateTime.now();

  TagCategoryItem copyWith({
    String? id,
    String? name,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return TagCategoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
