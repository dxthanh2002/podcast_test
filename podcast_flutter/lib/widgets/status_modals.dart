import 'package:flutter/material.dart';
import '../theme/colors.dart';

enum StatusType { success, error }

class StatusModal extends StatelessWidget {
  final StatusType type;
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback? onButtonPressed;

  const StatusModal({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    this.buttonText = 'Close',
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isSuccess = type == StatusType.success;
    final primaryColor = isSuccess ? AppColors.success : AppColors.error;
    final icon = isSuccess ? Icons.check_circle_outline : Icons.error_outline;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      decoration: const BoxDecoration(
        color: AppColors.slate900,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decorative bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.slate700.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 32),

          // Status Icon with background glow
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withValues(alpha: 0.1),
                ),
              ),
              Icon(
                icon,
                size: 64,
                color: primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate100,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Message
          Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.slate400,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Action Button
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onButtonPressed?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.slate800,
              foregroundColor: AppColors.slate100,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: AppColors.slate700.withValues(alpha: 0.5),
                ),
              ),
              elevation: 0,
            ),
            child: Text(
              buttonText,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  static Future<void> show(
    BuildContext context, {
    required StatusType type,
    required String title,
    required String message,
    String buttonText = 'Done',
    VoidCallback? onButtonPressed,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatusModal(
        type: type,
        title: title,
        message: message,
        buttonText: buttonText,
        onButtonPressed: onButtonPressed,
      ),
    );
  }
}
