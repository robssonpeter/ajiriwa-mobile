import 'package:ajiriwa/features/cv_assistant/data/cv_assistant_api.dart';
import 'package:ajiriwa/features/cv_assistant/domain/cv_draft.dart';
import 'package:ajiriwa/features/cv_assistant/presentation/cv_assistant_cubit.dart';
import 'package:ajiriwa/features/jobs/data/models/job_eligibility_model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> written({List<String> questions = const [], int round = 0}) => {
      'data': {
        'personal': {'first_name': 'Asha', 'last_name': 'Juma', 'professional_title': 'Accountant'},
        'career_objective': 'A careful accountant.',
        'experiences': [
          {'title': 'Clerk', 'company': 'Acme', 'description': 'Kept the books.'}
        ],
        'education': [
          {'degree_title': 'Diploma', 'institute': 'IFM'}
        ],
        'skills': [
          {'name': 'Excel'}
        ],
        'languages': [
          {'name': 'Swahili'}
        ],
      },
      'clarifications': questions,
      'clarification_count': round,
    };

class FakeApi implements CvAssistantApi {
  final List<Map<String, dynamic>> replies;
  final calls = <Map<String, dynamic>>[];
  bool failBuild = false;
  bool failSave = false;
  bool draft = false;

  FakeApi(this.replies);

  @override
  Future<CvBuildResult> build(int candidateId, CvDraft d,
      {Map<String, String> answers = const {}, int round = 0, bool stopQuestions = false}) async {
    calls.add({'answers': answers, 'round': round, 'stop': stopQuestions, 'form': d.toFormData()});
    if (failBuild) throw Exception('boom');
    return CvBuildResult.fromJson(replies[calls.length - 1]);
  }

  @override
  Future<CvSaveResult> save(int candidateId, WrittenCv cv) async {
    if (failSave) throw Exception('boom');
    return CvSaveResult(isDraft: draft);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

CvDraft sample() => CvDraft(
      firstName: ' Asha ',
      lastName: 'Juma',
      experiences: [ExperienceEntry(company: 'Acme', title: 'Clerk', startDate: 'March 2021', currentlyWorking: true, endDate: 'ignored')],
      education: [EducationEntry(institute: 'IFM', degreeTitle: 'Diploma', year: '2019')],
      skills: ['Excel'],
      languages: ['Swahili'],
    );

void main() {
  group('CvDraft', () {
    test('needs a name and something to write about', () {
      expect(CvDraft().hasEnough, isFalse);
      expect(CvDraft(firstName: 'A', lastName: 'B').hasEnough, isFalse);
      expect(CvDraft(firstName: 'A', lastName: 'B', skills: ['Excel']).hasEnough, isTrue);
      expect(CvDraft(firstName: 'A', lastName: 'B', experiences: [ExperienceEntry()]).hasEnough, isFalse);
    });

    test('makes the form data the server writer expects', () {
      final form = sample().toFormData();

      expect(form['personal']['first_name'], 'Asha');
      expect(form['experience'], hasLength(1));
      expect(form['experience'][0]['end_date'], isNull, reason: 'still working there');
      expect(form['experience'][0]['currently_working'], isTrue);
      expect(form['education'][0]['degree_title'], 'Diploma');
      expect(form['skills'], [
        {'name': 'Excel', 'rating': 3}
      ]);
      expect(form['referees'], isEmpty);
    });

    test('leaves out blank entries', () {
      final draft = sample()
        ..experiences.add(ExperienceEntry())
        ..education.add(EducationEntry());
      expect(draft.toFormData()['experience'], hasLength(1));
      expect(draft.toFormData()['education'], hasLength(1));
    });
  });

  group('PersonalPrefill', () {
    test('reads the profile record and fills only what is empty', () {
      final prefill = PersonalPrefill.fromJson({'first_name': 'Asha', 'last_name': 'Juma', 'phone': '0712345678', 'address': 'Mwanza', 'professional_title': 'Driver'});
      final draft = CvDraft(firstName: 'Asha', lastName: 'Written Already', professionalTitle: 'Accountant');

      prefill.fill(draft);

      expect(draft.lastName, 'Written Already');
      expect(draft.professionalTitle, 'Accountant');
      expect(draft.phone, '0712345678');
      expect(draft.address, 'Mwanza');
    });

    test('anything unexpected leaves the draft alone', () {
      final draft = CvDraft(firstName: 'A');
      PersonalPrefill.fromJson(null).fill(draft);
      PersonalPrefill.fromJson('nope').fill(draft);
      expect(draft.firstName, 'A');
      expect(draft.phone, '');
    });
  });

  group('what the writer is given', () {
    test('the person\'s own words and the CV language go in', () {
      final form = CvDraft(firstName: 'A', lastName: 'B', aboutMe: '  Mimi ni dereva.  ', cvLanguage: 'sw').toFormData();
      expect(form['about_me'], 'Mimi ni dereva.');
      expect(form['cv_language'], 'sw');
    });

    test('no language is sent until one is chosen', () {
      expect(CvDraft(firstName: 'A', lastName: 'B').toFormData().containsKey('cv_language'), isFalse);
    });

    test('telling us about yourself is enough to write from', () {
      expect(CvDraft(firstName: 'A', lastName: 'B', aboutMe: 'I drive.').hasEnough, isTrue);
      expect(CvDraft(firstName: 'A', lastName: 'B', aboutMe: '   ').hasEnough, isFalse);
    });

    test('referees without a name are left out', () {
      final form = CvDraft(firstName: 'A', lastName: 'B', referees: [RefereeEntry(name: 'Mr Mushi', phone: '0712'), RefereeEntry()]).toFormData();
      expect(form['referees'], hasLength(1));
      expect(form['referees'][0]['name'], 'Mr Mushi');
    });
  });

  test('a locked CV is read from the eligibility answer', () {
    final locked = JobEligibilityModel.fromJson({'eligible': false, 'cv_locked': true, 'reason': 'cv_locked'});
    expect(locked.cvLocked, isTrue);
    expect(locked.toEntity().cvLocked, isTrue);
    expect(JobEligibilityModel.fromJson({'eligible': true}).cvLocked, isFalse);
  });

  group('splitFullName', () {
    test('three names keep the middle one', () {
      final n = splitFullName('James Simon Test');
      expect((n.first, n.middle, n.last), ('James', 'Simon', 'Test'));
    });

    test('two names and one name', () {
      expect(splitFullName('Asha Juma').last, 'Juma');
      expect(splitFullName('Asha Juma').middle, '');
      expect(splitFullName('Asha').last, '');
      expect(splitFullName('  ').first, '');
    });

    test('more than three names: first, the ones between, last', () {
      final n = splitFullName('Asha Binti Juma Hassan');
      expect((n.first, n.middle, n.last), ('Asha', 'Binti Juma', 'Hassan'));
    });

    test('the middle name is sent to the writer', () {
      expect(CvDraft(firstName: 'James', middleName: 'Simon', lastName: 'Test').toFormData()['personal']['middle_name'], 'Simon');
    });
  });

  group('CvBuildResult', () {
    test('reads the CV and at most three questions', () {
      final result = CvBuildResult.fromJson(written(questions: ['a?', 'b?', 'c?', 'd?', '  ']));
      expect(result.questions, ['a?', 'b?', 'c?']);
      expect(result.cv.name, 'Asha Juma');
      expect(result.cv.jobs.single.title, 'Clerk');
      expect(result.cv.education, ['Diploma · IFM']);
      expect(result.cv.skills, ['Excel']);
    });
  });

  group('CvAssistantCubit', () {
    test('no questions: straight to ready', () async {
      final api = FakeApi([written()]);
      final cubit = CvAssistantCubit(api, 5);

      await cubit.write(sample());

      expect(cubit.state.phase, CvAssistantPhase.ready);
      expect(api.calls.single['round'], 0);
    });

    test('questions: asks, sends the answers on the next round, then is ready', () async {
      final api = FakeApi([written(questions: ['What did you achieve?']), written()]);
      final cubit = CvAssistantCubit(api, 5);

      await cubit.write(sample());
      expect(cubit.state.phase, CvAssistantPhase.questions);

      await cubit.answer({'What did you achieve?': ' Cut costs 10% ', 'Unanswered?': '  '});

      expect(cubit.state.phase, CvAssistantPhase.ready);
      expect(api.calls[1]['round'], 1);
      expect(api.calls[1]['answers'], {'What did you achieve?': 'Cut costs 10%'});
    });

    test('skipping the questions stops them', () async {
      final api = FakeApi([written(questions: ['More?']), written(questions: ['Even more?'])]);
      final cubit = CvAssistantCubit(api, 5);

      await cubit.write(sample());
      await cubit.answer({}, skip: true);

      expect(api.calls[1]['stop'], isTrue);
      expect(cubit.state.phase, CvAssistantPhase.ready);
    });

    test('questions end after two rounds even if the writer keeps asking', () async {
      final api = FakeApi([written(questions: ['1?']), written(questions: ['2?']), written(questions: ['3?'])]);
      final cubit = CvAssistantCubit(api, 5);

      await cubit.write(sample());
      await cubit.answer({'1?': 'a'});
      expect(cubit.state.phase, CvAssistantPhase.questions);
      await cubit.answer({'2?': 'b'});

      expect(cubit.state.phase, CvAssistantPhase.ready);
    });

    test('a failed first write returns to the form with an error', () async {
      final api = FakeApi([written()])..failBuild = true;
      final cubit = CvAssistantCubit(api, 5);

      await cubit.write(sample());

      expect(cubit.state.phase, CvAssistantPhase.filling);
      expect(cubit.state.error, isNotNull);
    });

    test('a failed second round stays on the questions', () async {
      final api = FakeApi([written(questions: ['Q?']), written()]);
      final cubit = CvAssistantCubit(api, 5);
      await cubit.write(sample());

      api.failBuild = true;
      await cubit.answer({'Q?': 'a'});

      expect(cubit.state.phase, CvAssistantPhase.questions);
      expect(cubit.state.error, isNotNull);
    });

    test('saving a CV for someone with a plan makes it live', () async {
      final api = FakeApi([written()]);
      final cubit = CvAssistantCubit(api, 5);
      await cubit.write(sample());

      await cubit.save();

      expect(cubit.state.phase, CvAssistantPhase.saved);
      expect(cubit.state.isDraft, isFalse);
    });

    test('a draft is reported as a draft', () async {
      final api = FakeApi([written()])..draft = true;
      final cubit = CvAssistantCubit(api, 5);
      await cubit.write(sample());

      await cubit.save();

      expect(cubit.state.isDraft, isTrue);
    });

    test('a failed save keeps the CV so it can be tried again', () async {
      final api = FakeApi([written()])..failSave = true;
      final cubit = CvAssistantCubit(api, 5);
      await cubit.write(sample());

      await cubit.save();

      expect(cubit.state.phase, CvAssistantPhase.ready);
      expect(cubit.state.error, isNotNull);
      expect(cubit.state.result, isNotNull);
    });
  });
}
