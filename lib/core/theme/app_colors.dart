import 'package:flutter/material.dart';

abstract final class AppColors {
  // Primary - earthy green for agriculture
  static const primary = Color(0xFF2E7D32);
  static const primaryLight = Color(0xFF60AD5E);
  static const primaryDark = Color(0xFF005005);
  static const onPrimary = Color(0xFFFFFFFF);

  // Secondary - warm brown
  static const secondary = Color(0xFF795548);
  static const secondaryLight = Color(0xFFA98274);
  static const secondaryDark = Color(0xFF4B2C20);
  static const onSecondary = Color(0xFFFFFFFF);

  // Surface / background
  static const surfaceLight = Color(0xFFFAFAFA);
  static const surfaceDark = Color(0xFF121212);

  // Semantic
  static const error = Color(0xFFD32F2F);
  static const warning = Color(0xFFF9A825);
  static const success = Color(0xFF388E3C);
  static const info = Color(0xFF1976D2);
}
