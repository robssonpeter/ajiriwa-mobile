import 'package:ajiriwa/core/platform/screen_security.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <bool>[];

  setUp(() {
    ScreenSecurity.resetForTest();
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('net.ajiriwa.app/screen_security'),
      (call) async {
        calls.add((call.arguments as Map)['secure'] as bool);
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('net.ajiriwa.app/screen_security'), null);
  });

  test('turns on for the first screen and off when the last one closes', () async {
    ScreenSecurity.hold();
    await Future<void>.delayed(Duration.zero);
    expect(calls, [true]);

    ScreenSecurity.release();
    await Future<void>.delayed(Duration.zero);
    expect(calls, [true, false]);
  });

  test('two protected screens stacked: it stays on until both are closed', () async {
    ScreenSecurity.hold();
    ScreenSecurity.hold();
    await Future<void>.delayed(Duration.zero);
    expect(calls, [true], reason: 'switched on once');

    ScreenSecurity.release();
    await Future<void>.delayed(Duration.zero);
    expect(calls, [true], reason: 'one screen still needs it');

    ScreenSecurity.release();
    await Future<void>.delayed(Duration.zero);
    expect(calls, [true, false]);
  });

  test('releasing more than was held does nothing', () async {
    ScreenSecurity.release();
    await Future<void>.delayed(Duration.zero);
    expect(calls, isEmpty);
    expect(ScreenSecurity.holders, 0);
  });

  test('without the Android plugin (tests, other platforms) it does not throw', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('net.ajiriwa.app/screen_security'), null);
    ScreenSecurity.hold();
    ScreenSecurity.release();
    await Future<void>.delayed(Duration.zero);
  });
}
