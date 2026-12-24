import 'package:ajiriwa/core/push/push_actions.dart';
import 'package:ajiriwa/l10n/app_localizations_en.dart';
import 'package:ajiriwa/l10n/app_localizations_sw.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = AppLocalizationsEn();

  test('an assessment offers Start now and a reminder in an hour', () {
    expect(PushActions.buttonsFor('assessment_invitation', en),
        [(PushActions.open, 'Start now'), (PushActions.remindIn1Hour, 'Remind me in 1 hour')]);
    expect(PushActions.buttonsFor('assessment_reminder', en).first.$1, PushActions.open);
  });

  test('interviews, unfinished applications and job matches get their own buttons; others none', () {
    expect(PushActions.buttonsFor('interview_reminder', en).first.$2, 'View interview');
    expect(PushActions.buttonsFor('draft_application_reminder', en),
        [(PushActions.open, 'Continue applying'), (PushActions.remindIn3Hours, 'Remind me later')]);
    expect(PushActions.buttonsFor('promoted_job_match', en).first.$2, 'View job');
    expect(PushActions.buttonsFor('application_reply', en), isEmpty);
    expect(PushActions.buttonsFor(null, en), isEmpty);
  });

  test('the buttons follow the app language', () {
    expect(PushActions.buttonsFor('assessment_invitation', AppLocalizationsSw()).first.$2, 'Anza sasa');
  });

  test('remind me waits an hour or three; opening does not wait', () {
    expect(PushActions.delayFor(PushActions.remindIn1Hour), const Duration(hours: 1));
    expect(PushActions.delayFor(PushActions.remindIn3Hours), const Duration(hours: 3));
    expect(PushActions.delayFor(PushActions.open), isNull);
    expect(PushActions.delayFor(null), isNull);
  });

  test('a notification carries its screen and its data, to show again for a reminder', () {
    final data = {'type': 'assessment_invitation', 'title': 'Assessment', 'url': '/assessment/tok1'};
    final (path, back) = PushActions.readPayload(PushActions.payloadFor(data));
    expect(path, '/assessments/tok1');
    expect(back, data);
    // Older notifications carried only the path.
    expect(PushActions.readPayload('/interviews').$1, '/interviews');
  });

  test('a reminder replaces its notification instead of adding a second one', () {
    final data = {'type': 'assessment_invitation', 'title': 'Assessment', 'url': '/assessment/tok1'};
    expect(PushActions.idFor(data), PushActions.idFor(Map.of(data)));
    expect(PushActions.idFor(data), isNonNegative);
  });
}
