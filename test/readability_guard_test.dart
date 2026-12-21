import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no text in the app is set smaller than 12', () {
    final tooSmall = RegExp(r'fontSize:\s*(?:[0-9]|1[01])(?:\.\d+)?\b');
    final offenders = <String>[];

    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (tooSmall.hasMatch(lines[i])) offenders.add('${file.path}:${i + 1}');
      }
    }

    expect(offenders, isEmpty, reason: 'Small grey text is hard to read in sunlight. Use 12 or more.');
  });
}
