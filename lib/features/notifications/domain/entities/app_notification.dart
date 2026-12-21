import 'package:equatable/equatable.dart';

/// An in-app notification (the same list the website's bell shows).
class AppNotification extends Equatable {
  final String id;
  final String title;
  final String message;

  /// Machine-readable kind from the payload (e.g. `interview_reminder`), if the server sent one.
  final String? kind;

  /// Web path or URL the notification points at, if any.
  final String? actionUrl;

  /// The application, job id and job slug the notification is about, when the payload has them.
  final int? applicationId;
  final int? jobId;
  final String? jobSlug;
  final DateTime? createdAt;
  final bool read;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    this.kind,
    this.actionUrl,
    this.applicationId,
    this.jobId,
    this.jobSlug,
    this.createdAt,
    required this.read,
  });

  AppNotification markedRead() => AppNotification(
        id: id,
        title: title,
        message: message,
        kind: kind,
        actionUrl: actionUrl,
        applicationId: applicationId,
        jobId: jobId,
        jobSlug: jobSlug,
        createdAt: createdAt,
        read: true,
      );

  @override
  List<Object?> get props =>
      [id, title, message, kind, actionUrl, applicationId, jobId, jobSlug, createdAt, read];
}

/// One page of notifications.
class NotificationPage extends Equatable {
  final List<AppNotification> items;
  final bool hasMore;

  const NotificationPage({required this.items, required this.hasMore});

  @override
  List<Object?> get props => [items, hasMore];
}
