import 'package:ajiriwa/features/resume/domain/utils/cv_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hex colours go to Color and back', () {
    expect(colorFromHex('#10b981'), const Color(0xFF10B981));
    expect(hexFromColor(const Color(0xFF10B981)), '#10b981');
    expect(hexFromColor(colorFromHex('#a855f7')!), '#a855f7');
  });

  test('anything that is not #rrggbb is not a colour', () {
    expect(colorFromHex(null), isNull);
    expect(colorFromHex('10b981'), isNull);
    expect(colorFromHex('#fff'), isNull);
    expect(colorFromHex('red'), isNull);
  });

  test('the template\'s own palette comes first, then the current colour, then presets, with no repeats', () {
    final choices = cvColorChoices(palette: ['#112233', '#10B981'], current: ['#abcdef', '#112233']);

    expect(choices.take(3), ['#112233', '#10b981', '#abcdef']);
    expect(choices.toSet().length, choices.length, reason: 'no duplicates');
    expect(choices, containsAll(cvPresetColors));
  });

  test('junk in the palette is ignored; with nothing given the presets are offered', () {
    expect(cvColorChoices(palette: ['nope', 5, null]), cvPresetColors);
    expect(cvColorChoices(), cvPresetColors);
  });
}
