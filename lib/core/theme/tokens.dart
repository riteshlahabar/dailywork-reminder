import 'package:flutter/material.dart';

/// Design tokens. Nothing in the app hard-codes a padding, radius or colour.
abstract final class Tokens {
  // 4pt spacing scale.
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
  static const double s6 = 32;
  static const double s7 = 48;

  static const double rCard = 22;
  static const double rButton = 20;
  static const double rPill = 999;

  /// Seed for the Material 3 scheme: deep indigo, so glass and gradient read
  /// properly on a dark background.
  static const Color seed = Color(0xFF4C4BE0);

  static const Color inkDeep = Color(0xFF07060F);
  static const Color inkViolet = Color(0xFF191436);

  static const LinearGradient pageDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [inkDeep, inkViolet],
  );

  static const LinearGradient pageLight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF4F4FB), Color(0xFFE6E5F6)],
  );

  static const LinearGradient action = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6E6BFF), Color(0xFF3C39C9)],
  );

  /// Behind the clock on the alarm screen.
  static const LinearGradient alarm = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2A1248), Color(0xFF0B0718)],
  );
}
