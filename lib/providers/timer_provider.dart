import 'dart:async';
import 'package:flutter/material.dart';

class TimerProvider extends ChangeNotifier {
  Timer? _timer;
  int _remainingSeconds = 0;
  int _totalSeconds = 0;
  bool _isRunning = false;
  String? _timerName;
  VoidCallback? _onComplete;

  bool get isActive => _remainingSeconds > 0 || _isRunning;
  bool get isRunning => _isRunning;
  int get remainingSeconds => _remainingSeconds;
  int get totalSeconds => _totalSeconds;
  String? get timerName => _timerName;
  double get progress => _totalSeconds > 0 ? (_totalSeconds - _remainingSeconds) / _totalSeconds : 0;

  void startTimer(int minutes, String name, {VoidCallback? onComplete}) {
    startTimerWithSeconds(minutes * 60, name, onComplete: onComplete);
  }

  void startTimerWithSeconds(int seconds, String name, {VoidCallback? onComplete}) {
    if (seconds <= 0) return;

    _timer?.cancel();
    _remainingSeconds = seconds;
    _totalSeconds = seconds;
    _timerName = name;
    _isRunning = true;
    _onComplete = onComplete;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _remainingSeconds--;
      notifyListeners();

      if (_remainingSeconds <= 0) {
        _isRunning = false;
        _timer?.cancel();
        notifyListeners();
        _onComplete?.call();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void resumeTimer() {
    if (!_isRunning && _remainingSeconds > 0) {
      _isRunning = true;
      notifyListeners();

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _remainingSeconds--;
        notifyListeners();

        if (_remainingSeconds <= 0) {
          _isRunning = false;
          _timer?.cancel();
          notifyListeners();
          _onComplete?.call();
        }
      });
    }
  }

  void cancelTimer() {
    _timer?.cancel();
    _remainingSeconds = 0;
    _totalSeconds = 0;
    _isRunning = false;
    _timerName = null;
    _onComplete = null;
    notifyListeners();
  }

  void addMinutes(int minutes) {
    _remainingSeconds += minutes * 60;
    _totalSeconds += minutes * 60;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
