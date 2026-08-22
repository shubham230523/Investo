import 'package:flutter/material.dart';

class AppRadius {
  static const double xs = 4.0;
  static const double s = 8.0;
  static const double m = 12.0;
  static const double l = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  static BorderRadius get bXs => BorderRadius.circular(xs);
  static BorderRadius get bS => BorderRadius.circular(s);
  static BorderRadius get bM => BorderRadius.circular(m);
  static BorderRadius get bL => BorderRadius.circular(l);
  static BorderRadius get bXl => BorderRadius.circular(xl);
  static BorderRadius get bFull => BorderRadius.circular(999);
}
