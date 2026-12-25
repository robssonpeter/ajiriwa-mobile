/// The Ajiriwa assistant's conversation: what was said, and the results it showed natively.
library;

/// A tappable choice the assistant offered. [value] is what gets sent when it is tapped.
class AssistantOption {
  final String label;
  final String value;

  const AssistantOption(this.label, this.value);
}

/// Where a reply offers to take the user: a website path the app maps to its own screen.
class AssistantLink {
  final String route;
  final String? title;

  const AssistantLink(this.route, {this.title});
}

/// A result the app shows as its own widget instead of text.
sealed class AssistantCard {
  const AssistantCard();

  static AssistantCard? fromJson(Map<String, dynamic> json) {
    switch (json['type']) {
      case 'jobs':
        final jobs = _list(json['jobs']).map(AssistantJob.fromJson).whereType<AssistantJob>().toList();
        return jobs.isEmpty ? null : JobsCard(jobs, saved: json['saved'] == true);
      case 'applications':
        final apps = _list(json['applications']).map(AssistantApplication.fromJson).toList();
        return apps.isEmpty ? null : ApplicationsCard(apps);
      case 'templates':
        final templates =
            _list(json['templates']).map(AssistantTemplate.fromJson).whereType<AssistantTemplate>().toList();
        return templates.isEmpty ? null : TemplatesCard(templates);
      case 'cover_letter':
        final html = json['html'];
        return html is String && html.trim().isNotEmpty
            ? CoverLetterCard(html: html, jobTitle: json['job_title'] as String?, jobId: _int(json['job_id']))
            : null;
      case 'applied':
        return AppliedCard(
          jobTitle: json['job_title'] as String?,
          applicationId: _int(json['application_id']),
        );
      case 'upgrade':
        return UpgradeCard(feature: json['feature'] as String?, jobId: _int(json['job_id']));
    }
    return null;
  }
}

class JobsCard extends AssistantCard {
  final List<AssistantJob> jobs;

  /// The user's own saved jobs (no Save button needed).
  final bool saved;

  const JobsCard(this.jobs, {this.saved = false});
}

class ApplicationsCard extends AssistantCard {
  final List<AssistantApplication> applications;

  const ApplicationsCard(this.applications);
}

class TemplatesCard extends AssistantCard {
  final List<AssistantTemplate> templates;

  const TemplatesCard(this.templates);
}

class CoverLetterCard extends AssistantCard {
  final String html;
  final String? jobTitle;

  /// The job it was written for: the PDF download checks the purchase against it.
  final int? jobId;

  const CoverLetterCard({required this.html, this.jobTitle, this.jobId});
}

class AppliedCard extends AssistantCard {
  final String? jobTitle;
  final int? applicationId;

  const AppliedCard({this.jobTitle, this.applicationId});
}

/// The feature needs a plan (the CV assistant): offer the plans.
class UpgradeCard extends AssistantCard {
  /// The server's name for the locked feature (`cover_letter_assistance`, `cv_assistant`).
  final String? feature;

  /// The job a per-job feature would be bought for.
  final int? jobId;

  const UpgradeCard({this.feature, this.jobId});

  /// Can be bought once for this job here, instead of only through the plans.
  bool get buyableForJob => feature == 'cover_letter_assistance' && jobId != null;
}

class AssistantJob {
  final int? id;
  final String slug;
  final String title;
  final String? company;
  final String? location;
  final String? deadline;
  final String? salary;
  final String? matchLabel;
  final String? reason;

  const AssistantJob({
    this.id,
    required this.slug,
    required this.title,
    this.company,
    this.location,
    this.deadline,
    this.salary,
    this.matchLabel,
    this.reason,
  });

  static AssistantJob? fromJson(Map<String, dynamic> json) {
    final slug = json['slug'];
    final title = json['title'];
    if (slug is! String || slug.isEmpty || title is! String || title.isEmpty) return null;
    return AssistantJob(
      id: _int(json['id']),
      slug: slug,
      title: title,
      company: _str(json['company']),
      location: _str(json['location']),
      deadline: _str(json['deadline']),
      salary: _str(json['salary']),
      matchLabel: _str(json['match_label']),
      reason: _str(json['reason']),
    );
  }
}

class AssistantApplication {
  final int? id;
  final String? jobTitle;
  final String? jobSlug;
  final String? company;
  final String? status;
  final bool isDraft;
  final String? appliedOn;

  /// The email-reply outcome key ("pending", "interview", ...), translated by the app.
  final String? outcome;
  final String? outcomeLabel;

  const AssistantApplication({
    this.id,
    this.jobTitle,
    this.jobSlug,
    this.company,
    this.status,
    this.isDraft = false,
    this.appliedOn,
    this.outcome,
    this.outcomeLabel,
  });

  static AssistantApplication fromJson(Map<String, dynamic> json) => AssistantApplication(
        id: _int(json['id']),
        jobTitle: _str(json['job_title']),
        jobSlug: _str(json['job_slug']),
        company: _str(json['company']),
        status: _str(json['status']),
        isDraft: json['is_draft'] == true,
        appliedOn: _str(json['applied_on']),
        outcome: _str(json['outcome']),
        outcomeLabel: _str(json['outcome_label']),
      );
}

class AssistantTemplate {
  final int id;
  final String name;
  final String? thumbnail;
  final bool isCurrent;

  const AssistantTemplate({required this.id, required this.name, this.thumbnail, this.isCurrent = false});

  static AssistantTemplate? fromJson(Map<String, dynamic> json) {
    final id = _int(json['id']);
    final name = _str(json['name']);
    if (id == null || name == null) return null;
    return AssistantTemplate(
      id: id,
      name: name,
      thumbnail: _str(json['thumbnail']),
      isCurrent: json['is_current'] == true,
    );
  }
}

/// One line of the assistant's stream (see the server's Api\AssistantController).
sealed class AssistantFrame {
  const AssistantFrame();

  /// Reads one NDJSON line; null for keep-alive pings and anything unreadable.
  static AssistantFrame? fromJson(Map<String, dynamic> json) {
    if (json['done'] == true) {
      final reply = json['reply'];
      return DoneFrame(
        reply is Map<String, dynamic> ? ReplyParts.fromJson(reply) : null,
        error: _str(json['error']),
      );
    }
    if (json['error'] != null) return ErrorFrame(_str(json['error']) ?? '');
    if (json['event_id'] != null) {
      final id = _int(json['event_id']);
      return id == null ? null : EventFrame(id);
    }
    if (json['text'] is String) return TextFrame(json['text'] as String);
    if (json['reset'] == true) return const ResetFrame();
    final status = json['status'];
    if (status is Map && status['tool'] is String) return ToolFrame(status['tool'] as String);
    final card = json['card'];
    if (card is Map<String, dynamic>) {
      final parsed = AssistantCard.fromJson(card);
      return parsed == null ? null : CardFrame(parsed);
    }
    return null;
  }
}

class EventFrame extends AssistantFrame {
  final int eventId;
  const EventFrame(this.eventId);
}

class TextFrame extends AssistantFrame {
  final String text;
  const TextFrame(this.text);
}

/// The text streamed so far belonged to a tool step; the real reply follows.
class ResetFrame extends AssistantFrame {
  const ResetFrame();
}

class ToolFrame extends AssistantFrame {
  final String tool;
  const ToolFrame(this.tool);
}

class CardFrame extends AssistantFrame {
  final AssistantCard card;
  const CardFrame(this.card);
}

class ErrorFrame extends AssistantFrame {
  final String message;
  const ErrorFrame(this.message);
}

class DoneFrame extends AssistantFrame {
  final ReplyParts? reply;
  final String? error;
  const DoneFrame(this.reply, {this.error});
}

/// The final reply, with the chips and link the server took out of the text.
class ReplyParts {
  final String text;
  final List<AssistantOption> options;
  final List<String> followUp;
  final AssistantLink? link;

  /// The text agreed for an analysis fix, when the chat was opened on one.
  final String? fixText;

  const ReplyParts({required this.text, this.options = const [], this.followUp = const [], this.link, this.fixText});

  static ReplyParts fromJson(Map<String, dynamic> json) {
    final nav = json['navigate'];
    return ReplyParts(
      text: _str(json['text']) ?? '',
      options: _list(json['options'])
          .where((o) => o['label'] is String)
          .map((o) => AssistantOption(o['label'] as String, (o['value'] ?? o['label']).toString()))
          .toList(),
      followUp: (json['follow_up'] is List ? json['follow_up'] as List : const [])
          .whereType<String>()
          .where((s) => s.trim().isNotEmpty)
          .toList(),
      link: nav is Map && nav['route'] is String && (nav['route'] as String).isNotEmpty
          ? AssistantLink(nav['route'] as String, title: _str(nav['title']))
          : null,
      fixText: _str(json['fix_text']),
    );
  }
}

/// Hides a ```json block still arriving while a reply streams in (the server removes the
/// finished ones), so the user never sees raw chip data.
String visibleWhileStreaming(String text) {
  final fence = text.indexOf('```');
  final brace = RegExp(r'\{\s*"(options|follow_up|action|type)"').firstMatch(text)?.start ?? -1;
  final cuts = [fence, brace].where((i) => i >= 0);
  if (cuts.isEmpty) return text;
  return text.substring(0, cuts.reduce((a, b) => a < b ? a : b)).trimRight();
}

List<Map<String, dynamic>> _list(Object? value) =>
    value is List ? value.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList() : const [];

String? _str(Object? value) {
  if (value == null) return null;
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}

int? _int(Object? value) => value is int ? value : int.tryParse('${value ?? ''}');
