import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection_container.dart' as di;
import '../../../core/l10n/locale_controller.dart';
import '../../../core/navigation/app_router.dart';
import '../../auth/domain/entities/user.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../domain/cv_draft.dart';
import 'cv_assistant_cubit.dart';

/// "Make my CV for me": a short form, then the server writes a professional CV from it.
class CvAssistantScreen extends StatelessWidget {
  const CvAssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final user = auth is Authenticated ? auth.user : null;
    final candidateId = user == null
        ? 0
        : (user.candidateDetails?['id'] as int? ??
            user.selectedCandidateId ??
            0);

    return BlocProvider(
      create: (_) => CvAssistantCubit(di.sl(), candidateId),
      child: _CvAssistantView(user: user),
    );
  }
}

class _CvAssistantView extends StatefulWidget {
  final User? user;
  const _CvAssistantView({required this.user});

  @override
  State<_CvAssistantView> createState() => _CvAssistantViewState();
}

class _CvAssistantViewState extends State<_CvAssistantView> {
  late final CvDraft _draft;
  int _step = 0;
  String? _formError;

  static const _steps = 4;

  @override
  void initState() {
    super.initState();
    final name = splitFullName(widget.user?.name ?? '');
    _draft = CvDraft(
      firstName: name.first,
      middleName: name.middle,
      lastName: name.last,
      email: widget.user?.email ?? '',
      professionalTitle: widget.user?.headline ?? '',
    );
    if (_draft.experiences.isEmpty) _draft.experiences.add(ExperienceEntry());
    if (_draft.education.isEmpty) _draft.education.add(EducationEntry());
  }

  void _next() {
    final l10n = context.l10n;
    if (_step == 0 &&
        (_draft.firstName.trim().isEmpty || _draft.lastName.trim().isEmpty)) {
      setState(() => _formError = l10n.cvaNeedName);
      return;
    }
    setState(() {
      _formError = null;
      _step++;
    });
  }

  void _write() {
    if (!_draft.hasEnough) {
      setState(() => _formError =
          _draft.firstName.trim().isEmpty || _draft.lastName.trim().isEmpty
              ? context.l10n.cvaNeedName
              : context.l10n.cvaNeedSomething);
      return;
    }
    setState(() => _formError = null);
    context.read<CvAssistantCubit>().write(_draft);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CvAssistantCubit, CvAssistantState>(
      builder: (context, state) {
        return switch (state.phase) {
          CvAssistantPhase.filling => _form(context, state),
          CvAssistantPhase.writing => _Busy(
              title: context.l10n.cvaWriting,
              note: context.l10n.cvaWritingWait),
          CvAssistantPhase.questions => _Questions(state: state),
          CvAssistantPhase.ready => _Ready(state: state),
          CvAssistantPhase.saving =>
            _Busy(title: context.l10n.cvaSaveToProfile, note: null),
          CvAssistantPhase.saved => _Saved(isDraft: state.isDraft),
        };
      },
    );
  }

  Widget _form(BuildContext context, CvAssistantState state) {
    final l10n = context.l10n;
    final labels = [
      l10n.cvaStepAbout,
      l10n.cvaStepWork,
      l10n.cvaStepStudy,
      l10n.cvaStepSkills
    ];
    final failed = state.error != null;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.makeCvForMe)),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Row(
                  children: [
                    for (var i = 0; i < _steps; i++) ...[
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: i <= _step
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context)
                                        .colorScheme
                                        .outlineVariant,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(labels[i],
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: i == _step
                                        ? FontWeight.w800
                                        : FontWeight.w500)),
                          ],
                        ),
                      ),
                      if (i < _steps - 1) const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    switch (_step) {
                      0 => _AboutStep(draft: _draft),
                      1 => _WorkStep(
                          draft: _draft, onChanged: () => setState(() {})),
                      2 => _StudyStep(
                          draft: _draft, onChanged: () => setState(() {})),
                      _ => _SkillsStep(
                          draft: _draft, onChanged: () => setState(() {})),
                    },
                    if (_formError != null || failed) ...[
                      const SizedBox(height: 12),
                      Text(_formError ?? l10n.cvaBuildFailed,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    if (_step > 0) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() {
                            _formError = null;
                            _step--;
                          }),
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 52)),
                          child: Text(l10n.cvaBack),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: _step < _steps - 1 ? _next : _write,
                        style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52)),
                        child: Text(_step < _steps - 1
                            ? l10n.cvaNext
                            : l10n.cvaWriteMyCv),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    border: const OutlineInputBorder(),
    alignLabelWithHint: true);

class _AboutStep extends StatelessWidget {
  final CvDraft draft;
  const _AboutStep({required this.draft});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget field(String label, String value, void Function(String) set,
            {String? hint,
            TextInputType? type,
            int lines = 1,
            TextCapitalization caps = TextCapitalization.words}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TextFormField(
            initialValue: value,
            onChanged: set,
            keyboardType: type,
            minLines: lines,
            maxLines: lines == 1 ? 1 : lines + 2,
            textCapitalization: caps,
            decoration: _decoration(label, hint: hint),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.makeCvDescription,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4)),
        const SizedBox(height: 20),
        field(l10n.cvaFirstName, draft.firstName, (v) => draft.firstName = v),
        field(l10n.cvaLastName, draft.lastName, (v) => draft.lastName = v),
        field(l10n.cvaPhone, draft.phone, (v) => draft.phone = v,
            type: TextInputType.phone),
        field(l10n.cvaEmail, draft.email, (v) => draft.email = v,
            type: TextInputType.emailAddress, caps: TextCapitalization.none),
        field(l10n.cvaLocation, draft.address, (v) => draft.address = v),
        field(l10n.cvaJobTitle, draft.professionalTitle,
            (v) => draft.professionalTitle = v,
            hint: l10n.cvaJobTitleHint),
        field(l10n.cvaObjective, draft.careerObjective,
            (v) => draft.careerObjective = v,
            hint: l10n.cvaObjectiveHint,
            lines: 3,
            caps: TextCapitalization.sentences),
      ],
    );
  }
}

class _WorkStep extends StatelessWidget {
  final CvDraft draft;
  final VoidCallback onChanged;
  const _WorkStep({required this.draft, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.cvaWorkIntro,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4)),
        const SizedBox(height: 16),
        for (final job in draft.experiences)
          _EntryCard(
            key: ObjectKey(job),
            onRemove: () {
              draft.experiences.remove(job);
              onChanged();
            },
            children: [
              TextFormField(
                initialValue: job.company,
                onChanged: (v) => job.company = v,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(l10n.cvaCompany),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: job.title,
                onChanged: (v) => job.title = v,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(l10n.cvaRole),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: job.startDate,
                      onChanged: (v) => job.startDate = v,
                      decoration: _decoration(l10n.cvaStarted,
                          hint: l10n.cvaStartedHint),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      initialValue: job.endDate,
                      enabled: !job.currentlyWorking,
                      onChanged: (v) => job.endDate = v,
                      decoration:
                          _decoration(l10n.cvaEnded, hint: l10n.cvaStartedHint),
                    ),
                  ),
                ],
              ),
              CheckboxListTile(
                value: job.currentlyWorking,
                onChanged: (v) {
                  job.currentlyWorking = v ?? false;
                  onChanged();
                },
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.cvaStillWorking),
              ),
              TextFormField(
                initialValue: job.description,
                onChanged: (v) => job.description = v,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration:
                    _decoration(l10n.cvaDidWhat, hint: l10n.cvaDidWhatHint),
              ),
            ],
          ),
        OutlinedButton.icon(
          onPressed: () {
            draft.experiences.add(ExperienceEntry());
            onChanged();
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.cvaAddJob),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ],
    );
  }
}

class _StudyStep extends StatelessWidget {
  final CvDraft draft;
  final VoidCallback onChanged;
  const _StudyStep({required this.draft, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.cvaStudyIntro,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4)),
        const SizedBox(height: 16),
        for (final edu in draft.education)
          _EntryCard(
            key: ObjectKey(edu),
            onRemove: () {
              draft.education.remove(edu);
              onChanged();
            },
            children: [
              TextFormField(
                initialValue: edu.institute,
                onChanged: (v) => edu.institute = v,
                textCapitalization: TextCapitalization.sentences,
                decoration: _decoration(l10n.cvaSchool),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: edu.degreeTitle,
                onChanged: (v) => edu.degreeTitle = v,
                textCapitalization: TextCapitalization.sentences,
                decoration: _decoration(l10n.cvaQualification,
                    hint: l10n.cvaQualificationHint),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: edu.year,
                enabled: !edu.currentlyStudying,
                keyboardType: TextInputType.number,
                onChanged: (v) => edu.year = v,
                decoration: _decoration(l10n.cvaYearDone),
              ),
              CheckboxListTile(
                value: edu.currentlyStudying,
                onChanged: (v) {
                  edu.currentlyStudying = v ?? false;
                  onChanged();
                },
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.cvaStillStudying),
              ),
            ],
          ),
        OutlinedButton.icon(
          onPressed: () {
            draft.education.add(EducationEntry());
            onChanged();
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.cvaAddSchool),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  final List<Widget> children;
  final VoidCallback onRemove;
  const _EntryCard({super.key, required this.children, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.close, size: 16),
                label: Text(context.l10n.cvaRemove),
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SkillsStep extends StatefulWidget {
  final CvDraft draft;
  final VoidCallback onChanged;
  const _SkillsStep({required this.draft, required this.onChanged});

  @override
  State<_SkillsStep> createState() => _SkillsStepState();
}

class _SkillsStepState extends State<_SkillsStep> {
  final _skill = TextEditingController();
  final _language = TextEditingController();

  @override
  void dispose() {
    _skill.dispose();
    _language.dispose();
    super.dispose();
  }

  void _add(TextEditingController controller, List<String> into) {
    final value = controller.text.trim();
    if (value.isEmpty) return;
    if (!into.any((e) => e.toLowerCase() == value.toLowerCase()))
      into.add(value);
    controller.clear();
    widget.onChanged();
  }

  Widget _group(
      String label, TextEditingController controller, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _add(controller, items),
                decoration: const InputDecoration(
                    border: OutlineInputBorder(), isDense: true),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => _add(controller, items),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(context.l10n.cvaAdd),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final item in items)
              InputChip(
                label: Text(item),
                onDeleted: () {
                  items.remove(item);
                  widget.onChanged();
                },
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.cvaSkillsIntro,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4)),
        const SizedBox(height: 16),
        _group(l10n.cvaSkillsLabel, _skill, widget.draft.skills),
        const SizedBox(height: 24),
        _group(l10n.cvaLanguagesLabel, _language, widget.draft.languages),
      ],
    );
  }
}

class _Busy extends StatelessWidget {
  final String title;
  final String? note;
  const _Busy({required this.title, required this.note});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 24),
              Text(title,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center),
              if (note != null) ...[
                const SizedBox(height: 8),
                Text(note!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The writer's follow-up questions (at most three a round).
class _Questions extends StatefulWidget {
  final CvAssistantState state;
  const _Questions({required this.state});

  @override
  State<_Questions> createState() => _QuestionsState();
}

class _QuestionsState extends State<_Questions> {
  late final Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final q in widget.state.result!.questions) q: TextEditingController()
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<CvAssistantCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cvaQuestionsTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(l10n.cvaQuestionsIntro,
                      style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  for (final entry in _controllers.entries) ...[
                    Text(entry.key,
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    TextField(
                      controller: entry.value,
                      minLines: 2,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _decoration(l10n.cvaYourAnswer),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (widget.state.error != null)
                    Text(l10n.cvaBuildFailed,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: () => cubit.answer({
                      for (final e in _controllers.entries) e.key: e.value.text
                    }),
                    style:
                        FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                    child: Text(l10n.cvaSendAnswers),
                  ),
                  TextButton(
                    onPressed: () => cubit.answer({}, skip: true),
                    style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                    child: Text(l10n.cvaSkipQuestions),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The written CV, to read before saving it to the profile.
class _Ready extends StatelessWidget {
  final CvAssistantState state;
  const _Ready({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cv = state.result!.cv;
    final scheme = Theme.of(context).colorScheme;

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Text(text,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: scheme.primary)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cvaReadyTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  Text(l10n.cvaReadyIntro,
                      style: TextStyle(
                          color: scheme.onSurfaceVariant, height: 1.4)),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cv.name,
                              style: Theme.of(context).textTheme.titleLarge),
                          if (cv.title.isNotEmpty)
                            Text(cv.title,
                                style:
                                    TextStyle(color: scheme.onSurfaceVariant)),
                          if (cv.objective.isNotEmpty) ...[
                            heading(l10n.cvaSummary),
                            Text(cv.objective,
                                style: const TextStyle(height: 1.4)),
                          ],
                          if (cv.jobs.isNotEmpty) heading(l10n.cvaWorkHeading),
                          for (final job in cv.jobs) ...[
                            Text(job.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            if (job.company.isNotEmpty)
                              Text(job.company,
                                  style: TextStyle(
                                      color: scheme.onSurfaceVariant)),
                            if (job.description.isNotEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 4, bottom: 12),
                                child: Text(job.description,
                                    style: const TextStyle(height: 1.4)),
                              ),
                          ],
                          if (cv.education.isNotEmpty)
                            heading(l10n.cvaEducationHeading),
                          for (final line in cv.education)
                            Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(line)),
                          if (cv.skills.isNotEmpty)
                            heading(l10n.cvaSkillsLabel),
                          if (cv.skills.isNotEmpty) Text(cv.skills.join(' · ')),
                          if (cv.languages.isNotEmpty)
                            heading(l10n.cvaLanguagesLabel),
                          if (cv.languages.isNotEmpty)
                            Text(cv.languages.join(' · ')),
                        ],
                      ),
                    ),
                  ),
                  if (state.error != null) ...[
                    const SizedBox(height: 12),
                    Text(l10n.cvaSaveFailed,
                        style: TextStyle(color: scheme.error)),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: () => context.read<CvAssistantCubit>().save(),
                    style:
                        FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                    child: Text(l10n.cvaSaveToProfile),
                  ),
                  TextButton(
                    onPressed: () =>
                        context.read<CvAssistantCubit>().startOver(),
                    style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                    child: Text(l10n.cvaStartOver),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Saved extends StatelessWidget {
  final bool isDraft;
  const _Saved({required this.isDraft});

  void _toDashboard(BuildContext context) {
    // The profile now has content, but the signed-in user record is from sign-in; don't bounce
    // back to the start of onboarding.
    AppRouter.onboardingSkipped = true;
    context.goNamed(AppRouter.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                  isDraft
                      ? Icons.lock_clock_outlined
                      : Icons.check_circle_outline,
                  size: 64,
                  color: scheme.primary),
              const SizedBox(height: 20),
              Text(isDraft ? l10n.cvaSavedDraft : l10n.cvaSaved,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 28),
              if (isDraft) ...[
                FilledButton(
                  onPressed: () {
                    AppRouter.onboardingSkipped = true;
                    context.go(AppRouter.subscriptionPath);
                  },
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: Text(l10n.cvaChoosePlan),
                ),
                TextButton(
                  onPressed: () => _toDashboard(context),
                  style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: Text(l10n.cvaGoToDashboard),
                ),
              ] else
                FilledButton(
                  onPressed: () => _toDashboard(context),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: Text(l10n.cvaGoToDashboard),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
