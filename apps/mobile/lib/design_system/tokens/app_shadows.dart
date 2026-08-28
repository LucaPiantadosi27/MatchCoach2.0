import 'package:flutter/material.dart';

class AppShadows {
  static const BoxShadow soft = BoxShadow(
    color: Color(0x40070708),
    blurRadius: 12,
    offset: Offset(0, 4),
  );

  static const BoxShadow glow = BoxShadow(
    color: Color(0x402FA36A),
    blurRadius: 16,
    spreadRadius: 0,
  );

  static const List<BoxShadow> glowList = [glow];
}
