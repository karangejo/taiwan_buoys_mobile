import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFBEF9FF);
  static const Color primary = Color(0xFF2E8BE8);
  static const Color accent = Color(0xFFCE825C);
  static const Color headerGreenTop = Color(0xFFB2FA9D);
  static const Color headerBrownMid = Color(0xFFCE825C);
  static const Color headerBlueBot = Color(0xFF2E8BE8);
  static const Color chartBrown = Color(0x99CE825C);
  static const Color chartPurple = Color(0xCC3710FF);

  static const List<Color> dayColors = [
    Colors.blue,
    Color(0xFF4CAF50),
    Colors.amber,
    Colors.orange,
    Colors.red,
    Colors.purple,
    Colors.pink,
  ];

  static Color forDateTime(DateTime dt) => dayColors[dt.weekday - 1];
}
