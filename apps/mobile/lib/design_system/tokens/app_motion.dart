import 'package:flutter/material.dart';

class AppMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration aiPlayback = Duration(milliseconds: 1000);
  static const Duration scanline = Duration(milliseconds: 1500);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve ai = Curves.easeInOut;
  static const Curve scan = Curves.linear;
}
