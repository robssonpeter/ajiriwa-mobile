/// What the person tells the CV assistant: the facts it will turn into a written CV.
/// Splits a full name into first, middle and last: "James Simon Test" is James / Simon / Test.
({String first, String middle, String last}) splitFullName(String fullName) {
  final parts =
      fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return (first: '', middle: '', last: '');
  if (parts.length == 1) return (first: parts.first, middle: '', last: '');
  if (parts.length == 2)
    return (first: parts.first, middle: '', last: parts.last);
  return (
    first: parts.first,
    middle: parts.sublist(1, parts.length - 1).join(' '),
    last: parts.last
  );
}

class CvDraft {
  String firstName;
  String middleName;
  String lastName;
  String email;
  String phone;
  String address;
  String professionalTitle;
  String careerObjective;

  /// The person's own description of themselves, in any language. The writer builds the career
  /// objective and the focus of the CV from it.
  String aboutMe;

  /// The language the CV is written in: 'sw' or 'en' ('' until chosen).
  String cvLanguage;
  final List<RefereeEntry> referees;
  final List<ExperienceEntry> experiences;
  final List<EducationEntry> education;
  final List<String> skills;
  final List<String> languages;

  CvDraft({
    this.firstName = '',
    this.middleName = '',
    this.lastName = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.professionalTitle = '',
    this.careerObjective = '',
    this.aboutMe = '',
    this.cvLanguage = '',
    List<RefereeEntry>? referees,
    List<ExperienceEntry>? experiences,
    List<EducationEntry>? education,
    List<String>? skills,
    List<String>? languages,
  })  : referees = referees ?? [],
        experiences = experiences ?? [],
        education = education ?? [],
        skills = skills ?? [],
        languages = languages ?? [];

  /// Enough to write a CV from: a name and something to say about the person.
  bool get hasEnough =>
      firstName.trim().isNotEmpty &&
      lastName.trim().isNotEmpty &&
      (aboutMe.trim().isNotEmpty ||
          experiences.any((e) => !e.isEmpty) ||
          education.any((e) => !e.isEmpty) ||
          skills.isNotEmpty);

  /// The `form_data` the server's CV writer takes (the same shape the website's wizard sends).
  Map<String, dynamic> toFormData() => {
        'personal': {
          'first_name': firstName.trim(),
          'middle_name': middleName.trim(),
          'last_name': lastName.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'address': address.trim(),
          'professional_title': professionalTitle.trim(),
          'dob': '',
          'marital_status': '',
        },
        'career_objective': careerObjective.trim(),
        'about_me': aboutMe.trim(),
        if (cvLanguage.isNotEmpty) 'cv_language': cvLanguage,
        'experience': [
          for (final e in experiences)
            if (!e.isEmpty) e.toJson()
        ],
        'education': [
          for (final e in education)
            if (!e.isEmpty) e.toJson()
        ],
        'skills': [
          for (final s in skills) {'name': s, 'rating': 3}
        ],
        'languages': [
          for (final l in languages) {'name': l, 'rating': 3}
        ],
        'referees': [for (final r in referees) if (!r.isEmpty) r.toJson()],
      };
}

class RefereeEntry {
  String name;
  String position;
  String company;
  String phone;

  RefereeEntry({this.name = '', this.position = '', this.company = '', this.phone = ''});

  bool get isEmpty => name.trim().isEmpty;

  Map<String, dynamic> toJson() => {
        'name': name.trim(),
        'position': position.trim(),
        'company': company.trim(),
        'phone': phone.trim(),
        'email': '',
        'postal_address': '-',
      };
}

/// What the profile already holds about the person (from sign-up), to start the form with.
class PersonalPrefill {
  final String firstName;
  final String middleName;
  final String lastName;
  final String phone;
  final String address;
  final String professionalTitle;

  const PersonalPrefill({
    this.firstName = '',
    this.middleName = '',
    this.lastName = '',
    this.phone = '',
    this.address = '',
    this.professionalTitle = '',
  });

  /// From the profile editor's `data.personal` record.
  factory PersonalPrefill.fromJson(Object? json) {
    String text(Map m, String key) => '${m[key] ?? ''}'.trim();
    if (json is! Map) return const PersonalPrefill();
    return PersonalPrefill(
      firstName: text(json, 'first_name'),
      middleName: text(json, 'middle_name'),
      lastName: text(json, 'last_name'),
      phone: text(json, 'phone'),
      address: text(json, 'address'),
      professionalTitle: text(json, 'professional_title'),
    );
  }

  /// Puts what is known into [draft], without overwriting anything already written.
  void fill(CvDraft draft) {
    if (draft.firstName.trim().isEmpty) draft.firstName = firstName;
    if (draft.middleName.trim().isEmpty) draft.middleName = middleName;
    if (draft.lastName.trim().isEmpty) draft.lastName = lastName;
    if (draft.phone.trim().isEmpty) draft.phone = phone;
    if (draft.address.trim().isEmpty) draft.address = address;
    if (draft.professionalTitle.trim().isEmpty) draft.professionalTitle = professionalTitle;
  }
}

class ExperienceEntry {
  String company;
  String title;

  /// As the person wrote it ("March 2021", "2019"); the server turns it into a date.
  String startDate;
  String endDate;
  bool currentlyWorking;
  String description;

  ExperienceEntry({
    this.company = '',
    this.title = '',
    this.startDate = '',
    this.endDate = '',
    this.currentlyWorking = false,
    this.description = '',
  });

  bool get isEmpty =>
      company.trim().isEmpty &&
      title.trim().isEmpty &&
      description.trim().isEmpty;

  Map<String, dynamic> toJson() => {
        'company': company.trim(),
        'title': title.trim(),
        'start_date': startDate.trim(),
        'end_date': currentlyWorking ? null : endDate.trim(),
        'currently_working': currentlyWorking,
        'description': description.trim(),
      };
}

class EducationEntry {
  String institute;
  String degreeTitle;
  String startYear;
  String year;
  bool currentlyStudying;

  EducationEntry({
    this.institute = '',
    this.degreeTitle = '',
    this.startYear = '',
    this.year = '',
    this.currentlyStudying = false,
  });

  bool get isEmpty => institute.trim().isEmpty && degreeTitle.trim().isEmpty;

  Map<String, dynamic> toJson() => {
        'institute': institute.trim(),
        'degree_title': degreeTitle.trim(),
        'start_year': startYear.trim(),
        'year': currentlyStudying ? '' : year.trim(),
        'currently_studying': currentlyStudying,
        'description': '',
      };
}

/// The written CV, as the server returns it (its `data`), read for showing and checking.
class WrittenCv {
  final Map<String, dynamic> data;
  const WrittenCv(this.data);

  Map<String, dynamic> get _personal =>
      Map<String, dynamic>.from((data['personal'] as Map?) ?? const {});

  String get name => [_personal['first_name'], _personal['last_name']]
      .where((p) => p != null && '$p'.trim().isNotEmpty)
      .join(' ');
  String get title => '${_personal['professional_title'] ?? ''}'.trim();
  String get objective => '${data['career_objective'] ?? ''}'.trim();

  List<WrittenJob> get jobs => _list('experiences')
      .map((j) => WrittenJob(
            title: '${j['title'] ?? ''}'.trim(),
            company: '${j['company'] ?? ''}'.trim(),
            description: '${j['description'] ?? ''}'.trim(),
          ))
      .toList();

  List<String> get education => _list('education')
      .map((e) => [
            '${e['degree_title'] ?? ''}'.trim(),
            '${e['institute'] ?? ''}'.trim()
          ].where((p) => p.isNotEmpty).join(' · '))
      .where((line) => line.isNotEmpty)
      .toList();

  List<String> get skills => _list('skills')
      .map((s) => '${s['name'] ?? ''}'.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  List<String> get languages => _list('languages')
      .map((s) => '${s['name'] ?? ''}'.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  List<Map<String, dynamic>> _list(String key) {
    final value = data[key];
    return value is List
        ? [
            for (final item in value)
              if (item is Map) Map<String, dynamic>.from(item)
          ]
        : const [];
  }
}

class WrittenJob {
  final String title;
  final String company;
  final String description;
  const WrittenJob(
      {required this.title, required this.company, required this.description});
}

/// One round of the writer: the CV so far, and up to a few questions that would improve it.
class CvBuildResult {
  final WrittenCv cv;
  final List<String> questions;
  final int round;

  const CvBuildResult(
      {required this.cv, required this.questions, required this.round});

  factory CvBuildResult.fromJson(Map<String, dynamic> json) => CvBuildResult(
        cv: WrittenCv(
            Map<String, dynamic>.from((json['data'] as Map?) ?? const {})),
        questions: [
          for (final q in (json['clarifications'] as List?) ?? const [])
            if (q is String && q.trim().isNotEmpty) q.trim(),
        ].take(3).toList(),
        round: (json['clarification_count'] as num?)?.toInt() ?? 0,
      );
}

/// What saving did: whether the CV is live, or a draft until a plan is bought.
class CvSaveResult {
  final bool isDraft;
  const CvSaveResult({required this.isDraft});
}
