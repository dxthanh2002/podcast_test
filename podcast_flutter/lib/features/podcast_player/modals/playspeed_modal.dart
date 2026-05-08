// playback_speed_modal.dart
import 'package:flutter/material.dart';

class PlaybackSpeedModal extends StatelessWidget {
  final double currentSpeed;
  final Function(double) onSpeedSelected;
  final VoidCallback onDone;

  const PlaybackSpeedModal({
    super.key,
    required this.currentSpeed,
    required this.onSpeedSelected,
    required this.onDone,
  });

  static const List<_SpeedData> _speeds = [
    _SpeedData(label: 'Slow', description: 'Take it easy', speed: 0.5),
    _SpeedData(
      label: 'Slightly Slow',
      description: 'Relaxed pace',
      speed: 0.75,
    ),
    _SpeedData(label: 'Normal', description: 'Natural pace', speed: 1.0),
    _SpeedData(label: 'Slightly Fast', description: 'Bit quicker', speed: 1.25),
    _SpeedData(label: 'Fast', description: 'Speedy & focused', speed: 1.5),
    _SpeedData(label: 'Max', description: 'Maximum efficiency', speed: 2.0),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 24),
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFF334155),
              borderRadius: BorderRadius.circular(3),
            ),
          ),

          // Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Playback Speed',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Choose how you want to listen',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Speed options grid (2 columns)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _speeds
                  .map(
                    (data) => _SpeedChip(
                      data: data,
                      isSelected: currentSpeed == data.speed,
                      onTap: () => onSpeedSelected(data.speed),
                    ),
                  )
                  .toList(),
            ),
          ),

          const SizedBox(height: 28),

          // Current speed display
          Text(
            '${currentSpeed}x',
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: Color(0xFF60A5FA),
              letterSpacing: -1,
            ),
          ),

          const SizedBox(height: 24),

          // Done button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ElevatedButton(
              onPressed: onDone,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0F172A),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                elevation: 8,
                shadowColor: Colors.black.withValues(alpha: 0.3),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== SPEED DATA ====================
class _SpeedData {
  final String label;
  final String description;
  final double speed;

  const _SpeedData({
    required this.label,
    required this.description,
    required this.speed,
  });
}

// ==================== SPEED CHIP ====================
class _SpeedChip extends StatelessWidget {
  final _SpeedData data;
  final bool isSelected;
  final VoidCallback onTap;

  const _SpeedChip({
    required this.data,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipWidth = (MediaQuery.of(context).size.width - 50) / 2; // 2 columns

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: chipWidth,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF60A5FA) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(color: const Color(0x4460A5FA), width: 2)
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF60A5FA).withValues(alpha: 0.3),
                    blurRadius: 16,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? const Color(0xFF0F172A)
                          : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    data.description,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? const Color(0xBF0F172A)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${data.speed}x',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: isSelected
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Extension method to easily show the modal
extension PlaybackSpeedModalExtension on BuildContext {
  Future<double?> showPlaybackSpeedModal({
    required double currentSpeed,
    required List<double> availableSpeeds,
  }) {
    return showModalBottomSheet<double>(
      context: this,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        double selectedSpeed = currentSpeed;

        return StatefulBuilder(
          builder: (context, setState) {
            return PlaybackSpeedModal(
              currentSpeed: selectedSpeed,
              onSpeedSelected: (speed) {
                setState(() {
                  selectedSpeed = speed;
                });
              },
              onDone: () {
                Navigator.pop(context, selectedSpeed);
              },
            );
          },
        );
      },
    );
  }
}
