import 'package:flutter/material.dart';

enum SnapSide { left, right }

class BubbleService extends ChangeNotifier {
  // Singleton
  static final BubbleService _instance = BubbleService._internal();
  factory BubbleService() => _instance;
  BubbleService._internal();

  // State
  bool _isVisible = true;
  SnapSide _snapSide = SnapSide.right;

  // Getters
  bool get isVisible => _isVisible;
  SnapSide get snapSide => _snapSide;

  // Show bubble
  void show() {
    if (!_isVisible) {
      _isVisible = true;
      notifyListeners();
    }
  }

  // Hide bubble
  void hide() {
    if (_isVisible) {
      _isVisible = false;
      notifyListeners();
    }
  }

  // Toggle visibility
  void toggle() {
    _isVisible = !_isVisible;
    notifyListeners();
  }

  // Set snap side
  void setSnapSide(SnapSide side) {
    _snapSide = side;
    notifyListeners();
  }
}
