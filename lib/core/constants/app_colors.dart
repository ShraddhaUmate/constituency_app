import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const positive = Color(0xFF2E7D32);
  static const neutral = Color(0xFFF9A825);
  static const negative = Color(0xFFC62828);
  static const resolved = Color(0xFF2E7D32);
  static const pending = Color(0xFFEF6C00);

  static Color sentiment(String value) {
    switch (value) {
      case 'Positive':
        return positive;
      case 'Negative':
        return negative;
      default:
        return neutral;
    }
  }
}
