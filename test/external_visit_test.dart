import 'package:ajiriwa/features/jobs/domain/utils/external_visit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 22, 8);

  group('ExternalVisit', () {
    test('records the pages in order, without what follows ? or #', () {
      final visit = ExternalVisit(now: t0);
      visit.navigatedTo('https://careers.acme.com/jobs/42?token=secret&email=a@b.com#apply', now: t0);
      visit.navigatedTo('https://careers.acme.com/apply/form', now: t0.add(const Duration(seconds: 20)));

      expect(visit.pages.map((p) => p.url), [
        'https://careers.acme.com/jobs/42',
        'https://careers.acme.com/apply/form',
      ]);
      expect(visit.toJson()['pages'].toString(), isNot(contains('secret')));
    });

    test('a reload or a page that only changes its query is not a new page', () {
      final visit = ExternalVisit(now: t0);
      visit.navigatedTo('https://acme.com/jobs?page=1', now: t0);
      visit.navigatedTo('https://acme.com/jobs?page=2', now: t0);
      visit.navigatedTo('https://acme.com/jobs', now: t0);

      expect(visit.pages, hasLength(1));
    });

    test('lists each site once, in the order first seen', () {
      final visit = ExternalVisit(now: t0);
      visit.navigatedTo('https://acme.com/a', now: t0);
      visit.navigatedTo('https://login.workday.com/x', now: t0);
      visit.navigatedTo('https://acme.com/b', now: t0);

      expect(visit.hosts, ['acme.com', 'login.workday.com']);
    });

    test('only web pages are recorded', () {
      final visit = ExternalVisit(now: t0);
      visit.navigatedTo('mailto:hr@acme.com', now: t0);
      visit.navigatedTo('tel:+255700000000', now: t0);
      visit.navigatedTo('javascript:alert(1)', now: t0);
      visit.navigatedTo('not a url', now: t0);

      expect(visit.pages, isEmpty);
    });

    test('knows how long the visit lasted', () {
      final visit = ExternalVisit(now: t0);

      expect(visit.duration(now: t0.add(const Duration(minutes: 3))), const Duration(minutes: 3));
      expect(visit.toJson(now: t0.add(const Duration(seconds: 90)))['seconds'], 90);
    });
  });

  group('opensInApp', () {
    test('web pages open in the app, everything else in the app made for it', () {
      expect(opensInApp('https://www.ajiriwa.net/jobs'), isTrue);
      expect(opensInApp('http://acme.com'), isTrue);
      expect(opensInApp('mailto:hr@acme.com'), isFalse);
      expect(opensInApp('tel:+255700000000'), isFalse);
      expect(opensInApp('whatsapp://send?text=hi'), isFalse);
      expect(opensInApp('intent://scan/#Intent;end'), isFalse);
      expect(opensInApp('https://'), isFalse);
      expect(opensInApp(''), isFalse);
    });
  });
}
