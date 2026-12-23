import 'package:equatable/equatable.dart';

/// One time an employer offered for an interview.
class InterviewSlot extends Equatable {
  /// Its position in the invite: what the server wants back when this one is chosen.
  final int index;

  /// The day (no time of day); null if the employer's date could not be read.
  final DateTime? day;

  /// Hour and minute, 24-hour; null if the time could not be read (then [rawTime] is shown).
  final int? hour;
  final int? minute;
  final String rawTime;

  final int? type;
  final String typeLabel;
  final String? venue;
  final String? meetingLink;

  const InterviewSlot({
    required this.index,
    required this.day,
    required this.hour,
    required this.minute,
    required this.rawTime,
    required this.type,
    required this.typeLabel,
    required this.venue,
    required this.meetingLink,
  });

  bool get hasTime => hour != null;

  factory InterviewSlot.fromJson(Map<String, dynamic> json) {
    String? text(String key) {
      final value = json[key]?.toString().trim();
      return (value == null || value.isEmpty) ? null : value;
    }

    final date = text('date');
    final parsedDay = date == null ? null : DateTime.tryParse(date.length >= 10 ? date.substring(0, 10) : date);
    final raw = text('time') ?? '';
    final time = parseSlotTime(raw);

    return InterviewSlot(
      index: (json['index'] as num).toInt(),
      day: parsedDay == null ? null : DateTime(parsedDay.year, parsedDay.month, parsedDay.day),
      hour: time?.$1,
      minute: time?.$2,
      rawTime: raw,
      type: (json['interview_type'] as num?)?.toInt(),
      typeLabel: text('type_label') ?? 'Interview',
      venue: text('venue'),
      meetingLink: text('meeting_link'),
    );
  }

  @override
  List<Object?> get props => [index, day, hour, minute, rawTime, type, venue, meetingLink];
}

/// An invitation from an employer to choose one of several interview times.
class InterviewInvite extends Equatable {
  final String token;
  final int applicationId;
  final String jobTitle;
  final String companyName;
  final String? companyLogo;
  final String? notes;

  /// The last moment the choice can be made.
  final DateTime? expiresAt;
  final List<InterviewSlot> slots;

  const InterviewInvite({
    required this.token,
    required this.applicationId,
    required this.jobTitle,
    required this.companyName,
    required this.companyLogo,
    required this.notes,
    required this.expiresAt,
    required this.slots,
  });

  factory InterviewInvite.fromJson(Map<String, dynamic> json) {
    String? text(String key) {
      final value = json[key]?.toString().trim();
      return (value == null || value.isEmpty) ? null : value;
    }

    final slots = <InterviewSlot>[];
    for (final item in (json['slots'] as List?) ?? const []) {
      if (item is! Map) continue;
      try {
        slots.add(InterviewSlot.fromJson(Map<String, dynamic>.from(item)));
      } catch (_) {
        // one odd slot should not hide the others
      }
    }
    // Earliest first, whatever order the employer typed them in
    slots.sort((a, b) {
      final byDay = (a.day ?? DateTime(9999)).compareTo(b.day ?? DateTime(9999));
      if (byDay != 0) return byDay;
      return ((a.hour ?? 0) * 60 + (a.minute ?? 0)).compareTo((b.hour ?? 0) * 60 + (b.minute ?? 0));
    });

    return InterviewInvite(
      token: json['token'].toString(),
      applicationId: (json['application_id'] as num?)?.toInt() ?? 0,
      jobTitle: text('job_title') ?? '',
      companyName: text('company_name') ?? '',
      companyLogo: text('company_logo'),
      notes: text('notes'),
      expiresAt: DateTime.tryParse(text('expires_at') ?? ''),
      slots: slots,
    );
  }

  @override
  List<Object?> get props => [token, applicationId, expiresAt, slots];
}

/// The hour and minute (24-hour) of what an employer typed: "09:00", "9:00", "14:30:00", "9:00 AM",
/// "2:30pm", "9 am". Null when it cannot be read.
(int, int)? parseSlotTime(String input) {
  final match = RegExp(r'^\s*(\d{1,2})(?::(\d{2}))?(?::\d{2})?\s*([AaPp])?\.?[Mm]?\.?\s*$').firstMatch(input);
  if (match == null) return null;

  var hour = int.parse(match.group(1)!);
  final minute = int.tryParse(match.group(2) ?? '0') ?? 0;
  final meridiem = match.group(3)?.toLowerCase();

  if (minute > 59) return null;
  if (meridiem != null) {
    if (hour < 1 || hour > 12) return null;
    if (meridiem == 'p' && hour != 12) hour += 12;
    if (meridiem == 'a' && hour == 12) hour = 0;
  } else if (hour > 23) {
    return null;
  }
  return (hour, minute);
}
