import 'package:ajiriwa/features/applications/domain/entities/application.dart';
import 'package:ajiriwa/features/applications/domain/utils/application_filter.dart';
import 'package:ajiriwa/features/applications/domain/utils/application_status.dart';
import 'package:ajiriwa/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Application app(String id, {required bool draft}) => Application(
      jobTitle: 'Job $id',
      jobId: int.parse(id),
      appliedOn: '2026-01-01',
      applicationStatus: draft ? 'Drafted' : 'Applied',
      currentStatus: '',
      timeAgo: '',
      companyName: 'Co',
      applicationId: int.parse(id),
    );

void main() {
  group('the tabs', () {
    final loaded = [app('1', draft: true), app('2', draft: false), app('3', draft: true)];

    test('All shows everything, Submitted only what was sent, Drafts only drafts', () {
      expect(ApplicationFilter.apply(loaded, ApplicationFilter.all), hasLength(3));
      expect(ApplicationFilter.apply(loaded, ApplicationFilter.submitted).map((a) => a.jobId), [2]);
      expect(ApplicationFilter.apply(loaded, ApplicationFilter.drafts).map((a) => a.jobId), [1, 3]);
    });
  });

  group('looking through later pages', () {
    bool more(String filter, int visible, {bool hasMore = true, bool loading = false}) =>
        ApplicationFilter.needsMorePages(filter: filter, visibleInTab: visible, hasMore: hasMore, loadingMore: loading);

    test('an empty Submitted tab, with more pages to come, asks for the next page (the newest 10 were all drafts)', () {
      expect(more(ApplicationFilter.submitted, 0), isTrue);
    });

    test('and keeps asking until it has about a screenful', () {
      expect(more(ApplicationFilter.submitted, 3), isTrue);
      expect(more(ApplicationFilter.submitted, 8), isFalse);
    });

    test('Drafts works the same way', () {
      expect(more(ApplicationFilter.drafts, 0), isTrue);
    });

    test('it stops when there are no more pages (then empty really means empty)', () {
      expect(more(ApplicationFilter.submitted, 0, hasMore: false), isFalse);
    });

    test('it does not ask again while a page is already on its way', () {
      expect(more(ApplicationFilter.submitted, 0, loading: true), isFalse);
    });

    test('the All tab loads every page, so its groups are complete (it showed 1 of 9 submitted)', () {
      expect(more(ApplicationFilter.all, 20), isTrue);
      expect(more(ApplicationFilter.all, 20, hasMore: false), isFalse);
    });
  });

  group('the status on the details screen', () {
    test('every status number has its own icon, including Selected (6) which showed a question mark', () {
      final icons = [for (var i = 0; i <= 6; i++) applicationStatusIcon(i)];
      expect(icons.toSet().length, 7, reason: 'no two statuses share an icon');
      expect(applicationStatusIcon(6), isNot(Icons.help));
      expect(applicationStatusIcon(null), Icons.hourglass_empty);
    });

    test('Rejected is not a star and Shortlisted is not a cross (the numbering was mixed up)', () {
      expect(applicationStatusIcon(2), Icons.cancel_outlined);
      expect(applicationStatusIcon(3), Icons.star_outline);
    });

    test('the status is worded in the app language, not the server\'s English', () {
      final sw = lookupAppLocalizations(const Locale('sw'));
      final en = lookupAppLocalizations(const Locale('en'));

      expect(localizedApplicationStatus(sw, 6), 'Umechaguliwa');
      expect(localizedApplicationStatus(en, 6), 'Selected');
      expect(localizedApplicationStatus(sw, 4), isNot('To be interviewed'));
    });

    test('the colour matches the list: Selected is green, Rejected red', () {
      expect(applicationStatusColor(6, Colors.grey), Colors.green.shade700);
      expect(applicationStatusColor(2, Colors.grey), Colors.red.shade700);
    });
  });
}
