import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../features/queue/queue_modal.dart';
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
  Offset _currentPosition = const Offset(_snapMargin, _initialTop);

  // Screen dimensions (set in build)
  double _screenWidth = 0;
  double _screenHeight = 0;

  // Constants
  static const double _bubbleSize = 56;
  static const double _snapMargin = 16;
  static const double _initialTop = 100;
  static const double _minTop = 100;
  static const double _bottomMargin = 100;

  @override
  Widget build(BuildContext context) {
    // Get screen size
    final size = MediaQuery.of(context).size;
    _screenWidth = size.width;
    _screenHeight = size.height;

    return AnimatedBuilder(
      animation: _service,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              left: _currentPosition.dx,
              top: _currentPosition.dy,
              child: GestureDetector(
                onTap: _onTap,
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
            color: Colors.black.withValues(alpha: 0.3),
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
        _currentPosition.dy.clamp(_minTop, _screenHeight - _bubbleSize - _bottomMargin),
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    // Snap to nearest edge
    final centerX = _currentPosition.dx + _bubbleSize / 2;
    final snapToRight = centerX > _screenWidth / 2;

    final targetX = snapToRight
        ? _screenWidth - _bubbleSize - _snapMargin
        : _snapMargin;

    setState(() {
      _currentPosition = Offset(targetX, _currentPosition.dy);
    });

    _service.setSnapSide(snapToRight ? SnapSide.right : SnapSide.left);
  }

  void _onTap() {
    showQueueModal(context);
  }
}
