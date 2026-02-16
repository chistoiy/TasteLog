import 'package:flutter/material.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/models/tag.dart';
import 'package:taste_log/services/storage_service.dart';
import 'package:uuid/uuid.dart';

enum RecipeFilter { all, completed, pending }

class RecipeProvider extends ChangeNotifier {
  List<Recipe> _recipes = [];
  List<Tag> _tags = [];
  RecipeFilter _currentFilter = RecipeFilter.all;
  bool _isLoading = false;
  String _searchQuery = '';
  List<String> _selectedTags = [];

  List<Recipe> get recipes => _getFilteredRecipes();
  List<Tag> get tags => _tags;
  RecipeFilter get currentFilter => _currentFilter;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  List<String> get selectedTags => _selectedTags;

  int get completedCount =>
      _recipes.where((r) => r.status == RecipeStatus.completed).length;
  int get pendingCount =>
      _recipes.where((r) => r.status == RecipeStatus.pending).length;

  int get tagCount => _tags.length;

  List<Recipe> _getFilteredRecipes() {
    var filtered = _recipes.where((r) {
      if (_currentFilter == RecipeFilter.completed &&
          r.status != RecipeStatus.completed) return false;
      if (_currentFilter == RecipeFilter.pending &&
          r.status != RecipeStatus.pending) return false;
      if (_searchQuery.isNotEmpty) {
        final queryLower = _searchQuery.toLowerCase();
        if (!r.name.toLowerCase().contains(queryLower) &&
            !r.ingredients.toString().toLowerCase().contains(queryLower) &&
            !r.notes.toString().toLowerCase().contains(queryLower)) {
          return false;
        }
      }
      if (_selectedTags.isNotEmpty) {
        for (final tag in _selectedTags) {
          if (!r.tags.contains(tag)) return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }

  Future<void> loadRecipes() async {
    _isLoading = true;
    notifyListeners();

    final recipeBox = StorageService.instance.recipeBox;
    _recipes = recipeBox.values.toList().cast<Recipe>();

    _recipes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final tagBox = StorageService.instance.tagBox;
    final tags = tagBox.values.toList().cast<Tag>();
    for (final tag in tags) {
      if (!_tags.any((t) => t.id == tag.id)) {
        _tags.add(tag);
      }
    }
    _tags.sort((a, b) => b.usageCount.compareTo(a.usageCount));

    _isLoading = false;
    notifyListeners();
  }

  void setFilter(RecipeFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleSelectedTag(String tagName) {
    if (_selectedTags.contains(tagName)) {
      _selectedTags.remove(tagName);
    } else {
      _selectedTags.add(tagName);
    }
    notifyListeners();
  }

  void clearTagFilter() {
    _selectedTags.clear();
    notifyListeners();
  }

  Future<Recipe> addRecipe({
    required String name,
    required RecipeStatus status,
    DateTime? date,
    List<String>? images,
    String? ingredients,
    String? steps,
    String? notes,
    List<String>? tags,
    String? difficulty,
    List<RecipeTimerHint>? timerHints,
    int coverIndex = 0,
    int? actualTime,
    int? estimatedTime,
  }) async {
    final recipe = Recipe(
      id: const Uuid().v4(),
      name: name,
      status: status,
      date: date,
      images: images,
      ingredients: ingredients,
      steps: steps,
      notes: notes,
      tags: tags,
      difficulty: difficulty,
      timerHints: timerHints,
      coverIndex: coverIndex,
      actualTime: actualTime,
      estimatedTime: estimatedTime,
    );

    final box = StorageService.instance.recipeBox;
    await box.put(recipe.id, recipe);

    for (final tagName in recipe.tags) {
      await _addOrUpdateTag(tagName);
    }

    _recipes.insert(0, recipe);
    notifyListeners();

    return recipe;
  }

  Future<void> updateRecipe(Recipe recipe) async {
    final box = StorageService.instance.recipeBox;
    await box.put(recipe.id, recipe);

    for (final tagName in recipe.tags) {
      await _addOrUpdateTag(tagName);
    }

    final index = _recipes.indexWhere((r) => r.id == recipe.id);
    if (index != -1) {
      _recipes[index] = recipe;
      notifyListeners();
    }
  }

  Future<void> deleteRecipe(String id) async {
    final recipe = _recipes.firstWhere((r) => r.id == id);

    for (final imagePath in recipe.images) {
      await StorageService.instance.deleteImage(imagePath);
    }

    final box = StorageService.instance.recipeBox;
    await box.delete(id);

    _recipes.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  Future<void> toggleRecipeStatus(String id) async {
    final index = _recipes.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final recipe = _recipes[index];
    final newStatus = recipe.status == RecipeStatus.completed
        ? RecipeStatus.pending
        : RecipeStatus.completed;

    final updatedRecipe = recipe.copyWith(
      status: newStatus,
      date: DateTime.now(),
    );

    await updateRecipe(updatedRecipe);
  }

  Recipe? getRecipeById(String id) {
    try {
      return _recipes.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _addOrUpdateTag(String tagName) async {
    try {
      final existingTag = _tags.firstWhere((t) => t.name == tagName);
      existingTag.usageCount++;
      existingTag.updatedAt = DateTime.now();
      final tagBox = StorageService.instance.tagBox;
      await tagBox.put(existingTag.id, existingTag);
    } catch (_) {
      final newTag = Tag(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: tagName,
        usageCount: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final tagBox = StorageService.instance.tagBox;
      await tagBox.put(newTag.id, newTag);
      _tags.add(newTag);
    }
  }
}
