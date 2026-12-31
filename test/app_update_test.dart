import 'package:ajiriwa/core/config/app_config.dart';
import 'package:ajiriwa/core/update/app_update.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

class _Fixed implements AppUpdateService {
  final UpdateInfo info;
  _Fixed(this.info);
  @override
  AppConfig get config => throw UnimplementedError();
  @override
  Future<UpdateInfo> check() async => info;
}

void main() {
  test('versions compare by number, segment by segment', () {
    expect(compareVersions('1.10.0', '1.2.0'), greaterThan(0));
    expect(compareVersions('1.0.0', '1.0.1'), lessThan(0));
    expect(compareVersions('1.0', '1.0.0'), 0);
    expect(compareVersions('2.0.0-rc1', '2.0.0'), 0);
  });

  test('below the minimum must update; behind the newest may; otherwise nothing', () {
    const server = AppUpdateConfig(latestVersion: '1.2.0', minVersion: '1.1.0', url: 'https://x/apk');
    expect(decideUpdate(current: '1.0.0', server: server).status, UpdateStatus.required);
    final soft = decideUpdate(current: '1.1.5', server: server);
    expect(soft.status, UpdateStatus.available);
    expect(soft.url, 'https://x/apk');
    expect(decideUpdate(current: '1.2.0', server: server).status, UpdateStatus.upToDate);
  });

  test('the store can announce an update on its own', () {
    expect(decideUpdate(current: '1.0.0', server: AppUpdateConfig.none, playUpdate: true).status, UpdateStatus.available);
    final ios = decideUpdate(current: '1.0.0', server: AppUpdateConfig.none, storeVersion: '1.0.1', storeUrl: 'https://apps.apple.com/x');
    expect(ios.status, UpdateStatus.available);
    expect(ios.url, 'https://apps.apple.com/x');
  });

  test('the server block is read from app-config', () {
    final c = AppUpdateConfig.fromJson({'latest_version': '1.0.1', 'min_version': '', 'url': 'https://p'});
    expect(c.latestVersion, '1.0.1');
    expect(c.minVersion, isNull);
    expect(AppUpdateConfig.fromJson(null).latestVersion, isNull);
  });

  Future<void> open(WidgetTester tester, UpdateInfo info) async {
    resetUpdatePromptForTest();
    await tester.pumpWidget(localizedApp(Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => promptForUpdateIfNeeded(context, service: _Fixed(info)),
          child: const Text('go'),
        ),
      ),
    )));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new version can wait', (tester) async {
    await open(tester, const UpdateInfo(UpdateStatus.available, url: 'https://p'));
    expect(find.text('A new version is ready'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('A new version is ready'), findsNothing);
  });

  testWidgets('below the minimum there is no way past it', (tester) async {
    await open(tester, const UpdateInfo(UpdateStatus.required, url: 'https://p'));
    expect(find.text('Please update Ajiriwa'), findsOneWidget);
    expect(find.text('Not now'), findsNothing);
    await tester.tapAt(const Offset(5, 5)); // the barrier
    await tester.pumpAndSettle();
    expect(find.text('Please update Ajiriwa'), findsOneWidget);
  });

  testWidgets('up to date: nothing is shown', (tester) async {
    await open(tester, const UpdateInfo(UpdateStatus.upToDate));
    expect(find.byType(AlertDialog), findsNothing);
  });
}
