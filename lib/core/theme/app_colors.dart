import 'package:flutter/material.dart';

const brandPurple = Color(0xFF2B1950);
const accentPurple = Color(0xFF4D2C8D);
const bodyMediumText = Color(0xFF827292);
const labelLargeText = Color(0xFFC9C0D8);
const titleLargeText = Color(0xFFFFFFFF);
const titleMediumText = Color(0xFffef7ff);

// Onboarding screen colors
const Color backgroundColor = Color(0xFF2C1950);
const Color cardColor = Color(0xFF463563);
const Color mutedTextColor = Color(0xFF716580);

final ColorScheme appColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: brandPurple,
  onPrimary: titleLargeText,
  secondary: accentPurple,
  onSecondary: titleLargeText,
  tertiary: cardColor,
  onTertiary: titleLargeText,
  error: const Color(0xFFBA1A1A),
  onError: titleLargeText,
  surface: const Color(0xFFFEF7FF),
  onSurface: const Color(0xFF20172E),
  surfaceContainerLowest: titleLargeText,
  outline: const Color(0xFF7A7580),
  outlineVariant: const Color(0xFFCBC4D0),
);

final ThemeData light = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: appColorScheme,
  textTheme: ThemeData.light().textTheme,
);
