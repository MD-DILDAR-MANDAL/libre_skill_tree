import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color appBackground = Color(0xFF151a7d);
  static const Color backgroundDark = Color(0xFF0E1257);
  static const Color surfaceCard = Color(0xFF1D2494);
  static const Color surfaceElevated = Color(0xFF2730AD);
  static const Color accentOrange = Colors.deepOrangeAccent;
  static const Color accentAmber = Colors.amber;
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB8C0F0);
  static const Color lockedFill = Color(0xFF252A54);
  static const Color lockedBorder = Color(0xFF5A628F);

  // Level colors
  static const Color rootRing = Color(0xFF90A4AE);
  static const Color rootAccent = Color(0xFFCFD8DC);
  static const Color rookieRing = Colors.blueAccent;
  static const Color rookieAccent = Color(0xFF40C4FF);
  static const Color veteranRing = Color(0xFF00E676);
  static const Color veteranAccent = Color(0xFF1DE9B6);
  static const Color masterRing = Colors.purpleAccent;
  static const Color masterAccent = Color(0xFFFFD54F);

  static Color levelColor(int level) {
    switch (level) {
      case 1:
        return rookieRing;
      case 2:
        return veteranRing;
      case 3:
        return masterRing;
      default:
        return rootRing;
    }
  }

  static Color levelAccent(int level) {
    switch (level) {
      case 1:
        return rookieAccent;
      case 2:
        return veteranAccent;
      case 3:
        return masterAccent;
      default:
        return rootAccent;
    }
  }

  static String levelLabel(int level) {
    switch (level) {
      case 1:
        return 'Rookie';
      case 2:
        return 'Veteran';
      case 3:
        return 'Master';
      default:
        return 'Root';
    }
  }
}
