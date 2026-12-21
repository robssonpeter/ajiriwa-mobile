import 'dart:math';

import 'package:ajiriwa/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _luminance(Color c) {
  double channel(double v) => v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  test('button fills and green text meet the 4.5:1 minimum against white', () {
    expect(_contrast(AppTheme.primaryDeep, Colors.white), greaterThanOrEqualTo(4.5));
  });

  test('warning and danger text meet the minimum on white', () {
    expect(_contrast(AppTheme.warningText, Colors.white), greaterThanOrEqualTo(4.5));
    expect(_contrast(AppTheme.dangerText, Colors.white), greaterThanOrEqualTo(4.5));
  });
}
