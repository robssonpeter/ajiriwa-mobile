import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // The login screen once shipped with a real email and password typed into its fields.
  test('no sign-in details are written into the app', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final src = f.readAsStringSync();
      if (RegExp(r'''(email|password)\w*Controller\.text\s*=\s*['"][^'"]+['"]''', caseSensitive: false).hasMatch(src) ||
          RegExp(r'''TextEditingController\(\s*text:\s*['"][^'"]*@''').hasMatch(src)) {
        offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
