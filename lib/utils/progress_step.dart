import 'package:flutter/material.dart';

import 'app_color.dart';

class ProgressStep extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final bool isCompleted;

  const ProgressStep({
    super.key,
    required this.icon,
    required this.isActive,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color iconColor;

    if (isCompleted) {
      backgroundColor = AppColors.primary;
      iconColor = Colors.white;
    } else if (isActive) {
      backgroundColor = AppColors.primary;
      iconColor = Colors.white;
    } else {
      backgroundColor = Colors.grey[300]!;
      iconColor = Colors.grey[600]!;
    }

    return Padding(
      padding: const EdgeInsets.only(
        left: 10,
        right: 10,
      ),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isCompleted ? Icons.check : icon,
          color: iconColor,
          size: 28,
        ),
      ),
    );
  }
}