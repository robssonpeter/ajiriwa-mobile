import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection_container.dart' as di;
import 'cv_locked_dialog.dart';
import '../../payments/presentation/upgrade_access.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/platform/screen_security.dart';
import '../../auth/domain/entities/user.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../data/cv_assistant_api.dart';
import '../domain/cv_draft.dart';
import 'cv_assistant_cubit.dart';
import '../../../core/widgets/app_loader.dart';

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

/// The steps of the form, in order.
enum _Step { details, story, work, study, skills, referees, language }

class _CvAssistantViewState extends State<_CvAssistantView> {
  late final CvDraft _draft;
  int _step = 0;
  String? _formError;

  /// After the CV is saved the person picks its design (template and colour) on another screen;
  /// the "saved" message comes once they are back.
  bool _designOpened = false;
  bool _designDone = false;

  /// Bumped when the profile's details arrive, so the first step redraws with them.
  int _prefillVersion = 0;

  static const _steps = _Step.values;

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
    _loadPrefill();
  }

  /// What the person already gave at sign-up (phone, address...) is not asked for again.
  Future<void> _loadPrefill() async {
    final prefill = await di.sl<CvAssistantApi>().prefill();
    if (!mounted || prefill == null) return;
    setState(() {
      prefill.fill(_draft);
      _prefillVersion++;
    });
  }

  _Step get _current => _steps[_step];

  void _next() {
    final l10n = context.l10n;
    if (_current == _Step.details && (_draft.firstName.trim().isEmpty || _draft.lastName.trim().isEmpty)) {
      setState(() => _formError = l10n.cvaNeedName);
      return;
    }
    setState(() {
      _formError = null;
      _step++;
    });
  }

  void _write() {
    final l10n = context.l10n;
    if (_draft.firstName.trim().isEmpty || _draft.lastName.trim().isEmpty) {
      setState(() => _formError = l10n.cvaNeedName);
      return;
    }
    if (!_draft.hasEnough) {
      setState(() => _formError = l10n.cvaNeedSomething);
      return;
    }
    if (_draft.cvLanguage.isEmpty) {
      setState(() => _formError = l10n.cvaNeedLanguage);
      return;
    }
    setState(() => _formError = null);
    context.read<CvAssistantCubit>().write(_draft);
  }

  String _label(_Step step) {
    final l10n = context.l10n;
    return switch (step) {
      _Step.details => l10n.cvaStepDetails,
      _Step.story => l10n.cvaStepAbout,
      _Step.work => l10n.cvaStepWork,
      _Step.study => l10n.cvaStepStudy,
      _Step.skills => l10n.cvaStepSkills,
      _Step.referees => l10n.cvaStepReferees,
      _Step.language => l10n.cvaStepLanguage,
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CvAssistantCubit, CvAssistantState>(
      listenWhen: (previous, current) => current.phase == CvAssistantPhase.saved && !_designOpened,
      listener: (context, state) async {
        _designOpened = true;
        await context.push(AppRouter.resumeDesignPath);
        if (mounted) setState(() => _designDone = true);
      },
      builder: (context, state) {
        return switch (state.phase) {
          CvAssistantPhase.filling => _form(context, state),
          CvAssistantPhase.writing => _Busy(title: context.l10n.cvaWriting, note: context.l10n.cvaWritingWait),
          CvAssistantPhase.questions => _Questions(state: state),
          CvAssistantPhase.ready => _Ready(state: state),
          CvAssistantPhase.saving => _Busy(title: context.l10n.cvaSaveToProfile, note: null),
          CvAssistantPhase.saved => _designDone
              ? _Saved(isDraft: state.isDraft)
              : _Busy(title: context.l10n.cvaSaveToProfile, note: null),
        };
      },
    );
  }

  Widget _stepBody() {
    void changed() => setState(() {});
    return switch (_current) {
      _Step.details => _AboutStep(key: ValueKey(_prefillVersion), draft: _draft),
      _Step.story => _StoryStep(draft: _draft),
      _Step.work => _WorkStep(draft: _draft, onChanged: changed),
      _Step.study => _StudyStep(draft: _draft, onChanged: changed),
      _Step.skills => _SkillsStep(draft: _draft, onChanged: changed),
      _Step.referees => _RefereesStep(draft: _draft, onChanged: changed),
      _Step.language => _LanguageStep(draft: _draft, onChanged: changed),
    };
  }

  Widget _form(BuildContext context, CvAssistantState state) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final failed = state.error != null;
    final last = _step == _steps.length - 1;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < _steps.length; i++) ...[
                          Expanded(
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: i <= _step ? scheme.primary : scheme.outlineVariant,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          if (i < _steps.length - 1) const SizedBox(width: 4),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_step + 1}/${_steps.length}  ·  ${_label(_current)}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    _stepBody(),
                    if (_formError != null || failed) ...[
                      const SizedBox(height: 12),
                      Text(_formError ?? l10n.cvaBuildFailed, style: TextStyle(color: scheme.error)),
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
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                          child: Text(l10n.cvaBack),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: last ? _write : _next,
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                        child: Text(last ? l10n.cvaWriteMyCv : l10n.cvaNext),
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
  const _AboutStep({super.key, required this.draft});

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
        field(l10n.cvaMiddleName, draft.middleName, (v) => draft.middleName = v),
        field(l10n.cvaLastName, draft.lastName, (v) => draft.lastName = v),
        field(l10n.cvaPhone, draft.phone, (v) => draft.phone = v,
            type: TextInputType.phone),
        field(l10n.cvaEmail, draft.email, (v) => draft.email = v,
            type: TextInputType.emailAddress, caps: TextCapitalization.none),
        field(l10n.cvaLocation, draft.address, (v) => draft.address = v),
        field(l10n.cvaJobTitle, draft.professionalTitle,
            (v) => draft.professionalTitle = v,
            hint: l10n.cvaJobTitleHint),
      ],
    );
  }
}

/// In their own words: who they are, what they are good at, where they want to go. Swahili or English.
class _StoryStep extends StatelessWidget {
  final CvDraft draft;
  const _StoryStep({required this.draft});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final ideas = [l10n.cvaStoryIdea1, l10n.cvaStoryIdea2, l10n.cvaStoryIdea3, l10n.cvaStoryIdea4, l10n.cvaStoryIdea5];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.cvaStoryTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(l10n.cvaStoryIntro, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.cvaStoryIdeasHeading, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final idea in ideas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: const EdgeInsets.only(top: 6, right: 10), child: Icon(Icons.circle, size: 5, color: scheme.primary)),
                      Expanded(child: Text(idea, style: const TextStyle(height: 1.35))),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: draft.aboutMe,
          onChanged: (v) => draft.aboutMe = v,
          minLines: 8,
          maxLines: 16,
          maxLength: 4000,
          textCapitalization: TextCapitalization.sentences,
          decoration: _decoration(l10n.cvaStoryLabel, hint: l10n.cvaStoryHint),
        ),
      ],
    );
  }
}

class _RefereesStep extends StatelessWidget {
  final CvDraft draft;
  final VoidCallback onChanged;
  const _RefereesStep({required this.draft, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.cvaRefIntro, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4)),
        const SizedBox(height: 16),
        for (final ref in draft.referees)
          _EntryCard(
            key: ObjectKey(ref),
            onRemove: () {
              draft.referees.remove(ref);
              onChanged();
            },
            children: [
              TextFormField(
                initialValue: ref.name,
                onChanged: (v) => ref.name = v,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(l10n.cvaRefName),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: ref.position,
                onChanged: (v) => ref.position = v,
                textCapitalization: TextCapitalization.sentences,
                decoration: _decoration(l10n.cvaRefPosition),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: ref.company,
                onChanged: (v) => ref.company = v,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(l10n.cvaRefCompany),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: ref.phone,
                onChanged: (v) => ref.phone = v,
                keyboardType: TextInputType.phone,
                decoration: _decoration(l10n.cvaRefPhone),
              ),
            ],
          ),
        OutlinedButton.icon(
          onPressed: () {
            draft.referees.add(RefereeEntry());
            onChanged();
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.cvaAddReferee),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ],
    );
  }
}

/// Which language the finished CV is written in, whatever language the person wrote in.
class _LanguageStep extends StatelessWidget {
  final CvDraft draft;
  final VoidCallback onChanged;
  const _LanguageStep({required this.draft, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    Widget choice(String code, String title, String description) {
      final selected = draft.cvLanguage == code;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: selected ? scheme.primaryContainer : scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onTap: () {
              draft.cvLanguage = code;
              onChanged();
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: selected ? scheme.primary : scheme.outline),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(description, style: TextStyle(color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.cvaLangTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(l10n.cvaLangIntro, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
        const SizedBox(height: 20),
        choice('sw', l10n.cvaLangSwahili, l10n.cvaLangSwahiliDesc),
        choice('en', l10n.cvaLangEnglish, l10n.cvaLangEnglishDesc),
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
                initialValue: edu.startYear,
                keyboardType: TextInputType.number,
                onChanged: (v) => edu.startYear = v,
                decoration: _decoration(l10n.cvaYearStarted),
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
              const AppLoader(),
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
class _Ready extends StatefulWidget {
  final CvAssistantState state;
  const _Ready({required this.state});

  @override
  State<_Ready> createState() => _ReadyState();
}

class _ReadyState extends State<_Ready> {
  CvAssistantState get state => widget.state;

  // The whole written CV is on this screen before it is saved (and so before anyone knows whether
  // it will be unlocked): no screenshots of it.
  @override
  void initState() {
    super.initState();
    ScreenSecurity.hold();
  }

  @override
  void dispose() {
    ScreenSecurity.release();
    super.dispose();
  }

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
                    child: Text(l10n.cvaSaveAndDesign),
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
              // A store build does not mention plans: the draft is simply saved
              Text(isDraft && cvUnlockRoute() != CvUnlockRoute.none ? l10n.cvaSavedDraft : l10n.cvaSaved,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 28),
              if (isDraft && cvUnlockRoute() != CvUnlockRoute.none) ...[
                FilledButton(
                  onPressed: () {
                    AppRouter.onboardingSkipped = true;
                    if (cvUnlockRoute() == CvUnlockRoute.plans) {
                      context.go(AppRouter.unlockCvPlansPath);
                    } else {
                      openWebUpgrade(context);
                    }
                  },
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: Text(cvUnlockRoute() == CvUnlockRoute.website ? l10n.upgradeOnWebsite : l10n.cvaChoosePlan),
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
