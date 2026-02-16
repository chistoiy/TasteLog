import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  int _completedCount = 0;
  int _pendingCount = 0;

  int get completedCount => _completedCount;
  int get pendingCount => _pendingCount;

  void updateStats(int completed, int pending) {
    _completedCount = completed;
    _pendingCount = pending;
    notifyListeners();
  }
}
