import 'package:flutter/material.dart';

class AutoScrollController extends ChangeNotifier {
  bool _isActive = false;
  double _speed = 1.0; // Pixels per tick? Or speed multiplier?

  bool get isActive => _isActive;
  double get speed => _speed;

  void toggle() {
    _isActive = !_isActive;
    notifyListeners();
  }

  void setActive(bool value) {
    if (_isActive != value) {
      _isActive = value;
      notifyListeners();
    }
  }

  void setSpeed(double value) {
    if (_speed != value) {
      _speed = value.clamp(0.5, 5.0); // Min/Max speed
      notifyListeners();
    }
  }

  void increaseSpeed() {
    setSpeed(_speed + 0.5);
  }

  void decreaseSpeed() {
    setSpeed(_speed - 0.5);
  }
}
