import 'package:flutter/material.dart';
import 'package:taste_log/models/food_stock.dart';
import 'package:taste_log/services/storage_service.dart';

class FoodStockProvider extends ChangeNotifier {
  List<FoodItem> _foodItems = [];

  List<FoodItem> get foodItems => _foodItems;

  Future<void> loadFoodItems() async {
    final box = StorageService.instance.foodStockBox;
    _foodItems = box.values.toList().cast<FoodItem>();
    _foodItems.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  Future<void> addFoodItem(FoodItem item) async {
    final box = StorageService.instance.foodStockBox;
    await box.put(item.id, item);
    _foodItems.insert(0, item);
    _foodItems.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  Future<void> updateFoodItem(FoodItem item) async {
    final box = StorageService.instance.foodStockBox;
    await box.put(item.id, item);
    final index = _foodItems.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _foodItems[index] = item;
      notifyListeners();
    }
  }

  Future<void> deleteFoodItem(String id) async {
    final box = StorageService.instance.foodStockBox;
    await box.delete(id);
    _foodItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  List<String> getAvailableIngredients() {
    return _foodItems.map((item) => item.name).toList();
  }
}
