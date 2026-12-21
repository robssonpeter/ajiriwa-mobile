import 'package:ajiriwa/features/notifications/domain/entities/app_notification.dart';
import 'package:ajiriwa/features/notifications/presentation/notification_destination.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification _n({String? url, int? applicationId, int? jobId, String? jobSlug}) => AppNotification(
      id: '1',
      title: 'Title',
      message: 'Message',
      actionUrl: url,
      applicationId: applicationId,
      jobId: jobId,
      jobSlug: jobSlug,
      read: false,
    );

void main() {
  group('NotificationDestination', () {
    test('an application id opens that application, whatever the link says', () {
      expect(
        NotificationDestination.resolve(_n(applicationId: 4741, url: '/my-applications')),
        '/application/4741',
      );
    });

    test('a reminder to finish a draft opens the job and starts applying', () {
      expect(
        NotificationDestination.resolve(_n(applicationId: 9059, url: '/apply/system-developer-voom')),
        '/job/system-developer-voom?apply=1',
      );
    });

    test('a job slug opens the job', () {
      expect(NotificationDestination.resolve(_n(jobSlug: 'accountant-xyz')), '/job/accountant-xyz');
    });

    test('generic links map to the matching tab or screen', () {
      expect(NotificationDestination.resolve(_n(url: '/my-applications')), '/applications');
      expect(NotificationDestination.resolve(_n(url: '/auto-apply?tab=applied&slug=x')), '/auto-apply');
      expect(NotificationDestination.resolve(_n(url: '/browse/jobs')), '/jobs');
      expect(NotificationDestination.resolve(_n(url: 'https://www.ajiriwa.net/view-job/some-job')), '/job/some-job');
    });

    test('no link and no ids means there is nothing to open', () {
      expect(NotificationDestination.resolve(_n()), isNull);
      expect(NotificationDestination.resolve(_n(url: 'https://www.ajiriwa.net/subscription/packages')), isNull);
    });
  });
}
