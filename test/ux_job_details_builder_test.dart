import 'package:ajiriwa/core/utils/deadline.dart';
import 'package:ajiriwa/features/jobs/domain/utils/job_text.dart';
import 'package:ajiriwa/features/resume/domain/entities/experience.dart';
import 'package:ajiriwa/features/resume/domain/utils/experience_order.dart';
import 'package:flutter_test/flutter_test.dart';

Experience _job(String title, String start, {bool current = false}) =>
    Experience(jobTitle: title, company: 'Co', startDate: start, isCurrent: current);

void main() {
  final now = DateTime(2026, 12, 21);

  group('closingInfo', () {
    test('says when a job closes in words, urgently when it is close', () {
      expect(closingInfo('2026-12-21', now: now)!.text, 'Closes today');
      expect(closingInfo('2026-12-21', now: now)!.urgent, isTrue);
      expect(closingInfo('2026-12-22', now: now)!.text, 'Closes tomorrow');
      expect(closingInfo('2026-12-24', now: now)!.text, 'Closes in 3 days');
      expect(closingInfo('2026-12-24', now: now)!.urgent, isFalse);
      expect(closingInfo('2026-12-23', now: now)!.urgent, isTrue);
    });

    test('uses the date when it is far off, and nothing when closed or unreadable', () {
      expect(closingInfo('2027-01-15', now: now)!.text, 'Closes 15 Jan');
      expect(closingInfo('2026-12-20', now: now), isNull);
      expect(closingInfo(null, now: now), isNull);
      expect(closingInfo('soon', now: now), isNull);
    });
  });

  group('job sharing', () {
    test('the shared message has the title, company and the website link', () {
      expect(
        jobShareText(title: 'Software Engineer', company: 'Acme', slug: 'software-engineer-acme'),
        'Software Engineer at Acme\nhttps://www.ajiriwa.net/view-job/software-engineer-acme',
      );
      expect(jobShareText(title: 'Driver', company: null, slug: 'driver'), 'Driver\nhttps://www.ajiriwa.net/view-job/driver');
    });
  });

  group('stripLeadingTitle', () {
    test('removes the title the advert repeats at the top', () {
      expect(stripLeadingTitle('<h2>Full Stack Developer</h2><p>Role: x</p>', 'Full Stack Developer'), '<p>Role: x</p>');
      expect(stripLeadingTitle('<p><strong>Full Stack Developer</strong></p><p>Hi</p>', 'Full Stack Developer'), '<p>Hi</p>');
      expect(stripLeadingTitle('  <H1 class="t">full stack developer</H1>\n<p>Hi</p>', 'Full Stack Developer'), '<p>Hi</p>');
    });

    test('keeps anything that is not exactly the title', () {
      const html = '<h2>About the role</h2><p>Full Stack Developer wanted</p>';
      expect(stripLeadingTitle(html, 'Full Stack Developer'), html);
      expect(stripLeadingTitle('<p>Full Stack Developer wanted</p>', 'Full Stack Developer'), '<p>Full Stack Developer wanted</p>');
      expect(stripLeadingTitle('<p>Hi</p>', ''), '<p>Hi</p>');
    });
  });

  group('sortExperiencesNewestFirst', () {
    test('current jobs first, then by start date newest first', () {
      final sorted = sortExperiencesNewestFirst([
        _job('Trainer', '2013-06-01', current: true),
        _job('Engineer', '2017-07-01', current: true),
        _job('Developer', '2015-05-01'),
        _job('Intern', '2010-01-01'),
      ]);
      expect(sorted.map((e) => e.jobTitle), ['Engineer', 'Trainer', 'Developer', 'Intern']);
    });

    test('unreadable dates keep their order at the end', () {
      final sorted = sortExperiencesNewestFirst([
        _job('A', 'sometime'),
        _job('B', '2020-01-01'),
        _job('C', 'later'),
      ]);
      expect(sorted.map((e) => e.jobTitle), ['B', 'A', 'C']);
    });
  });
}
