import 'package:ajiriwa/core/di/injection_container.dart' as di;
import 'package:ajiriwa/features/applications/domain/entities/application.dart';
import 'package:ajiriwa/features/applications/domain/entities/application_details.dart';
import 'package:ajiriwa/features/applications/domain/entities/applications_response.dart';
import 'package:ajiriwa/features/applications/domain/repositories/application_repository.dart';
import 'package:ajiriwa/features/applications/presentation/bloc/applications_bloc.dart';
import 'package:ajiriwa/features/applications/presentation/screens/applications_screen.dart';
import 'package:ajiriwa/core/error/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

Application _app(int id, {required bool draft}) => Application(
      jobTitle: draft ? 'Draft job $id' : 'Sent job $id',
      jobId: id,
      appliedOn: '2026-12-01',
      applicationStatus: draft ? 'Drafted' : 'Applied',
      currentStatus: draft ? 'Drafted' : 'Applied',
      timeAgo: 'a day ago',
      companyName: 'Co',
      applicationId: id,
      deadline: '2099-01-01',
      jobSlug: 'job-$id',
      jobOpen: true,
    );

/// Pages of ten, newest first: page 1 is all drafts, the submitted ones come later, as for a person
/// whose recent applications are drafts.
class _Pages implements ApplicationRepository {
  final requested = <int>[];

  static final _all = [
    for (var i = 1; i <= 10; i++) _app(i, draft: true),
    for (var i = 11; i <= 20; i++) _app(i, draft: true),
    _app(21, draft: false),
    _app(22, draft: false),
    _app(23, draft: false),
  ];

  @override
  Future<Either<Failure, ApplicationsResponse>> getApplications({int? page, int? perPage}) async {
    final p = page ?? 1;
    requested.add(p);
    final size = perPage ?? 10;
    final slice = _all.skip((p - 1) * size).take(size).toList();
    final last = (_all.length / size).ceil();
    return Right(ApplicationsResponse(
      currentPage: p,
      applications: slice,
      firstPageUrl: 'x',
      from: slice.isEmpty ? 0 : (p - 1) * size + 1,
      lastPage: last,
      lastPageUrl: 'x',
      links: const [],
      nextPageUrl: p < last ? 'next' : null,
      path: 'x',
      perPage: size,
      to: slice.isEmpty ? 0 : (p - 1) * size + slice.length,
      total: _all.length,
    ));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Pages repo;

  setUp(() async {
    await di.sl.reset();
    repo = _Pages();
    di.sl.registerFactory<ApplicationsBloc>(() => ApplicationsBloc(applicationRepository: repo));
  });

  testWidgets('the Submitted tab finds the submitted applications on later pages instead of saying there are none', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(localizedApp(const ApplicationsScreen()));
    await tester.pumpAndSettle();

    // The first page holds ten drafts and nothing sent
    expect(repo.requested, contains(1));

    await tester.tap(find.text('Submitted'));
    await tester.pumpAndSettle();

    expect(repo.requested, containsAll([1, 2, 3]), reason: 'it kept asking for pages until it reached the sent ones');
    expect(find.text('Sent job 21'), findsOneWidget);
    expect(find.text('Sent job 23'), findsOneWidget);
    expect(find.text('Draft job 1'), findsNothing, reason: 'drafts do not appear under Submitted');
  });
}
