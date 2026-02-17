import 'package:hive/hive.dart';
import 'cooking_record.dart';

part 'recipe.g.dart';

@HiveType(typeId: 1)
enum RecipeStatus {
  @HiveField(0)
  completed,
  @HiveField(1)
  pending,
}

@HiveType(typeId: 2)
class RecipeTimerHint extends HiveObject {
  @HiveField(0)
  String step;
  @HiveField(1)
  int minutes;

  RecipeTimerHint({
    required this.step,
    required this.minutes,
  });
}

@HiveType(typeId: 7)
class StepImage extends HiveObject {
  @HiveField(0)
  int stepIndex;

  @HiveField(1)
  String imagePath;

  StepImage({
    required this.stepIndex,
    required this.imagePath,
  });
}

@HiveType(typeId: 0)
class Recipe extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  RecipeStatus status;

  @HiveField(3)
  DateTime? date;

  @HiveField(4)
  List<String> images;

  @HiveField(5)
  String? ingredients;

  @HiveField(6)
  String? steps;

  @HiveField(7)
  String? notes;

  @HiveField(8)
  List<String> tags;

  @HiveField(9)
  String? difficulty;

  @HiveField(10)
  List<RecipeTimerHint> timerHints;

  @HiveField(11)
  DateTime createdAt;

  @HiveField(12)
  DateTime updatedAt;

  @HiveField(13)
  int coverIndex;

  @HiveField(14)
  int? actualTime;

  @HiveField(15)
  int? estimatedTime;

  @HiveField(16)
  List<CookingRecord> cookingRecords;

  @HiveField(17)
  List<StepImage> stepImages;

  Recipe({
    required this.id,
    required this.name,
    required this.status,
    this.date,
    List<String>? images,
    this.ingredients,
    this.steps,
    this.notes,
    List<String>? tags,
    this.difficulty,
    List<RecipeTimerHint>? timerHints,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.coverIndex = 0,
    this.actualTime,
    this.estimatedTime,
    List<CookingRecord>? cookingRecords,
    List<StepImage>? stepImages,
  })  : images = images ?? [],
        tags = tags ?? [],
        timerHints = timerHints ?? [],
        cookingRecords = cookingRecords ?? [],
        stepImages = stepImages ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String? get coverImage => images.isNotEmpty && coverIndex < images.length
      ? images[coverIndex]
      : null;

  int? get cookingTime {
    if (status == RecipeStatus.completed) {
      return actualTime;
    } else {
      return estimatedTime;
    }
  }

  List<String> getStepImages(int stepIndex) {
    return stepImages
        .where((si) => si.stepIndex == stepIndex)
        .map((si) => si.imagePath)
        .toList();
  }

  Recipe copyWith({
    String? id,
    String? name,
    RecipeStatus? status,
    DateTime? date,
    List<String>? images,
    String? ingredients,
    String? steps,
    String? notes,
    List<String>? tags,
    String? difficulty,
    List<RecipeTimerHint>? timerHints,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? coverIndex,
    int? actualTime,
    int? estimatedTime,
    List<CookingRecord>? cookingRecords,
    List<StepImage>? stepImages,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      date: date ?? this.date,
      images: images ?? List.from(this.images),
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      notes: notes ?? this.notes,
      tags: tags ?? List.from(this.tags),
      difficulty: difficulty ?? this.difficulty,
      timerHints: timerHints ?? List.from(this.timerHints),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      coverIndex: coverIndex ?? this.coverIndex,
      actualTime: actualTime ?? this.actualTime,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      cookingRecords: cookingRecords ?? List.from(this.cookingRecords),
      stepImages: stepImages ?? List.from(this.stepImages),
    );
  }

  int get cookingCount =>
      cookingRecords.length + (status == RecipeStatus.completed ? 1 : 0);
}
