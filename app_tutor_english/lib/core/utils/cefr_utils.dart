import 'package:flutter/material.dart';
import '../theme/gdg_colors.dart';

/// Shared CEFR level utilities (consolidated from 4 files)
class CefrUtils {
  CefrUtils._();

  static Color getLevelColor(String level) {
    switch (level) {
      case 'A1':
        return GDGColors.googleGreen;
      case 'A2':
        return GDGColors.googleBlue;
      case 'B1':
        return GDGColors.googleYellow;
      case 'B2':
        return const Color(0xFFFF6D00);
      case 'C1':
        return GDGColors.googleRed;
      case 'C2':
        return const Color(0xFF9C27B0);
      default:
        return GDGColors.googleGreen;
    }
  }

  static String getLevelLabel(String level) {
    switch (level) {
      case 'A1':
        return 'Esencial';
      case 'A2':
        return 'Básico';
      case 'B1':
        return 'Intermedio';
      case 'B2':
        return 'Intermedio Alto';
      case 'C1':
        return 'Avanzado';
      case 'C2':
        return 'Maestría';
      default:
        return 'Esencial';
    }
  }

  static IconData getLevelIcon(String level) {
    switch (level) {
      case 'A1':
        return Icons.eco_rounded;
      case 'A2':
        return Icons.local_fire_department_rounded;
      case 'B1':
        return Icons.trending_up_rounded;
      case 'B2':
        return Icons.rocket_launch_rounded;
      case 'C1':
        return Icons.psychology_rounded;
      case 'C2':
        return Icons.workspace_premium_rounded;
      default:
        return Icons.eco_rounded;
    }
  }
}
