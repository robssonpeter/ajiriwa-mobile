import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import 'package:flutter/material.dart';
import '../../domain/utils/experience_order.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../core/navigation/app_router.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/entities.dart';
import '../bloc/bloc.dart';
import '../widgets/resume_edit_navigation_widget.dart';

/// Resume edit experience screen - for editing work experience
class ResumeEditExperienceScreen extends StatefulWidget {
  const ResumeEditExperienceScreen({Key? key}) : super(key: key);

  @override
  State<ResumeEditExperienceScreen> createState() => _ResumeEditExperienceScreenState();
}

class _ResumeEditExperienceScreenState extends State<ResumeEditExperienceScreen> {
  int? _candidateId;
  List<Experience> _experiences = [];
  Map<String, dynamic> _countries = {};
  List<Map<String, dynamic>> _industries = [];
  late ResumeBloc resumeBloc;

  @override
  void initState() {
    super.initState();
    resumeBloc = context.read<ResumeBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      resumeBloc.add(const GetResumeSection(section: 'experience'));
    });
  }

  Future<void> _fetchAiSuggestions(
    BuildContext context,
    TextEditingController jobTitleCtrl,
    TextEditingController companyCtrl,
    TextEditingController descCtrl,
    Function(bool) setLoading,
  ) async {
    if (_candidateId == null) return;

    setLoading(true);

    try {
      final apiClient = sl<ApiClient>();
      final response = await apiClient.post('/ai/experience/templates', data: {
        'candidate_id': _candidateId,
        'job_title': jobTitleCtrl.text,
        'company': companyCtrl.text,
        'responsibilities': descCtrl.text,
      });

      if (response != null && response is List) {
        _showAiSuggestionsDialog(context, response, descCtrl);
      } else if (response != null && response['error'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['error']), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aiFetchFailed('$e')), backgroundColor: Colors.red),
      );
    } finally {
      setLoading(false);
    }
  }

  void _showAiSuggestionsDialog(BuildContext context, List suggestions, TextEditingController descCtrl) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(ctx).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.aiExperienceSuggestions,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                context.l10n.chooseRefinedRole,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.separated(
                  itemCount: suggestions.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final template = suggestions[index]['template'] as String;
                    return InkWell(
                      onTap: () {
                        descCtrl.text = template;
                        Navigator.pop(ctx);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          template,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showExperienceSheet(BuildContext context, {Experience? existing}) {
    final formKey = GlobalKey<FormState>();
    final jobTitleCtrl = TextEditingController(text: existing?.jobTitle ?? '');
    final companyCtrl = TextEditingController(text: existing?.company ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String? selectedCountry = existing?.location?.toUpperCase();
    DateTime? startDate = existing?.startDate != null && existing!.startDate.isNotEmpty
        ? DateTime.tryParse(existing.startDate)
        : null;
    DateTime? endDate = existing?.endDate != null && existing!.endDate!.isNotEmpty
        ? DateTime.tryParse(existing.endDate!)
        : null;
    bool isCurrent = existing?.isCurrent ?? false;
    bool isSaving = false;
    bool isAiLoading = false;

    final primary = Theme.of(context).colorScheme.primary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false, // dragging would skip the unsaved-changes prompt
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: resumeBloc,
        child: BlocListener<ResumeBloc, ResumeState>(
          listener: (ctx2, state) {
            if (state is ExperienceAdded || state is ExperienceUpdated) {
              Navigator.of(ctx).pop();
            }
          },
          child: StatefulBuilder(
            builder: (ctx3, setSheetState) {
              return Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(ctx3).viewInsets.bottom),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(ctx3).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle
                      Container(
                        margin: const EdgeInsets.only(top: 12, bottom: 4),
                        width: 40, height: 4,
                        decoration: BoxDecoration(color: Theme.of(context).colorScheme.outlineVariant, borderRadius: BorderRadius.circular(2)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.work_outline, color: primary),
                                const SizedBox(width: 8),
                                Text(
                                  existing == null ? context.l10n.addWorkExperience : context.l10n.editWorkExperience,
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primary),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              onPressed: isAiLoading ? null : () => _fetchAiSuggestions(
                                ctx3,
                                jobTitleCtrl,
                                companyCtrl,
                                descCtrl,
                                (val) => setSheetState(() => isAiLoading = val),
                              ),
                              icon: isAiLoading 
                                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Icon(Icons.auto_awesome, size: 16),
                              label: Text(context.l10n.aiSuggestions, style: TextStyle(fontSize: 12)),
                              style: TextButton.styleFrom(foregroundColor: primary),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: GuardedForm(
                            formKey: formKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: jobTitleCtrl,
                                  decoration: InputDecoration(
                                    labelText: context.l10n.jobTitleLabel,
                                    prefixIcon: Icon(Icons.badge_outlined),
                                  ),
                                  validator: (v) => (v == null || v.isEmpty) ? context.l10n.required : null,
                                  textCapitalization: TextCapitalization.words,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: companyCtrl,
                                  decoration: InputDecoration(
                                    labelText: context.l10n.companyLabel,
                                    prefixIcon: Icon(Icons.business_outlined),
                                  ),
                                  validator: (v) => (v == null || v.isEmpty) ? context.l10n.required : null,
                                  textCapitalization: TextCapitalization.words,
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  value: _countries.isEmpty || selectedCountry == null
                                      ? null
                                      : (_countries.keys.any((k) => k.toUpperCase() == selectedCountry) ? selectedCountry : null),
                                  decoration: InputDecoration(
                                    labelText: context.l10n.country,
                                    prefixIcon: Icon(Icons.flag_outlined),
                                  ),
                                  isExpanded: true,
                                  items: _countries.entries.map((e) {
                                    final data = e.value as Map<String, dynamic>?;
                                    final name = data?['name'] as String? ?? e.key.toUpperCase();
                                    final emoji = data?['emoji'] as String?;
                                    return DropdownMenuItem<String>(
                                      value: e.key.toUpperCase(),
                                      child: Text(emoji != null ? '$emoji  $name' : name, overflow: TextOverflow.ellipsis),
                                    );
                                  }).toList(),
                                  onChanged: (v) => setSheetState(() => selectedCountry = v),
                                ),
                                const SizedBox(height: 12),
                                // Start Date
                                GestureDetector(
                                  onTap: () async {
                                    final d = await showDatePicker(
                                      context: ctx3,
                                      initialDate: startDate ?? DateTime.now(),
                                      firstDate: DateTime(1900),
                                      lastDate: DateTime.now(),
                                    );
                                    if (d != null) setSheetState(() => startDate = d);
                                  },
                                  child: AbsorbPointer(
                                    child: TextFormField(
                                      decoration: InputDecoration(
                                        labelText: context.l10n.startDateLabel,
                                        prefixIcon: Icon(Icons.calendar_today_outlined),
                                      ),
                                      controller: TextEditingController(
                                        text: startDate != null ? DateFormat('MMM yyyy').format(startDate!) : '',
                                      ),
                                      validator: (_) => startDate == null ? context.l10n.required : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SwitchListTile(
                                  title: Text(context.l10n.currentlyWorkHere, style: TextStyle(fontSize: 14)),
                                  value: isCurrent,
                                  activeColor: primary,
                                  contentPadding: EdgeInsets.zero,
                                  onChanged: (v) => setSheetState(() {
                                    isCurrent = v;
                                    if (isCurrent) endDate = null;
                                  }),
                                ),
                                if (!isCurrent) ...[
                                  GestureDetector(
                                    onTap: () async {
                                      final d = await showDatePicker(
                                        context: ctx3,
                                        initialDate: endDate ?? DateTime.now(),
                                        firstDate: startDate ?? DateTime(1900),
                                        lastDate: DateTime.now(),
                                      );
                                      if (d != null) setSheetState(() => endDate = d);
                                    },
                                    child: AbsorbPointer(
                                      child: TextFormField(
                                        decoration: InputDecoration(
                                          labelText: context.l10n.endDateLabel,
                                          prefixIcon: Icon(Icons.calendar_today_outlined),
                                        ),
                                        controller: TextEditingController(
                                          text: endDate != null ? DateFormat('MMM yyyy').format(endDate!) : '',
                                        ),
                                        validator: (_) => (!isCurrent && endDate == null) ? context.l10n.required : null,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                TextFormField(
                                  controller: descCtrl,
                                  decoration: InputDecoration(
                                    labelText: context.l10n.description,
                                    prefixIcon: Icon(Icons.notes_outlined),
                                    alignLabelWithHint: true,
                                  ),
                                  maxLines: 6,
                                  minLines: 3,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: isSaving
                                      ? null
                                      : () {
                                          if (formKey.currentState!.validate()) {
                                            setSheetState(() => isSaving = true);
                                            final exp = Experience(
                                              id: existing?.id,
                                              jobTitle: jobTitleCtrl.text,
                                              company: companyCtrl.text,
                                              startDate: startDate != null ? DateFormat('yyyy-MM-dd').format(startDate!) : '',
                                              endDate: endDate != null ? DateFormat('yyyy-MM-dd').format(endDate!) : null,
                                              isCurrent: isCurrent,
                                              description: descCtrl.text.isNotEmpty ? descCtrl.text : null,
                                              location: selectedCountry?.toLowerCase(),
                                            );
                                            if (existing == null) {
                                              resumeBloc.add(AddExperience(experience: exp, candidateId: _candidateId));
                                            } else {
                                              resumeBloc.add(UpdateExperience(experience: exp, candidateId: _candidateId));
                                            }
                                          }
                                        },
                                  icon: isSaving
                                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                      : const Icon(Icons.save_outlined),
                                  label: Text(isSaving ? 'Saving...' : context.l10n.saveExperience),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primary,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(double.infinity, 48),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Experience exp) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(context.l10n.deleteExperience),
        content: Text(context.l10n.removeExperienceConfirm(exp.jobTitle, exp.company)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              resumeBloc.add(DeleteExperience(experienceId: exp.id!, candidateId: _candidateId));
            },
            child: Text(context.l10n.delete, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(context.l10n.profileBuilder),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed(AppRouter.resumeEditCareer),
        ),
        actions: [
          ResumeEditNavigationWidget(currentScreen: AppRouter.resumeEditExperience),
        ],
      ),
      bottomNavigationBar: SafeArea(top: false, child: ResumeNavButtons(
                      prevRoute: AppRouter.resumeEditCareer,
                      nextRoute: AppRouter.resumeEditEducation,
                    )),
      body: BlocConsumer<ResumeBloc, ResumeState>(
        listener: (context, state) {
          if (state is ResumeSectionLoaded) {
            setState(() {
              _candidateId = state.response.data['candidate_id'] as int? ?? state.response.selectedCandidateId;
              _countries = state.response.countries ?? {};
              _industries = state.response.industries ?? [];
              final list = state.response.data['experience'] as List<dynamic>?;
              if (list != null) {
                _experiences = sortExperiencesNewestFirst(list.map((e) {
                  final m = e as Map<String, dynamic>;
                  return Experience(
                    id: m['id'] as int?,
                    jobTitle: m['title'] as String? ?? '',
                    company: m['company'] as String? ?? '',
                    startDate: m['start_date'] as String? ?? '',
                    endDate: m['end_date'] as String?,
                    isCurrent: (m['currently_working'] as int?) == 1,
                    description: m['description'] as String?,
                    location: m['country'] as String?,
                  );
                }).toList());
              } else {
                _experiences = [];
              }
            });
          } else if (state is ExperienceAdded) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Row(children: [Icon(Icons.check_circle, color: Colors.white, size: 18), SizedBox(width: 8), Text(context.l10n.experienceAdded)]),
              backgroundColor: primary, behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ));
            resumeBloc.add(const GetResumeSection(section: 'experience'));
          } else if (state is ExperienceUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Row(children: [Icon(Icons.check_circle, color: Colors.white, size: 18), SizedBox(width: 8), Text(context.l10n.experienceUpdated)]),
              backgroundColor: primary, behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ));
            resumeBloc.add(const GetResumeSection(section: 'experience'));
          } else if (state is ExperienceDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Row(children: [Icon(Icons.check_circle, color: Colors.white, size: 18), SizedBox(width: 8), Text(context.l10n.experienceRemoved)]),
              backgroundColor: primary, behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ));
            resumeBloc.add(const GetResumeSection(section: 'experience'));
          } else if (state is ResumeError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message), backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ));
          }
        },
        builder: (context, state) {
          if (state is ResumeLoading && _experiences.isEmpty) {
            return const ResumeEditSkeleton();
          }

          return Column(
            children: [
              ResumeSectionProgressBar(currentScreen: AppRouter.resumeEditExperience),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 100),
                  children: [
                    ResumeSectionHeader(
                      title: context.l10n.workExperience,
                      icon: Icons.work_outline,
                      subtitle: context.l10n.workExperienceSub,
                    ),

                    if (_experiences.isEmpty)
                      ResumeSectionCard(
                        child: Column(
                          children: [
                            Icon(Icons.work_off_outlined, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            const SizedBox(height: 12),
                            Text(context.l10n.noExperienceTitle,
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 4),
                            Text(context.l10n.noExperienceHint,
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12), textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => _showExperienceSheet(context),
                              icon: const Icon(Icons.add),
                              label: Text(context.l10n.addExperience),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primary,
                                side: BorderSide(color: primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._experiences.map((exp) {
                        final countryCode = exp.location?.toLowerCase();
                        String countryName = '';
                        if (countryCode != null && _countries.containsKey(countryCode)) {
                          final d = _countries[countryCode] as Map<String, dynamic>?;
                          countryName = d?['name'] as String? ?? countryCode;
                        }
                        String startStr = '';
                        String endStr = '';
                        try {
                          if (exp.startDate.isNotEmpty) startStr = DateFormat('MMM yyyy').format(DateTime.parse(exp.startDate));
                          endStr = exp.isCurrent ? context.l10n.present : (exp.endDate != null && exp.endDate!.isNotEmpty ? DateFormat('MMM yyyy').format(DateTime.parse(exp.endDate!)) : '');
                        } catch (_) {}

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40, height: 40,
                                      decoration: BoxDecoration(color: primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                      child: Icon(Icons.work_outline, color: primary, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(exp.jobTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                          Text(exp.company, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (v) {
                                        if (v == 'edit') _showExperienceSheet(context, existing: exp);
                                        if (v == 'delete') _confirmDelete(context, exp);
                                      },
                                      itemBuilder: (_) => [
                                        PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 16), SizedBox(width: 8), Text(context.l10n.edit)])),
                                        PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 16, color: Colors.red), SizedBox(width: 8), Text(context.l10n.delete, style: TextStyle(color: Colors.red))])),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.calendar_today_outlined, size: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                    const SizedBox(width: 4),
                                    Text('$startStr – $endStr', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                                    if (countryName.isNotEmpty) ...[
                                      const SizedBox(width: 12),
                                      Icon(Icons.location_on_outlined, size: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                      const SizedBox(width: 4),
                                      Text(countryName, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                                    ],
                                  ],
                                ),
                                if (exp.isCurrent)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                                      child: Text(context.l10n.current, style: TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),

                    if (_experiences.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: OutlinedButton.icon(
                          onPressed: () => _showExperienceSheet(context),
                          icon: const Icon(Icons.add),
                          label: Text(context.l10n.addExperience),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
