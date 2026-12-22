import 'package:ajiriwa/features/auth/domain/repositories/auth_repository.dart';
import 'package:ajiriwa/features/auth/presentation/bloc/bloc.dart';
import 'package:ajiriwa/features/auth/presentation/screens/register_screen.dart';
import 'package:ajiriwa/features/onboarding/presentation/screens/cv_choice_screen.dart';
import 'package:ajiriwa/l10n/app_localizations_en.dart';
import 'package:ajiriwa/l10n/app_localizations_sw.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/localized_app.dart';

class _UnusedAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(Widget child) => localizedApp(
      BlocProvider<AuthBloc>.value(value: AuthBloc(authRepository: _UnusedAuthRepository()), child: child),
      locale: const Locale('sw'),
    );

void main() {
  final sw = AppLocalizationsSw();
  final en = AppLocalizationsEn();

  testWidgets('sign-up opens in Swahili', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const RegisterScreen()));

    expect(find.text('Fungua akaunti yako'), findsOneWidget);
    expect(find.text('Endelea na Google'), findsOneWidget);
    expect(find.text('Jina kamili'), findsWidgets);
    expect(find.text('Endelea'), findsOneWidget);
  });

  testWidgets('the CV choice is in Swahili', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(const CvChoiceScreen()));

    expect(find.text('Pakia CV yangu'), findsOneWidget);
    expect(find.text('Nitajaza mwenyewe'), findsOneWidget);
    expect(find.text('Takriban dakika 5'), findsOneWidget);
  });

  test('amounts and names are put into the sentences', () {
    expect(sw.payAmount('TZS 500'), 'Lipa TZS 500');
    expect(sw.payAmountOnce('TZS 500'), 'Lipa TZS 500 mara moja');
    expect(sw.unlockFeature('Kuboresha CV'), 'Fungua Kuboresha CV');
    expect(sw.featureNotSwitchedOn('Kuboresha CV'), 'Kuboresha CV haijawashwa kwenye akaunti yako.');
    expect(sw.balanceNotEnough('TZS 100'), 'Halitoshi: una TZS 100');
    expect(sw.niceToMeetYou('Peter'), 'Karibu, Peter');
    expect(en.niceToMeetYou('Peter'), 'Nice to meet you, Peter');
  });

  test('the terms sentence reads naturally around its two links', () {
    expect('${sw.termsPrefix}${sw.termsWord}${sw.termsAnd}${sw.privacyPolicy}.',
        'Kwa kufungua akaunti unakubali Masharti na Sera ya Faragha.');
  });
}
