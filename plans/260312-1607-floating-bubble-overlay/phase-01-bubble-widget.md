# Phase 01: Create BubbleWidget

## Goal
Create the floating bubble widget with drag gesture and edge snapping.

## Files to Create

### 1. `widgets/floating_bubble.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/bubble_service.dart';

class FloatingBubble extends StatefulWidget {
  const FloatingBubble({super.key});

  @override
  State<FloatingBubble> createState() => _FloatingBubbleState();
}

class _FloatingBubbleState extends State<FloatingBubble> {
  final BubbleService _service = BubbleService();

  // Drag state
  Offset _dragOffset = Offset.zero;
  Offset _currentPosition = const Offset(16, 100); // Initial position (right side)

  // Screen dimensions (set in build)
  double _screenWidth = 0;
  double _screenHeight = 0;

  // Bubble size
  static const double _bubbleSize = 56;

  @override
  Widget build(BuildContext context) {
    // Get screen size
    final size = MediaQuery.of(context).size;
    _screenWidth = size.width;
    _screenHeight = size.height;

    return AnimatedBuilder(
      animation: _service,
      builder: (context, child) {
        if (!_service.isVisible) return const SizedBox.shrink();

        return Stack(
          children: [
            Positioned(
              left: _currentPosition.dx,
              top: _currentPosition.dy,
              child: GestureDetector(
                onPanStart: _onDragStart,
                onPanUpdate: _onDragUpdate,
                onPanEnd: _onDragEnd,
                child: _buildBubble(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBubble() {
    return Container(
      width: _bubbleSize,
      height: _bubbleSize,
      decoration: BoxDecoration(
        color: const Color(0xFF3B82F6), // Primary blue
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.headphones,
        color: Colors.white,
        size: 24,
      ),
    )
    .animate() // Entry animation
    .scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 300.ms)
    .fadeIn(duration: 300.ms);
  }

  void _onDragStart(DragStartDetails details) {
    _dragOffset = details.globalPosition - _currentPosition;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _currentPosition = details.globalPosition - _dragOffset;

      // Constrain to screen bounds
      _currentPosition = Offset(
        _currentPosition.dx.clamp(0, _screenWidth - _bubbleSize),
        _currentPosition.dy.clamp(100, _screenHeight - _bubbleSize - 100),
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    // Snap to nearest edge
    final centerX = _currentPosition.dx + _bubbleSize / 2;
    final snapToRight = centerX > _screenWidth / 2;

    final targetX = snapToRight
        ? _screenWidth - _bubbleSize - 16
        : 16;

    setState(() {
      _currentPosition = Offset(targetX, _currentPosition.dy);
    });

    _service.setSnapSide(snapToRight ? SnapSide.right : SnapSide.left);
  }
}
```

## Implementation Steps

1. **Create directory** if not exists:
   ```bash
   mkdir -p lib/widgets
   ```

2. **Create file** `lib/widgets/floating_bubble.dart` with content above

3. **Add barrel export** to `lib/widgets/widgets.dart` (create if not exists):
   ```dart
   export 'floating_bubble.dart';
   ```

## Testing

- Run app, bubble should appear
- Drag bubble around screen
- Release - bubble snaps to nearest edge
- Animation smooth, no overflow

## Notes

- Initial position: right side, 100px from top
- Snap margin: 16px from edge
- Constrain Y: 100px from top, 100px from bottom (avoid nav/status bar)
- Use `AnimatedPositioned` if time allows for smoother snap
