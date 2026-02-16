import 'dart:convert';
import 'dart:typed_data';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/models/tag.dart';
import 'package:taste_log/models/food_stock.dart';
import 'package:archive/archive.dart';
import 'package:archive/archive_io.dart';
import 'dart:io';

class StorageService {
  static final StorageService instance = StorageService._internal();
  StorageService._internal();

  static const String _recipeBoxName = 'recipes';
  static const String _settingsBoxName = 'settings';
  static const String _tagBoxName = 'tags';
  static const String _foodStockBoxName = 'food_stock';

  late Box<Recipe> _recipeBox;
  late Box<dynamic> _settingsBox;
  late Box<Tag> _tagBox;
  late Box<FoodItem> _foodStockBox;

  String? _appDocPath;

  Box<Recipe> get recipeBox => _recipeBox;
  Box<dynamic> get settingsBox => _settingsBox;
  Box<Tag> get tagBox => _tagBox;
  Box<FoodItem> get foodStockBox => _foodStockBox;
  String? get appDocPath => _appDocPath;

  Future<void> init() async {
    _recipeBox = await Hive.openBox<Recipe>(_recipeBoxName);
    _settingsBox = await Hive.openBox<dynamic>(_settingsBoxName);
    _tagBox = await Hive.openBox<Tag>(_tagBoxName);
    _foodStockBox = await Hive.openBox<FoodItem>(_foodStockBoxName);

    final appDocDir = await getApplicationDocumentsDirectory();
    _appDocPath = appDocDir.path;

    await _ensureImageDirectory();
  }

  Future<void> _ensureImageDirectory() async {
    if (_appDocPath == null) return;

    final imageDir = Directory('$_appDocPath/tastelog_images');
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }
  }

  String getImagePath(String fileName) {
    return '$_appDocPath/tastelog_images/$fileName';
  }

  Future<String> saveImage(File imageFile) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${imageFile.uri.pathSegments.last}';
    final newPath = getImagePath(fileName);
    await imageFile.copy(newPath);
    return newPath;
  }

  Future<void> deleteImage(String imagePath) async {
    final file = File(imagePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> clearAllData() async {
    await _recipeBox.clear();
    await _settingsBox.clear();
    await _tagBox.clear();
    await _foodStockBox.clear();

    if (_appDocPath != null) {
      final imageDir = Directory('$_appDocPath/tastelog_images');
      if (await imageDir.exists()) {
        await imageDir.delete(recursive: true);
        await _ensureImageDirectory();
      }
    }
  }

  Future<int> getImageCacheSize() async {
    if (_appDocPath == null) return 0;

    final imageDir = Directory('$_appDocPath/tastelog_images');
    if (!await imageDir.exists()) return 0;

    int totalSize = 0;
    await for (final entity in imageDir.list(recursive: true)) {
      if (entity is File) {
        totalSize += await entity.length();
      }
    }
    return totalSize;
  }

  Future<void> clearImageCache() async {
    if (_appDocPath == null) return;

    final imageDir = Directory('$_appDocPath/tastelog_images');
    if (await imageDir.exists()) {
      await imageDir.delete(recursive: true);
      await _ensureImageDirectory();
    }
  }

  Future<Map<String, dynamic>> exportAllData() async {
    final recipes = _recipeBox.values
        .map((r) => {
              'id': r.id,
              'name': r.name,
              'status': r.status.index,
              'date': r.date?.toIso8601String(),
              'images': r.images,
              'ingredients': r.ingredients,
              'steps': r.steps,
              'notes': r.notes,
              'tags': r.tags,
              'difficulty': r.difficulty,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt.toIso8601String(),
              'coverIndex': r.coverIndex,
            })
        .toList();

    final tags = _tagBox.values
        .map((t) => {
              'id': t.id,
              'name': t.name,
              'usageCount': t.usageCount,
              'createdAt': t.createdAt.toIso8601String(),
              'updatedAt': t.updatedAt.toIso8601String(),
            })
        .toList();

    final foodItems = _foodStockBox.values
        .map((f) => {
              'id': f.id,
              'name': f.name,
              'expiryDate': f.expiryDate,
              'quantity': f.quantity,
              'unit': f.unit,
              'createdAt': f.createdAt.toIso8601String(),
              'updatedAt': f.updatedAt.toIso8601String(),
            })
        .toList();

    return {
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'recipes': recipes,
      'tags': tags,
      'foodItems': foodItems,
    };
  }

  Future<Uint8List?> exportDataWithImages() async {
    try {
      final archive = Archive();

      final data = await exportAllData();
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
      final jsonBytes = utf8.encode(jsonStr);
      archive.addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes));

      final imageDir = Directory('$_appDocPath/tastelog_images');
      if (await imageDir.exists()) {
        await for (final entity in imageDir.list(recursive: true)) {
          if (entity is File) {
            final fileName = entity.uri.pathSegments.last;
            final bytes = await entity.readAsBytes();
            archive
                .addFile(ArchiveFile('images/$fileName', bytes.length, bytes));
          }
        }
      }

      final zipBytes = ZipEncoder().encode(archive);
      return zipBytes != null ? Uint8List.fromList(zipBytes) : null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> importDataWithImages(Uint8List zipBytes) async {
    try {
      final archive = ZipDecoder().decodeBytes(zipBytes);

      Map<String, dynamic>? data;
      for (final file in archive) {
        if (file.name == 'data.json') {
          final jsonStr = utf8.decode(file.content as Uint8List);
          data = jsonDecode(jsonStr) as Map<String, dynamic>;
          break;
        }
      }

      if (data == null) return false;

      await _ensureImageDirectory();

      for (final file in archive) {
        if (file.name.startsWith('images/')) {
          final fileName = file.name.replaceFirst('images/', '');
          final imagePath = '$_appDocPath/tastelog_images/$fileName';
          final imageFile = File(imagePath);
          await imageFile.writeAsBytes(file.content as Uint8List);
        }
      }

      await importAllData(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> readImportFileFromPath(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    if (data['recipes'] != null) {
      for (final recipeData in data['recipes']) {
        final recipe = Recipe(
          id: recipeData['id'],
          name: recipeData['name'],
          status: RecipeStatus.values[recipeData['status']],
          date: recipeData['date'] != null
              ? DateTime.parse(recipeData['date'])
              : null,
          images: List<String>.from(recipeData['images'] ?? []),
          ingredients: recipeData['ingredients'],
          steps: recipeData['steps'],
          notes: recipeData['notes'],
          tags: List<String>.from(recipeData['tags'] ?? []),
          difficulty: recipeData['difficulty'],
          createdAt: DateTime.parse(recipeData['createdAt']),
          updatedAt: DateTime.parse(recipeData['updatedAt']),
          coverIndex: recipeData['coverIndex'] ?? 0,
        );
        await _recipeBox.put(recipe.id, recipe);
      }
    }

    if (data['tags'] != null) {
      for (final tagData in data['tags']) {
        final tag = Tag(
          id: tagData['id'],
          name: tagData['name'],
          usageCount: tagData['usageCount'] ?? 0,
          createdAt: DateTime.parse(tagData['createdAt']),
          updatedAt: DateTime.parse(tagData['updatedAt']),
        );
        await _tagBox.put(tag.id, tag);
      }
    }

    if (data['foodItems'] != null) {
      for (final foodData in data['foodItems']) {
        final foodItem = FoodItem(
          id: foodData['id'],
          name: foodData['name'],
          expiryDate: foodData['expiryDate'],
          quantity: foodData['quantity'] ?? 1,
          unit: foodData['unit'],
          createdAt: DateTime.parse(foodData['createdAt']),
          updatedAt: DateTime.parse(foodData['updatedAt']),
        );
        await _foodStockBox.put(foodItem.id, foodItem);
      }
    }
  }
}
