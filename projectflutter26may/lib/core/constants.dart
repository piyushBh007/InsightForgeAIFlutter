import 'package:flutter/material.dart';

class AppColors {
  // Deep obsidian/space dark background colors
  static const Color backgroundObsidian = Color(0xFF07080D);
  static const Color backgroundSurface = Color(0xFF0F111E);
  static const Color backgroundCard = Color(0x1A0F111E); // Semi-transparent for glassmorphism
  
  // Neon Cyber Accents
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color electricBlue = Color(0xFF0055FF);
  static const Color neonPink = Color(0xFFFE00F2);
  static const Color cyberPurple = Color(0xFF8A2BE2);
  
  // Enterprise Dashboard Palette
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  
  // Functional Colors
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);
  
  // Premium Gradients
  static const LinearGradient cyberGradient = LinearGradient(
    colors: [neonCyan, electricBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [neonPink, cyberPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [
      Color(0x261E293B), // 15% opacity Slate
      Color(0x0F0F172A), // 6% opacity Slate
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient borderGradient = LinearGradient(
    colors: [
      Color(0x3300F0FF), // 20% opacity Neon Cyan
      Color(0x1A0055FF), // 10% opacity Electric Blue
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppGlows {
  static List<BoxShadow> cyanGlow({double blur = 12.0, double spread = 1.0}) => [
    BoxShadow(
      color: AppColors.neonCyan.withOpacity(0.3),
      blurRadius: blur,
      spreadRadius: spread,
    ),
  ];

  static List<BoxShadow> pinkGlow({double blur = 12.0, double spread = 1.0}) => [
    BoxShadow(
      color: AppColors.neonPink.withOpacity(0.3),
      blurRadius: blur,
      spreadRadius: spread,
    ),
  ];

  static List<BoxShadow> blueGlow({double blur = 12.0, double spread = 1.0}) => [
    BoxShadow(
      color: AppColors.electricBlue.withOpacity(0.3),
      blurRadius: blur,
      spreadRadius: spread,
    ),
  ];
}
