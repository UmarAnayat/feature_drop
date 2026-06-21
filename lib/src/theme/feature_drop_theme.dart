import 'package:flutter/material.dart';

/// Premium color tokens for light and dark feature drop surfaces.
class FeatureDropTheme {
  const FeatureDropTheme({
    required this.primary,
    required this.surfaceLight,
    required this.surfaceDark,
    required this.textPrimaryLight,
    required this.textSecondaryLight,
    required this.borderLight,
    required this.borderDark,
    required this.rowBackgroundDark,
    required this.brightness,
  });

  final Color primary;
  final Color surfaceLight;
  final Color surfaceDark;
  final Color textPrimaryLight;
  final Color textSecondaryLight;
  final Color borderLight;
  final Color borderDark;
  final Color rowBackgroundDark;
  final Brightness brightness;

  bool get isDark => brightness == Brightness.dark;

  Color get surface => isDark ? surfaceDark : surfaceLight;

  Color get textPrimary =>
      isDark ? Colors.white : textPrimaryLight;

  Color get textSecondary =>
      isDark ? Colors.white.withValues(alpha: 0.7) : textSecondaryLight;

  Color get border => isDark ? borderDark : borderLight;

  /// Default Material 3-inspired palette from the Day 2 spec.
  factory FeatureDropTheme.material3({Brightness brightness = Brightness.light}) {
    return FeatureDropTheme(
      primary: const Color(0xFF4F46E5),
      surfaceLight: const Color(0xFFFFFFFF),
      surfaceDark: const Color(0xFF0B0B0F),
      textPrimaryLight: const Color(0xFF0F172A),
      textSecondaryLight: const Color(0xFF64748B),
      borderLight: const Color(0xFFE2E8F0),
      borderDark: const Color(0x1AFFFFFF),
      rowBackgroundDark: const Color(0xFF1C1C1E),
      brightness: brightness,
    );
  }

  /// Per-feature accent palette rotation.
  static const accentIndigo = Color(0xFF6366F1);
  static const accentBlue = Color(0xFF3B82F6);
  static const accentTeal = Color(0xFF14B8A6);
  static const accentEmerald = Color(0xFF10B981);
  static const accentViolet = Color(0xFF8B5CF6);

  static const defaultAccents = [
    accentIndigo,
    accentBlue,
    accentTeal,
    accentEmerald,
    accentViolet,
  ];

  Color accentForIndex(int index) =>
      defaultAccents[index % defaultAccents.length];
}
