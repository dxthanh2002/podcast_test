# Phase 02: Create BubbleService

## Goal
Create state management service for bubble visibility and position.

## Files to Create

### 1. `services/bubble_service.dart`

```dart
import 'package:flutter/material.dart';

enum SnapSide { left, right }

class BubbleService extends ChangeNotifier {
  // Singleton
  static final BubbleService _instance = BubbleService._internal();
  factory BubbleService() => _instance;
  BubbleService._internal();

  // State
  bool _isVisible = false;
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
```

## Implementation Steps

1. **Create file** `lib/services/bubble_service.dart`

2. **Export in services barrel** - Add to `lib/services/services.dart` (create if not exists):
   ```dart
   export 'bubble_service.dart';
   ```

## Integration Points

### Show bubble from PlayerScreen

```dart
// In player_screen.dart, when minimizing player:
BubbleService().show();
```

### Hide bubble when opening player

```dart
// In mini_player_bar.dart onTap:
BubbleService().hide();
```

## State Flow

```
User plays episode
    ↓
PlayerScreen minimizes
    ↓
BubbleService.show() called
    ↓
BubbleWidget visible via AnimatedBuilder
    ↓
User drags bubble
    ↓
On drag end → snap to edge → save snap side
    ↓
User taps bubble
    ↓
Navigate to player → BubbleService.hide()
```

## Testing

- Call `BubbleService().show()` from anywhere → bubble appears
- Call `BubbleService().hide()` → bubble disappears
- Toggle multiple times → no errors
