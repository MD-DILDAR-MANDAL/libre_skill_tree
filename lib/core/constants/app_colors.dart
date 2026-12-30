import 'package:flutter/material.dart';

class AppPalette {
  const AppPalette({
    required this.isOled,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.navBar,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.emptyCell,
  });

  final bool isOled;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color navBar;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color emptyCell;

  static const AppPalette classic = AppPalette(
    isOled: false,
    background: Color(0xFF0B1026),
    surface: Color(0xFF141B3D),
    surfaceElevated: Color(0xFF1D2654),
    navBar: Color(0xFF0E1430),
    border: Color(0xFF283366),
    textPrimary: Color(0xFFF5F7FF),
    textSecondary: Color(0xFFB4BEE6),
    textMuted: Color(0xFF7B87B8),
    emptyCell: Color(0xFF1F2852),
  );

  static const AppPalette oled = AppPalette(
    isOled: true,
    background: Color(0xFF000000),
    surface: Color(0xFF101218),
    surfaceElevated: Color(0xFF191D28),
    navBar: Color(0xFF06070A),
    border: Color(0xFF252B3B),
    textPrimary: Color(0xFFF5F7FF),
    textSecondary: Color(0xFFB0B8CC),
    textMuted: Color(0xFF6F7890),
    emptyCell: Color(0xFF1E222E),
  );

  static AppPalette of({required bool oledMode}) => oledMode ? oled : classic;
}

class AppColors {
  AppColors._();

  // Default tokens kept for widgets/dialogs that don't yet thread AppPalette.
  static const Color appBackground = Color(0xFF0B1026);
  static const Color backgroundDark = Color(0xFF0E1430);
  static const Color surfaceCard = Color(0xFF141B3D);
  static const Color surfaceElevated = Color(0xFF1D2654);
  static const Color borderSubtle = Color(0xFF283366);

  static const Color accentOrange = Color(0xFFFF6B4A);
  static const Color accentAmber = Color(0xFFFBBF24);
  static const Color textPrimary = Color(0xFFF5F7FF);
  static const Color textSecondary = Color(0xFFB4BEE6);
  static const Color lockedFill = Color(0xFF1A1F36);
  static const Color lockedBorder = Color(0xFF566085);

  // Level colors
  static const Color rootRing = Color(0xFF94A3B8);
  static const Color rootAccent = Color(0xFFCBD5E1);
  static const Color rookieRing = Color(0xFF3B82F6);
  static const Color rookieAccent = Color(0xFF38BDF8);
  static const Color veteranRing = Color(0xFF10B981);
  static const Color veteranAccent = Color(0xFF34D399);
  static const Color masterRing = Color(0xFFA855F7);
  static const Color masterAccent = Color(0xFFFBBF24);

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

  static Color categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'programming':
        return const Color(0xFF38BDF8);
      case 'career':
        return const Color(0xFFA78BFA);
      case 'systems':
        return const Color(0xFF2DD4BF);
      case 'health':
        return const Color(0xFF34D399);
      case 'finance':
        return const Color(0xFFFBBF24);
      case 'lifestyle':
        return const Color(0xFFFB7185);
      case 'music':
        return const Color(0xFFF472B6);
      case 'creative':
        return const Color(0xFFFB923C);
      case 'languages':
        return const Color(0xFF818CF8);
      case 'games':
        return const Color(0xFFA3E635);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  static IconData categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'programming':
        return Icons.code;
      case 'career':
        return Icons.work_outline;
      case 'systems':
        return Icons.terminal;
      case 'health':
        return Icons.favorite_outline;
      case 'finance':
        return Icons.savings_outlined;
      case 'lifestyle':
        return Icons.restaurant_outlined;
      case 'music':
        return Icons.music_note;
      case 'creative':
        return Icons.palette_outlined;
      case 'languages':
        return Icons.translate;
      case 'games':
        return Icons.extension_outlined;
      default:
        return Icons.account_tree_outlined;
    }
  }
}
