import 'package:ajiriwa/core/error/failures.dart';
import 'package:ajiriwa/features/jobs/domain/repositories/job_repository.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/apply_bloc.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/apply_event.dart';
import 'package:ajiriwa/features/jobs/presentation/bloc/apply_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements JobRepository {
  Map<String, dynamic> answer;
  final asked = <bool>[];
  final progressIds = <String?>[];

  _Repo(this.answer);

  @override
  Future<Either<Failure, Map<String, dynamic>>> generateCoverLetter({
    required int jobId,
    String? startingPoint,
    String? refineInstructions,
    int? candidateId,
    bool acknowledgeMismatch = false,
    String? progressId,
    bool? useOptimizedCv,
    int? cvOptimizationId,
  }) async {
    asked.add(acknowledgeMismatch);
    progressIds.add(progressId);
    return Right(answer);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<ApplyState> _ask(_Repo repo, {bool acknowledge = false}) async {
  final bloc = ApplyBloc(jobRepository: repo);
  final states = <ApplyState>[];
  final sub = bloc.stream.listen(states.add);
  bloc.add(CoverLetterGenerated(jobId: 1, acknowledgeMismatch: acknowledge));
  await Future<void>.delayed(const Duration(milliseconds: 50));
  await sub.cancel();
  await bloc.close();
  return states.last;
}

void main() {
  test('the letter is read from cover_letter, which is what the server sends', () async {
    final state = await _ask(_Repo({'cover_letter': '<p>Dear hiring manager</p>'}));

    expect(state, isA<CoverLetterGenerationSuccess>());
    expect((state as CoverLetterGenerationSuccess).content, '<p>Dear hiring manager</p>');
  });

  test('an older reply that calls it content still works', () async {
    final state = await _ask(_Repo({'content': '<p>Hello</p>'}));

    expect((state as CoverLetterGenerationSuccess).content, '<p>Hello</p>');
  });

  test('no letter in the answer is a failure, not a green success over an empty editor', () async {
    expect(await _ask(_Repo({})), isA<CoverLetterEmpty>());
    expect(await _ask(_Repo({'cover_letter': '   '})), isA<CoverLetterEmpty>());
  });

  test('the seniority warning is surfaced with its text and the request to repeat', () async {
    final state = await _ask(_Repo({
      'mismatch_warning': {'title': 'Well outside your experience', 'message': 'A senior role.'},
    }));

    expect(state, isA<CoverLetterMismatchWarning>());
    final warning = state as CoverLetterMismatchWarning;
    expect(warning.title, 'Well outside your experience');
    expect(warning.message, 'A senior role.');
    expect(warning.retry.jobId, 1);
  });

  test('writing anyway tells the server the warning was seen', () async {
    final repo = _Repo({'cover_letter': '<p>x</p>'});

    await _ask(repo, acknowledge: true);

    expect(repo.asked, [true]);
  });

  test('claims the server could not confirm come with the letter', () async {
    final state = await _ask(_Repo({
      'cover_letter': '<p>x</p>',
      'unverified_claims': ['led a team of 40', '  ', 'fluent in French'],
    }));

    expect((state as CoverLetterGenerationSuccess).unverifiedClaims, ['led a team of 40', 'fluent in French']);
  });

  test('no claims key means nothing to warn about', () async {
    final state = await _ask(_Repo({'cover_letter': '<p>x</p>'}));

    expect((state as CoverLetterGenerationSuccess).unverifiedClaims, isEmpty);
  });

  test('the request is named, and the state says the same name so its stage can be asked for', () async {
    final repo = _Repo({'cover_letter': '<p>x</p>'});
    final bloc = ApplyBloc(jobRepository: repo);
    final states = <ApplyState>[];
    final sub = bloc.stream.listen(states.add);

    bloc.add(const CoverLetterGenerated(jobId: 1));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    await bloc.close();

    final generating = states.whereType<CoverLetterGenerating>().single;
    expect(generating.progressId, matches(RegExp(r'^[A-Za-z0-9-]{8,64}$')));
    expect(repo.progressIds, [generating.progressId]);
  });
}
