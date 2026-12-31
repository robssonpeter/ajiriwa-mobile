import '../widgets/add_document_sheet.dart';
import '../../../cv_optimization/presentation/bloc/cv_optimization_bloc.dart';
import '../../../cv_optimization/presentation/screens/cv_optimization_screen.dart';
import '../../../cv_optimization/data/optimized_cv_pdf.dart';
import '../../../cv_optimization/domain/entities/cv_optimization.dart';
import '../../../cv_optimization/domain/repositories/cv_optimization_repository.dart';
import '../widgets/application_sent_view.dart';
import '../../../applications/domain/utils/application_status.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../payments/presentation/unlock_feature.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import 'dart:async';

import '../../../../core/widgets/cover_letter_editor.dart';
import '../../data/draft_application_api.dart';
import '../widgets/cover_letter_progress.dart';
import '../../domain/entities/job_apply_context.dart';
import '../../domain/entities/job_details.dart';
import '../../domain/entities/job_screening.dart';
import '../bloc/bloc.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../widgets/apply_cv_card.dart';
import '../../../auth/presentation/widgets/choose_cv_sheet.dart';
import '../../../applications/presentation/screens/application_details_screen.dart';
import 'pre_apply_analysis_screen.dart';
import '../widgets/improved_tag.dart';
import '../../domain/entities/pre_apply_analysis.dart';
import '../../../resume/presentation/screens/cv_pdf_preview_screen.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/analytics/activity_tracker.dart';

/// Applications made in the app: the platform's own, and jobs taken by email (the platform sends
/// the employer the email on the person's behalf).
bool appliesInApp(String applicationMethod) => applicationMethod == 'ajiriwa' || applicationMethod == 'email';

/// Apply screen - allows users to apply for a job
class ApplyScreen extends StatefulWidget {
  /// Job slug
  final String slug;

  /// Application method (ajiriwa, email)
  final String applicationMethod;

  /// Screening questions (for ajiriwa method)
  final JobScreening? screening;

  /// Candidate ID (optional)
  final int? candidateId;

  /// Constructor
  const ApplyScreen({
    Key? key,
    required this.slug,
    required this.applicationMethod,
    this.screening,
    this.candidateId,
  }) : super(key: key);

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final GlobalKey<CoverLetterEditorState> _editorKey = GlobalKey<CoverLetterEditorState>();

  /// The newest completed optimized CV for this job and profile, if any; sent unless the user goes
  /// back to their usual CV (as on the website).
  CvOptimization? _optimization;
  bool _useOptimized = true;

  /// The job's CV copy a fix from the analysis went into ("Use this" on a CV fix): sent from then on.
  int? _fixedCvId;

  // What the application analysis changed in this application, so it can say so (and the person can
  // check before sending): the letter, the CV for this job, answers by question id.
  bool _letterImproved = false;
  bool _cvImproved = false;
  final Set<int> _answersImproved = {};
  int? _scoreBefore;
  bool _hasAnalysis = false;
  final _cvKey = GlobalKey();
  final _letterKey = GlobalKey();
  final _questionsKey = GlobalKey();

  bool get _anyImproved =>
      _letterImproved || (_cvImproved && _useOptimized) || _answersImproved.isNotEmpty;

  /// An analysis was shown: remember its score, and what its applied fixes changed here.
  void _onAnalysisShown(PreApplyAnalysis analysis) {
    // Told from the analysis screen's build: change this screen once that frame is done.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _hasAnalysis = true;
        _scoreBefore = analysis.score;
        for (final fix in analysis.fixes.where((f) => f.applied)) {
          if (fix.isCoverLetter && (_editorKey.currentState?.getPlainText() ?? '').trim().isNotEmpty) {
            _letterImproved = true;
          } else if (fix.isCv && _hasJobCv) {
            _cvImproved = true;
          } else if (fix.isScreening && fix.screeningId != null) {
            _answersImproved.add(fix.screeningId!);
          }
        }
      });
    });
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target,
        alignment: 0.1,
        duration: MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic);
  }

  /// "Your application is improved": one row per part the analysis changed; a row goes to it.
  Widget _buildImprovedCard(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget row(String label, String value, GlobalKey key) => InkWell(
          onTap: () => _scrollTo(key),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: label, style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: ' · $value', style: TextStyle(color: scheme.onSurfaceVariant)),
                ])),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.primary),
            ]),
          ),
        );
    final rows = <Widget>[
      if (_letterImproved) row(l10n.improvedCoverLetter, l10n.improvedWhat, _letterKey),
      if (_cvImproved && _useOptimized) row(l10n.improvedCv, l10n.improvedWhat, _cvKey),
      if (_answersImproved.isNotEmpty)
        row(l10n.improvedAnswersLabel, l10n.improvedAnswersValue(_answersImproved.length), _questionsKey),
    ];
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.6)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: scheme.primary,
            child: Icon(Icons.check_rounded, size: 17, color: scheme.onPrimary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(l10n.applicationImproved,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 4),
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Divider(height: 1, color: scheme.primary.withValues(alpha: 0.2)),
          rows[i],
        ],
        if (_scoreBefore != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(l10n.scoreBeforeChanges(_scoreBefore!), style: TextStyle(color: scheme.onSurfaceVariant)),
              TextButton(
                onPressed: () => _openAnalysis(context),
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6)),
                child: Text(l10n.checkAgain),
              ),
            ]),
          ),
      ]),
    );
  }

  /// Whether a CV made for this job exists (optimized, or fixed from the analysis).
  bool get _hasJobCv => _optimization != null || _fixedCvId != null;

  /// The job CV the application and its cover letter use, or null for the usual CV.
  int? get _jobCvId => _useOptimized ? (_fixedCvId ?? _optimization?.id) : null;

  /// Text answers, so a fix from the analysis can fill one in.
  final Map<int, TextEditingController> _answerControllers = {};

  TextEditingController _answerController(int index) => _answerControllers.putIfAbsent(
        index,
        () => TextEditingController(text: _screeningAnswers[index]['answer_text']?.toString() ?? ''),
      );
  final List<Map<String, dynamic>> _selectedCertificates = [];
  final List<Map<String, dynamic>> _screeningAnswers = [];

  // Certificates from apply context
  List<Map<String, dynamic>> _certificates = [];

  // Job details from apply context
  JobDetails? _jobDetails;
  Candidate? _candidate;

  /// Whether the cover letter has any text (drives the Write-for-me button).
  final ValueNotifier<bool> _hasCoverLetter = ValueNotifier(false);

  /// The letter is kept on the server as a draft so it is back in the editor next time (the
  /// website does the same). Saved when it is generated and a couple of seconds after the last edit.
  final DraftApplicationApi _drafts = sl<DraftApplicationApi>();
  Timer? _draftTimer;
  String? _unsavedDraft;

  // State to track if the application was successfully sent (Requirement 2)
  bool _applicationSent = false;
  String? _applicationId;

  @override
  void initState() {
    super.initState();
    _initializeScreeningAnswers();
    _loadApplyContext();
    ActivityTracker.instance.track('apply_started', props: {'job': widget.slug, 'method': widget.applicationMethod});
  }

  void _initializeScreeningAnswers() {
    appLogger.d(widget.screening);
    if (widget.screening != null) {
      for (final question in widget.screening!.questions) {
        final answerMap = {
          'question_id': question.id,
          'answer_text': '',
          'answer_choice_id': null,
          'type': question.type,
        };

        if (question.answer != null && question.answer!.isNotEmpty &&
            (question.options == null || question.optionsDecoded == null || question.optionsDecoded!.isEmpty)) {
          answerMap['answer_text'] = question.answer;
        }

        _screeningAnswers.add(answerMap);
      }
    }
  }

  void _loadApplyContext() {
    // Load apply context data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplyBloc>().add(ApplyContextRequested(widget.slug, candidateId: widget.candidateId));
    });
  }

  /// Fills the editor from the saved draft, unless the person has already started writing.
  Future<void> _restoreDraftLetter(int jobId) async {
    final letter = await _drafts.coverLetter(jobId);
    if (letter == null || !mounted) return;
    if ((_editorKey.currentState?.getPlainText() ?? '').isNotEmpty) return;
    _editorKey.currentState?.setHtml(letter);
  }

  void _scheduleDraftSave() {
    final job = _jobDetails;
    final html = _editorKey.currentState?.getHtml() ?? '';
    if (job == null || _applicationSent || (_editorKey.currentState?.getPlainText() ?? '').isEmpty) return;
    _unsavedDraft = html;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(seconds: 2), _flushDraft);
  }

  void _flushDraft() {
    _draftTimer?.cancel();
    final job = _jobDetails;
    final html = _unsavedDraft;
    _unsavedDraft = null;
    if (job == null || html == null || _applicationSent) return;
    _drafts.saveCoverLetter(job.id, html);
  }

  @override
  void dispose() {
    // Leaving the screen shortly after an edit must not lose it
    if (_draftTimer?.isActive ?? false) _flushDraft();
    _draftTimer?.cancel();
    _hasCoverLetter.dispose();
    for (final c in _answerControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ApplyBloc, ApplyState>(
      listener: (context, state) {
        if (state is ApplySuccess) {
          ActivityTracker.instance.track('application_submitted', props: {
            'job_id': _jobDetails?.id ?? 0,
            'wrote_cl': (_editorKey.currentState?.getPlainText() ?? '').isNotEmpty,
            'tailored_resume': _optimization != null,
          });
          // Requirement 2: Set success state and application ID
          setState(() {
            _applicationSent = true;
            _applicationId = state.applicationId.toString();
          });
          _draftTimer?.cancel();
          _unsavedDraft = null;
          // Note: No need for a dialog, the success screen replaces the body.
        } else if (state is ApplyFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.errorWithMessage(state.message)),
              backgroundColor: Colors.red,
            ),
          );
          // Restore form data if available
          _restoreFormData(state);
        } else if (state is ApplyContextLoaded) {
          _loadOptimization(state.applyContext.job.id);
          setState(() {
            _jobDetails = state.applyContext.job;
            _candidate = state.applyContext.candidate;
            _certificates = state.applyContext.certificates.map((cert) => {
              'id': cert.code,
              'name': cert.label,
              'type': _documentType(cert.label),
            }).toList();
          });
          // Whatever the application method: the editor is shown for all of them, and the server
          // keeps no draft for a job applied to on the employer's own site.
          if (!state.applyContext.hasSubmitted) {
            _restoreDraftLetter(state.applyContext.job.id);
          }
        } else if (state is CoverLetterGenerationSuccess) {
          _editorKey.currentState?.animateSetHtml(state.content);
          // The letter was paid for: keep it at once, not only after the typing effect has finished
          if (_jobDetails != null) _drafts.saveCoverLetter(_jobDetails!.id, state.content);
          // Claims the server could not check against the profile: say so instead of the plain
          // success message, as the website does ("Check before sending"), so a made-up detail is
          // not sent to an employer unnoticed.
          final unverified = state.unverifiedClaims;
          ScaffoldMessenger.of(context).showSnackBar(
            unverified.isEmpty
                ? SnackBar(
                    content: Text(context.l10n.coverLetterGenerated),
                    backgroundColor: Colors.green,
                  )
                : SnackBar(
                    content: Text(context.l10n.coverLetterCheckClaims(
                      unverified.take(3).map((c) => '"$c"').join(', '),
                    )),
                    backgroundColor: const Color(0xFFB45309),
                    duration: const Duration(seconds: 20),
                    showCloseIcon: true,
                  ),
          );
        } else if (state is CoverLetterMismatchWarning) {
          _confirmCoverLetterMismatch(state);
        } else if (state is CoverLetterEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.coverLetterEmpty), backgroundColor: Colors.red),
          );
        } else if (state is CoverLetterLocked) {
          _offerCoverLetterUnlock(state);
        } else if (state is CoverLetterGenerationFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.coverLetterFailed(state.message)),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.applyForJob),
          ),
          body: _buildBody(context, state),
          // Only show bottom bar if not already sent
          bottomNavigationBar: _applicationSent || (state is ApplyContextLoaded && state.applyContext.hasSubmitted) 
              ? null 
              : _buildBottomBar(context, state),
        );
      },
    );
  }

  /// A senior role far above the profile: say so before spending the generation, and write it
  /// only if the person still wants it.
  Future<void> _confirmCoverLetterMismatch(CoverLetterMismatchWarning warning) async {
    final bloc = context.read<ApplyBloc>();
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706)),
        title: Text(warning.title),
        content: Text(warning.message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.notNow)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.generateAnyway)),
        ],
      ),
    );
    if (go == true) {
      final r = warning.retry;
      bloc.add(CoverLetterGenerated(
          useOptimizedCv: _hasJobCv ? _useOptimized : null,
          cvOptimizationId: _jobCvId,
        jobId: r.jobId,
        startingPoint: r.startingPoint,
        refineInstructions: r.refineInstructions,
        candidateId: r.candidateId,
        acknowledgeMismatch: true,
      ));
    }
  }

  /// AI cover letters are not in the user's plan: offer a one-off purchase (or the plans) and,
  /// once paid, generate the letter they asked for.
  Future<void> _offerCoverLetterUnlock(CoverLetterLocked locked) async {
    final bloc = context.read<ApplyBloc>();
    final retry = locked.retry;

    // Already the repeat after the offer and still locked: the one-off purchase for this job is
    // spent (the server counts a spent purchase as "paid", so the offer says "unlocked" again and
    // this used to loop forever). Reworking a letter already bought is free on the server, so write
    // it again as a refinement; if that is refused too, stop and say so.
    // Used-up rewrites are a different matter: the letter can be bought again, so always offer it.
    if (retry.afterUnlock && !locked.rewritesUsedUp) {
      if (retry.refineInstructions == null) {
        bloc.add(CoverLetterGenerated(
          useOptimizedCv: _hasJobCv ? _useOptimized : null,
          cvOptimizationId: _jobCvId,
          jobId: retry.jobId,
          startingPoint: retry.startingPoint,
          refineInstructions: context.l10n.coverLetterWriteAgainInstructions,
          candidateId: retry.candidateId,
          acknowledgeMismatch: retry.acknowledgeMismatch,
          afterUnlock: true,
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.coverLetterAlreadyUsed), backgroundColor: Colors.red),
        );
      }
      return;
    }

    final unlocked = await offerFeatureUnlock(
      context,
      featureKey: 'cover_letter_assistance',
      featureName: context.l10n.featureAiCoverLetters,
      jobId: locked.retry.jobId,
      onSeePlans: () => context.pushNamed(AppRouter.subscription),
      // Where nothing is sold, this is not the end: the letter can be written by hand
      fallbackHint: context.l10n.coverLetterWriteOwnHint,
      fallbackLabel: context.l10n.coverLetterWriteOwn,
      reason: locked.rewritesUsedUp ? locked.message : null,
    );
    if (unlocked) {
      bloc.add(CoverLetterGenerated(
          useOptimizedCv: _hasJobCv ? _useOptimized : null,
          cvOptimizationId: _jobCvId,
        jobId: retry.jobId,
        startingPoint: retry.startingPoint,
        refineInstructions: retry.refineInstructions,
        candidateId: retry.candidateId,
        acknowledgeMismatch: retry.acknowledgeMismatch,
        afterUnlock: true,
      ));
    }
  }

  void _restoreFormData(ApplyFailure state) {
    if (state.details != null) {
      if (state.details!.containsKey('screeningAnswers')) {
        final screeningAnswers = state.details!['screeningAnswers'] as List<Map<String, dynamic>>;
        if (screeningAnswers.length == _screeningAnswers.length) {
          setState(() {
            for (int i = 0; i < screeningAnswers.length; i++) {
              _screeningAnswers[i]['answer_text'] = screeningAnswers[i]['answer_text'];
              _screeningAnswers[i]['answer_choice_id'] = screeningAnswers[i]['answer_choice_id'];
            }
          });
        }
      }

      if (state.details!.containsKey('coverLetter') && state.details!['coverLetter'] != null) {
        _editorKey.currentState?.setHtml(state.details!['coverLetter'] as String);
      }

      if (state.details!.containsKey('attachments') && state.details!['attachments'] != null) {
        final attachments = state.details!['attachments'] as List<Map<String, dynamic>>;
        setState(() {
          _selectedCertificates.clear();
          for (final attachment in attachments) {
            final certificate = _certificates.firstWhere(
                  (cert) => cert['id'] == attachment['file_id'],
              orElse: () => Map<String, dynamic>.from(attachment),
            );
            _selectedCertificates.add(certificate);
          }
        });
      }
    }
  }

  Widget _buildBody(BuildContext context, ApplyState state) {
    if (_applicationSent) {
      // Requirement 2: Show success screen
      return _buildSuccessScreen(context);
    }

    // Check if user has already applied for this job
    if (state is ApplyContextLoaded && state.applyContext.hasSubmitted) {
      return _buildAlreadyAppliedScreen(context, state.applyContext.application);
    }

    // Check if job is past its deadline or not active
    if (_jobDetails != null) {
      if (_jobDetails!.expired) {
        return _buildJobNotAvailableScreen(context, context.l10n.jobPastDeadline);
      }

      if (_jobDetails!.status != 1) {
        return _buildJobNotAvailableScreen(context, context.l10n.jobNotActive);
      }
    }

    if (state is ApplySubmitting || (state is ApplyInitial && _jobDetails == null)) {
      // Requirement 3: Show skeleton loader while context loads
      return _buildSkeletonLoader();
    }

    // Main Form Content
    Widget formContent = SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Job details card, full width like the cards under it (it hugged the title).
          SizedBox(
            width: double.infinity,
            child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _jobDetails?.title ?? 'Job Title',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _jobDetails?.company.name ?? 'Company Name',
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ),
          if (_anyImproved) _buildImprovedCard(context),
          const SizedBox(height: 12),
          KeyedSubtree(key: _cvKey, child: _buildCvCard(context)),
          const SizedBox(height: 16),

          // Screening questions (if any)
          if (widget.screening != null) ...[
            Text(
              key: _questionsKey,
              context.l10n.screeningQuestions,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...widget.screening!.questions.map((question) {
              final index = widget.screening!.questions.indexOf(question);
              return _buildScreeningQuestion(question, index);
            }).toList(),
            const SizedBox(height: 16),
          ],

          // Cover letter
          Row(
            key: _letterKey,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(
                    context.l10n.coverLetterRequired,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_letterImproved) const ImprovedTag(),
                ]),
              ),
              if (state is CoverLetterGenerating)
                const SizedBox.shrink()
              else
                ValueListenableBuilder<bool>(
                  valueListenable: _hasCoverLetter,
                  builder: (_, hasText, __) => hasText
                      ? TextButton.icon(
                          onPressed: () => _generateAiCoverLetter(context),
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: Text(context.l10n.refineWithAi),
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context).colorScheme.secondary,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (state is CoverLetterGenerating)
            CoverLetterProgress(key: ValueKey(state.progressId), progressId: state.progressId),
          CoverLetterEditor(
            key: _editorKey,
            onChanged: (_) {
              final has = (_editorKey.currentState?.getPlainText() ?? '').isNotEmpty;
              if (_hasCoverLetter.value != has) _hasCoverLetter.value = has;
              _scheduleDraftSave();
            },
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _hasCoverLetter,
            builder: (_, hasText, __) => hasText || state is CoverLetterGenerating
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton.icon(
                      onPressed: () => _generateAiCoverLetter(context),
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: Text(context.l10n.writeItForMe),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 46)),
                    ),
                  ),
          ),
          const SizedBox(height: 16),

          // Certificates
          Text(
            context.l10n.certificatesOptional,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            // With none, "tick the ones to attach" pointed at nothing: say how to add one.
            _certificates.isEmpty ? context.l10n.docNoneYet : context.l10n.certificatesHint,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ..._certificates.map((certificate) {
            final isSelected = _selectedCertificates.any((c) => c['id'] == certificate['id']);
            return CheckboxListTile(
              title: Text(certificate['name']),
              value: isSelected,
              onChanged: (value) {
                if (state is! ApplySubmitting) { // Prevent changes while submitting
                  setState(() {
                    if (value == true) {
                      _selectedCertificates.add(certificate);
                    } else {
                      _selectedCertificates.removeWhere((c) => c['id'] == certificate['id']);
                    }
                  });
                }
              },
            );
          }).toList(),
          const SizedBox(height: 8),
          // Add a certificate or other document right here (saved to the CV for next time too), ticked at once.
          OutlinedButton.icon(
            onPressed: state is ApplySubmitting ? null : _addDocument,
            icon: const Icon(Icons.add_rounded),
            label: Text(_certificates.isEmpty ? context.l10n.docAdd : context.l10n.docAddAnother),
            style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 46)),
          ),
        ],
      ),
    );

    // Requirement 1: Overlay loader when submitting
    return Stack(
      children: [
        // 1. The visible form content
        formContent,

        // 2. The overlay loader
        if (state is ApplySubmitting)
          Positioned.fill(
            child: Container(
              color: Theme.of(context).colorScheme.onSurfaceVariant, // Semi-transparent overlay
              child: Center(
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: Card(
                    color: Theme.of(context).colorScheme.surface,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppLoader(),
                        SizedBox(height: 10),
                        Text(context.l10n.submittingEllipsis, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // --- Requirement 2: Success Screen ---
  Widget _buildSuccessScreen(BuildContext context) {
    return ApplicationSentView(
      title: context.l10n.applicationSentTitle,
      message: context.l10n.applicationSentMessage(_jobDetails?.title ?? context.l10n.theJob),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<ApplyBloc>().add(const ApplyReset()); // Reset state
            },
            icon: const Icon(Icons.search),
            label: Text(context.l10n.browseMoreJobs),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: () => _openApplication(context, int.tryParse(_applicationId ?? '')),
            icon: const Icon(Icons.assignment),
            label: Text(context.l10n.viewApplicationStatus),
          ),
        ),
      ],
    );
  }

  /// Leaves the apply screen and opens the application (or the list when its id is unknown).
  void _openApplication(BuildContext context, int? applicationId) {
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    context.read<ApplyBloc>().add(const ApplyReset());
    navigator.pop();
    if (applicationId != null && applicationId > 0) {
      ApplicationDetailsScreen.open(navigator, applicationId);
    } else {
      router.go(AppRouter.applicationsPath);
    }
  }

  // --- Already Applied Screen ---
  Widget _buildAlreadyAppliedScreen(BuildContext context, JobApplication? application) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.info_outline,
              color: Colors.blue,
              size: 80,
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.alreadyAppliedTitle,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.alreadyAppliedMessage(_jobDetails?.title ?? context.l10n.thisJob),
              style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (application != null) ...[
              const SizedBox(height: 16),
              Text(
                context.l10n.applicationIdLabel('${application.id}'),
                style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.statusLine(localizedApplicationStatusName(context.l10n, application.statusLabel)),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.appliedOnLabel(application.appliedAt),
                style: const TextStyle(fontSize: 14),
              ),
            ],
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop(); // Pop this screen
                  context.read<ApplyBloc>().add(const ApplyReset()); // Reset state
                },
                icon: const Icon(Icons.search),
                label: Text(context.l10n.browseMoreJobs),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => _openApplication(context, application?.id),
                icon: const Icon(Icons.assignment),
                label: Text(context.l10n.viewApplicationStatus),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Job Not Available Screen ---
  Widget _buildJobNotAvailableScreen(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 80,
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.jobNotAvailable,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop(); // Pop this screen
                  context.read<ApplyBloc>().add(const ApplyReset()); // Reset state
                },
                icon: const Icon(Icons.search),
                label: Text(context.l10n.browseMoreJobs),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Requirement 3: Skeleton Loader ---
  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Job details card skeleton
          _buildShimmerItem(height: 80, isCard: true),
          const SizedBox(height: 16),
          // Screening questions title skeleton
          _buildShimmerItem(width: 200, height: 20),
          const SizedBox(height: 8),
          // Question 1 skeleton
          _buildShimmerItem(height: 100, isCard: true),
          // Question 2 skeleton
          _buildShimmerItem(height: 100, isCard: true),
          const SizedBox(height: 16),
          // Cover Letter title skeleton
          _buildShimmerItem(width: 150, height: 20),
          const SizedBox(height: 8),
          // Cover letter text field skeleton
          _buildShimmerItem(height: 120),
          const SizedBox(height: 16),
          // Certificates title skeleton
          _buildShimmerItem(width: 150, height: 20),
          const SizedBox(height: 8),
          // Certificate list item skeletons
          _buildShimmerItem(height: 50),
          _buildShimmerItem(height: 50),
        ],
      ),
    );
  }

  Widget _buildShimmerItem({required double height, double? width, bool isCard = false}) {
    // This is a simplified static placeholder for the skeleton effect.
    // For a true "shimmer" effect, you would typically use a package like 'shimmer'
    // or a custom animation, but this provides the required structural layout.
    final placeholder = Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(isCard ? 8.0 : 4.0),
      ),
    );

    return isCard ? Card(child: Padding(padding: const EdgeInsets.all(16.0), child: placeholder)) : placeholder;
  }

  // --- Form Building Helpers (Retained) ---

  Widget _buildScreeningQuestion(ScreeningQuestion question, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Text(
                  '${index + 1}. ${question.question}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (_answersImproved.contains(question.id)) const Padding(padding: EdgeInsets.only(left: 8), child: ImprovedTag()),
            ]),
            if (question.description != null) ...[
              const SizedBox(height: 4),
              Text(
                question.description!,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            _buildInputField(question, index),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(ScreeningQuestion question, int index) {
    // Check if the question has options, if so, display a selection input regardless of the inputType
    final isSubmitting = context.read<ApplyBloc>().state is ApplySubmitting;

    if (question.options != null && question.optionsDecoded!.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: question.optionsDecoded!.map((option) {
          return RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: _screeningAnswers[index]['answer_text'],
            onChanged: isSubmitting ? null : (value) {
              setState(() {
                _screeningAnswers[index]['answer_text'] = value;
              });
            },
          );
        }).toList(),
      );
    }

    // If no options, determine the input type
    final inputType = question.inputType ?? 'text';

    switch (inputType) {
      case 'number':
        return TextField(
          enabled: !isSubmitting,
          controller: _answerController(index),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            setState(() {
              _screeningAnswers[index]['answer_text'] = value;
            });
          },
          decoration: InputDecoration(
            hintText: context.l10n.enterNumber,
            border: const OutlineInputBorder(),
          ),
        );

      case 'text':
      case null:
        return TextField(
          enabled: !isSubmitting,
          controller: _answerController(index),
          maxLines: 3,
          onChanged: (value) {
            setState(() {
              _screeningAnswers[index]['answer_text'] = value;
            });
          },
          decoration: InputDecoration(
            hintText: context.l10n.enterAnswer,
            border: OutlineInputBorder(),
          ),
        );

      case 'select':
        final options = question.optionsDecoded ?? [];
        if (options.isEmpty) {
          return Text(context.l10n.noOptions);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: options.map((option) {
            return RadioListTile<String>(
              title: Text("$option"),
              value: option,
              groupValue: _screeningAnswers[index]['answer_text'],
              onChanged: isSubmitting ? null : (value) {
                setState(() {
                  _screeningAnswers[index]['answer_text'] = value;
                });
              },
            );
          }).toList(),
        );

      case 'date':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              onPressed: isSubmitting ? null : () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2100),
                );

                if (date != null) {
                  setState(() {
                    _screeningAnswers[index]['answer_text'] =
                    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                  });
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(context.l10n.pickDate),
            ),
            if (_screeningAnswers[index]['answer_text']?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.selectedDate('${_screeningAnswers[index]['answer_text']}'),
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        );

      case 'file':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              onPressed: isSubmitting ? null : () {
                // TODO: Implement file picking
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.l10n.fileUploadSoon),
                  ),
                );
              },
              icon: const Icon(Icons.upload_file),
              label: Text(context.l10n.uploadFile),
            ),
            if (_screeningAnswers[index]['answer_text']?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.selectedFile('${_screeningAnswers[index]['answer_text']}'),
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        );

      default:
      // For multiple_choice and any other types
        if (question.choices != null && question.choices!.isNotEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: question.choices!.map((choice) {
              return RadioListTile<int>(
                title: Text(choice.text),
                value: choice.id,
                groupValue: _screeningAnswers[index]['answer_choice_id'],
                onChanged: isSubmitting ? null : (value) {
                  setState(() {
                    _screeningAnswers[index]['answer_choice_id'] = value;
                  });
                },
              );
            }).toList(),
          );
        } else {
          return TextField(
            enabled: !isSubmitting,
            onChanged: (value) {
              setState(() {
                _screeningAnswers[index]['answer_text'] = value;
              });
            },
            decoration: InputDecoration(
              hintText: context.l10n.enterAnswer,
              border: OutlineInputBorder(),
            ),
          );
        }
    }
  }

  Widget _buildBottomBar(BuildContext context, ApplyState state) {
    final isSubmitting = state is ApplySubmitting;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isSubmitting ? null : () => _openAnalysis(context),
              icon: const Icon(Icons.analytics_outlined, size: 18),
              label: Text(_hasAnalysis ? context.l10n.openAnalysis : context.l10n.analyzeMyApplication),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.secondary,
                side: BorderSide(color: Theme.of(context).colorScheme.secondary),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 56.0,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : () => _submitApplication(context),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
              ),
              child: Text(
                context.l10n.submitApplication,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openAnalysis(BuildContext context) {
    // Build a map of screening responses keyed by question ID
    final screeningMap = <String, dynamic>{};
    if (widget.screening != null) {
      for (int i = 0; i < widget.screening!.questions.length; i++) {
        final question = widget.screening!.questions[i];
        final answer = _screeningAnswers[i];
        final value = answer['answer_text']?.toString().isNotEmpty == true
            ? answer['answer_text']
            : answer['answer_choice_id']?.toString();
        if (value != null) {
          screeningMap[question.id.toString()] = value;
        }
      }
    }

    Navigator.push<PreApplyAction>(
      context,
      MaterialPageRoute(
        builder: (_) => PreApplyAnalysisScreen(
          jobId: _jobDetails?.id,
          jobSlug: widget.slug,
          jobTitle: _jobDetails?.title ?? '',
          coverLetter: (_editorKey.currentState?.getPlainText() ?? '').isNotEmpty
              ? _editorKey.currentState?.getHtml()
              : null,
          screeningResponses: screeningMap.isNotEmpty ? screeningMap : null,
          cvOptimizationId: _jobCvId,
          // The last analysis of this job opens as it was (no AI call); Check again re-runs it.
          runIfMissing: true,
          handlers: AnalysisHandlers(
            onCoverLetterFix: (before, text) {
              _applyCoverLetterFix(before, text);
              setState(() => _letterImproved = true);
            },
            onScreeningFix: (id, text) {
              _applyScreeningFix(id, text);
              setState(() => _answersImproved.add(id));
            },
            onCvFixed: (id) => setState(() {
              _fixedCvId = id;
              _useOptimized = true;
              _cvImproved = true;
            }),
            onAnalysisShown: _onAnalysisShown,
            coverLetter: () => (_editorKey.currentState?.getPlainText() ?? '').isNotEmpty
                ? _editorKey.currentState?.getHtml()
                : null,
          ),
        ),
      ),
    ).then((action) {
      if (mounted) setState(() => _hasAnalysis = true);
      // "Write it for me" on a weakness in the analysis comes back here.
      if (action == PreApplyAction.writeCoverLetter && mounted) _generateAiCoverLetter(this.context);
    });
  }

  void _submitApplication(BuildContext context) {
    // --- Validation Logic (Retained) ---
    if (widget.screening != null) {
      for (int i = 0; i < widget.screening!.questions.length; i++) {
        final question = widget.screening!.questions[i];
        final answer = _screeningAnswers[i];
        final inputType = question.inputType ?? 'text';

        if (question.necessity == 'required') {
          final hasOptions = question.options != null && question.optionsDecoded != null && question.optionsDecoded!.isNotEmpty;
          final isChoice = question.choices != null && question.choices!.isNotEmpty;

          if (hasOptions || inputType == 'select') {
            if (answer['answer_text'] == null || answer['answer_text'].isEmpty) {
              _showValidationError(context, context.l10n.pleaseSelectOption(i + 1));
              return;
            }
          } else if (isChoice) {
            if (answer['answer_choice_id'] == null) {
              _showValidationError(context, context.l10n.pleaseSelectOption(i + 1));
              return;
            }
          } else {
            if (answer['answer_text'] == null || answer['answer_text'].isEmpty) {
              _showValidationError(context, context.l10n.pleaseAnswerQuestion(i + 1));
              return;
            }
          }
        }

        // Validate number input
        if (inputType == 'number' && answer['answer_text'] != null && answer['answer_text'].isNotEmpty) {
          try {
            final userValue = double.parse(answer['answer_text']);

            if (question.questionType == 'minimum' && question.answer != null) {
              final minValue = double.parse(question.answer!);
              if (userValue < minValue) {
                _showValidationError(
                    context,
                    context.l10n.answerMinimum(i + 1, question.answer ?? '')
                );
                return;
              }
            }
          } catch (e) {
            _showValidationError(context, context.l10n.pleaseEnterValidNumber(i + 1));
            return;
          }
        }
      }
    }

    // The server requires a cover letter; certificates are optional.
    if (appliesInApp(widget.applicationMethod) && (_editorKey.currentState?.getPlainText() ?? '').isEmpty) {
      _showValidationError(context, context.l10n.pleaseWriteCoverLetter);
      return;
    }

    final attachments = _selectedCertificates.map((certificate) {
      return {
        'file_id': certificate['id'],
        'type': certificate['type'],
      };
    }).toList();

    // Find the resume ID, defaulting to the first selected certificate if 'resume' type is not explicitly found
    final int? resumeId = _selectedCertificates.isEmpty
        ? null
        : _selectedCertificates.firstWhere(
            (c) => c['type'] == 'resume',
            orElse: () => _selectedCertificates.first,
          )['id'] as int?;

    // --- Submission Event ---
    // A job taken by email is applied to the same way: the platform sends the employer the email
    // itself. (This used to record an "apply intent" with mode 'email', which the server rejects as
    // an invalid mode, so the application was never sent.)
    if (appliesInApp(widget.applicationMethod)) {
      context.read<ApplyBloc>().add(
        ApplySubmitted(
          jobId: _jobDetails?.id ?? 0,
          screeningAnswers: _screeningAnswers,
          resumeId: resumeId,
          coverLetter: _editorKey.currentState?.getHtml() ?? '',
          attachments: attachments,
          candidateId: widget.candidateId,
          cvOptimizationId: _jobCvId,
        ),
      );
    }
  }

  /// Finds the CV the candidate optimized for this job: the newest completed one made from the
  /// profile that is applying.
  Future<void> _loadOptimization(int jobId) async {
    if (jobId <= 0) return;
    try {
      final all = await sl<CvOptimizationRepository>().getOptimizationsForJob(jobId);
      final auth = context.read<AuthBloc>().state;
      final profileId = widget.candidateId ?? (auth is Authenticated ? auth.user.selectedCandidateId : null);
      final usable = all.where((o) => o.isCompleted && (profileId == null || o.candidateId == profileId)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (!mounted || usable.isEmpty) return;
      setState(() => _optimization = usable.first);
    } catch (_) {
      // No optimized CV to offer: the profile is sent, as before.
    }
  }

  void _viewJobCv(BuildContext context, int id) {
    final opt = _optimization;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CvPdfPreviewScreen(
        title: opt != null && opt.id == id ? context.l10n.optimizedCvVersion(opt.version) : context.l10n.cvoTitle,
        loader: (_) => loadOptimizedCvPdf(id),
        canLeaveApp: () async => true,
      ),
    ));
  }

  /// Optimize again from here; a new version is used when it comes back.
  Future<void> _optimizeAgain(BuildContext context) async {
    final job = _jobDetails;
    if (job == null) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: sl<CvOptimizationBloc>(),
        child: CvOptimizationScreen(jobId: job.id, jobTitle: job.title),
      ),
    ));
    if (!mounted) return;
    _fixedCvId = null;
    await _loadOptimization(job.id);
    if (mounted) setState(() => _useOptimized = true);
  }

  /// A cover letter fix from the analysis: the sentence replaced where it is, or the new text added
  /// before the closing and sign-off (edited in place: nothing else in the letter changes).
  void _applyCoverLetterFix(String before, String text) {
    final editor = _editorKey.currentState;
    if (editor == null) return;
    // A whole letter (from the cover letter writer) fills an empty editor or replaces the letter;
    // its paragraphs and sign-off lines are kept (in one <p> they ran together).
    if (editor.getPlainText().isEmpty || isWholeLetter(text)) {
      editor.setHtml(plainTextToLetterHtml(text));
    } else {
      editor.replaceOrInsert(before, text);
    }
    setState(() {});
  }

  /// An answer to a screening question, from a fix in the analysis.
  void _applyScreeningFix(int screeningId, String text) {
    final questions = widget.screening?.questions ?? const [];
    final index = questions.indexWhere((q) => q.id == screeningId);
    if (index < 0 || index >= _screeningAnswers.length) return;
    setState(() {
      _screeningAnswers[index]['answer_text'] = text;
      _answerController(index).text = text;
    });
  }

  Widget _buildCvCard(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final profiles = authState is Authenticated ? (authState.user.candidates ?? const []) : const [];
    final candidate = _candidate;
    final name = (candidate?.professionalTitle?.trim().isNotEmpty ?? false)
        ? candidate!.professionalTitle!.trim()
        : [candidate?.firstName, candidate?.lastName].whereType<String>().join(' ');

    return ApplyCvCard(
      improved: _cvImproved && _useOptimized,
      profileName: name.isEmpty ? context.l10n.yourCv : name,
      canChange: profiles.length > 1,
      hasOptimized: _hasJobCv,
      useOptimized: _useOptimized,
      onUseOptimized: _switchOptimized,
      onOptimizeAgain: _jobDetails == null ? null : () => _optimizeAgain(context),
      // The CV page by page, as the PDF an employer receives: the version that will be sent
      onPreview: () => _jobCvId != null
          ? _viewJobCv(context, _jobCvId!)
          : Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CvPdfPreviewScreen())),
      onChange: () => _changeProfile(context),
    );
  }

  /// Sends the optimized or the usual CV. A cover letter already written came from the other one,
  /// so say so (it can be rewritten from the CV now chosen).
  void _switchOptimized(bool useOptimized) {
    setState(() => _useOptimized = useOptimized);
    final hasLetter = (_editorKey.currentState?.getPlainText() ?? '').trim().isNotEmpty;
    if (hasLetter) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.coverLetterFromOtherCv)));
    }
  }

  /// Switching profile changes who is applying, so this screen closes and the user starts
  /// again from the job with the other CV.
  Future<void> _changeProfile(BuildContext context) async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) return;
    final user = authState.user;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final authBloc = context.read<AuthBloc>();
    final switched = context.l10n.profileSwitched;

    final chosen = await showChooseCvSheet(
      context,
      profiles: user.candidates ?? const [],
      selectedId: user.selectedCandidateId,
    );
    if (chosen == null) return;
    authBloc.add(SwitchCandidateEvent(chosen));
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(switched)));
  }

  Future<void> _addDocument() async {
    final doc = await showAddDocumentSheet(context);
    if (doc == null || !mounted) return;
    final entry = {'id': doc.id, 'name': doc.name, 'type': _documentType(doc.name)};
    setState(() {
      _certificates.add(entry);
      _selectedCertificates.add(entry);
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.docAdded(doc.name))));
  }

  /// A CV ("resume" or "CV" in its name) goes as the application's resume; anything else as a document.
  static String _documentType(String name) {
    final lower = name.toLowerCase();
    return lower.contains('resume') || RegExp(r'\bcv\b').hasMatch(lower) ? 'resume' : 'document';
  }

  void _showValidationError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _generateAiCoverLetter(BuildContext context) {
    if (_jobDetails == null) return;

    final currentHtml = _editorKey.currentState?.getHtml() ?? '';
    final startingPoint = (_editorKey.currentState?.getPlainText() ?? '').isNotEmpty ? currentHtml : null;

    if (startingPoint != null) {
      // Show refinement dialog
      _showRefinementDialog(context, startingPoint);
    } else {
      // Direct generation
      context.read<ApplyBloc>().add(
        CoverLetterGenerated(
          useOptimizedCv: _hasJobCv ? _useOptimized : null,
          cvOptimizationId: _jobCvId,
          jobId: _jobDetails!.id,
          candidateId: widget.candidateId,
        ),
      );
    }
  }

  void _showRefinementDialog(BuildContext context, String startingPoint) {
    final TextEditingController refineController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.refineWithAi),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.refineInstruction),
            const SizedBox(height: 12),
            TextField(
              controller: refineController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: context.l10n.refineHint,
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final instructions = refineController.text.trim();
              Navigator.pop(context);
              this.context.read<ApplyBloc>().add(
                CoverLetterGenerated(
          useOptimizedCv: _hasJobCv ? _useOptimized : null,
          cvOptimizationId: _jobCvId,
                  jobId: _jobDetails!.id,
                  startingPoint: startingPoint,
                  refineInstructions: instructions.isNotEmpty ? instructions : null,
                  candidateId: widget.candidateId,
                ),
              );
            },
            child: Text(context.l10n.refine),
          ),
        ],
      ),
    );
  }
}
