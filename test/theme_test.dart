import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/core/theme.dart';

void main() {
  // The text engine caches laid-out text without regard to how leading is shared, so a
  // proportional and an even style for the same words can swap places between runs.
  // Every style must use Material's even split.
  test('every Archivo style shares leading evenly', () {
    expect(archivo(14.5, 400, height: 1.45).leadingDistribution, TextLeadingDistribution.even);
    for (final name in themeNames) {
      for (final b in Brightness.values) {
        final t = appTheme(name, b).textTheme;
        final styles = [
          t.displayLarge, t.displayMedium, t.displaySmall, t.headlineLarge, t.headlineMedium, t.headlineSmall,
          t.titleLarge, t.titleMedium, t.titleSmall, t.bodyLarge, t.bodyMedium, t.bodySmall,
          t.labelLarge, t.labelMedium, t.labelSmall,
        ];
        for (final s in styles) {
          expect(s?.leadingDistribution, TextLeadingDistribution.even, reason: '$name $b ${s?.debugLabel}');
        }
      }
    }
  });
}
