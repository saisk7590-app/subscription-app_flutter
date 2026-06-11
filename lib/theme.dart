import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color primaryPurple = Color(0xFF8B5CF6);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentRed = Color(0xFFEF4444);
  static const Color bgGrey = Color(0xFFF3F4F6);

  static const List<Color> chartColors = [
    primaryBlue,
    primaryPurple,
    accentCyan,
    accentGreen,
    accentAmber,
  ];

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, primaryPurple],
  );

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryBlue),
        scaffoldBackgroundColor: bgGrey,
        cardTheme: CardThemeData(
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
        ),
      );

  static Color categoryColor(String cat) {
    const map = {
      'OTT': primaryBlue,
      'Mobile': primaryPurple,
      'Internet': accentCyan,
      'Software': accentGreen,
      'Cloud Storage': accentAmber,
      'Gaming': accentRed,
    };
    return map[cat] ?? primaryBlue;
  }

  static IconData categoryIcon(String cat) {
    const map = {
      'OTT': Icons.tv_rounded,
      'Mobile': Icons.smartphone_rounded,
      'Internet': Icons.wifi_rounded,
      'Software': Icons.code_rounded,
      'Cloud Storage': Icons.cloud_rounded,
      'Gaming': Icons.sports_esports_rounded,
    };
    return map[cat] ?? Icons.subscriptions_rounded;
  }
}
