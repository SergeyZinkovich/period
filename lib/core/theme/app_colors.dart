import 'package:flutter/material.dart';
import '../../features/tasks/domain/services/task_progress_calculator.dart';

class AppColors {
  // Brand / Seed color
  static const Color primarySeed = Color(0xFF3F51B5);

  // Status colors for task progress
  static const Color statusGreen = Color(0xFF2E7D32);
  static const Color statusGreenLight = Color(0xFFE8F5E9);
  static const Color statusOrange = Color(0xFFEF6C00);
  static const Color statusOrangeLight = Color(0xFFFFF3E0);
  static const Color statusRed = Color(0xFFC62828);
  static const Color statusRedLight = Color(0xFFFFEBEE);

  static Color getStatusColor(TaskProgressStatus status, {bool isDark = false}) {
    switch (status) {
      case TaskProgressStatus.low:
        return isDark ? const Color(0xFF81C784) : statusGreen;
      case TaskProgressStatus.approaching:
        return isDark ? const Color(0xFFFFB74D) : statusOrange;
      case TaskProgressStatus.dueOrOverdue:
        return isDark ? const Color(0xFFE57373) : statusRed;
    }
  }

  static Color getStatusContainerColor(TaskProgressStatus status, {bool isDark = false}) {
    switch (status) {
      case TaskProgressStatus.low:
        return isDark ? const Color(0xFF1B4323) : statusGreenLight;
      case TaskProgressStatus.approaching:
        return isDark ? const Color(0xFF4A2800) : statusOrangeLight;
      case TaskProgressStatus.dueOrOverdue:
        return isDark ? const Color(0xFF4E1616) : statusRedLight;
    }
  }
}
