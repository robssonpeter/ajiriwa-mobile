import 'package:ajiriwa/core/network/app_identity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('an install id is random and 32 hex characters', () {
    final a = AppIdentity.newInstallId(), b = AppIdentity.newInstallId();
    expect(a, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(a, isNot(b));
  });

  test('the install id is made once and kept', () async {
    SharedPreferences.setMockInitialValues({});
    final h = await AppIdentity.headers();
    expect(h['X-App-Install'], matches(RegExp(r'^[0-9a-f]{32}$')));
    expect((await SharedPreferences.getInstance()).getString('app_install_id'), h['X-App-Install']);
  });
}
