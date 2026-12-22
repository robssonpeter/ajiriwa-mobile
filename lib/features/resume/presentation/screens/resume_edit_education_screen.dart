import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/navigation/app_router.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/entities.dart';
import '../bloc/bloc.dart';
import '../widgets/resume_edit_navigation_widget.dart';

/// Resume edit education screen
class ResumeEditEducationScreen extends StatefulWidget {
  const ResumeEditEducationScreen({Key? key}) : super(key: key);

  @override
  State<ResumeEditEducationScreen> createState() => _ResumeEditEducationScreenState();
}

class _ResumeEditEducationScreenState extends State<ResumeEditEducationScreen> {
  int? _candidateId;
  List<Education> _educations = [];
  Map<String, dynamic> _countries = {};
  List<dynamic> _educationLevels = [];
  late ResumeBloc resumeBloc;

  @override
  void initState() {
    super.initState();
    resumeBloc = context.read<ResumeBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      resumeBloc.add(const GetResumeSection(section: 'education'));
    });
  }

  Future<void> _fetchAiSuggestions(
    BuildContext context,
    TextEditingController institutionCtrl,
    TextEditingController degreeCtrl,
    TextEditingController fieldCtrl,
    TextEditingController achCtrl,
    Function(bool) setLoading,
  ) async {
    if (_candidateId == null) return;

    setLoading(true);

    try {
      final apiClient = sl<ApiClient>();
      final response = await apiClient.post('/ai/education/templates', data: {
        'candidate_id': _candidateId,
        'program': degreeCtrl.text,
        'institution': institutionCtrl.text,
        'field': fieldCtrl.text,
        'achievements': achCtrl.text,
      });

      if (response != null && response is List) {
        _showAiSuggestionsDialog(context, response, achCtrl);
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

  void _showAiSuggestionsDialog(BuildContext context, List suggestions, TextEditingController achCtrl) {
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
                    context.l10n.aiEducationSuggestions,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                context.l10n.chooseRefinedEducation,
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
                        achCtrl.text = template;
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

  void _showEducationSheet(BuildContext context, {Education? existing}) {
    final formKey = GlobalKey<FormState>();
    final institutionCtrl = TextEditingController(text: existing?.institution ?? '');
    final degreeCtrl = TextEditingController(text: existing?.degree ?? '');
    final fieldCtrl = TextEditingController(text: existing?.fieldOfStudy ?? '');
    final achCtrl = TextEditingController(text: existing?.achievements ?? '');
    int? startYear = existing?.startDate;
    int? endYear = existing?.endDate != null ? int.tryParse(existing!.endDate!) : null;
    bool isCurrent = existing?.isCurrent ?? false;
    int? selectedLevelId = existing?.educationLevelId;
    bool isSaving = false;
    bool isAiLoading = false;

    final primary = Theme.of(context).colorScheme.primary;
    final currentYear = DateTime.now().year;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false, // dragging would skip the unsaved-changes prompt
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: resumeBloc,
        child: BlocListener<ResumeBloc, ResumeState>(
          listener: (_, state) {
            if (state is EducationAdded || state is EducationUpdated) Navigator.of(ctx).pop();
          },
          child: StatefulBuilder(
            builder: (ctx3, setSheetState) => Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx3).viewInsets.bottom),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(ctx3).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                              Icon(Icons.school_outlined, color: primary),
                              const SizedBox(width: 8),
                              Text(
                                existing == null ? context.l10n.addEducation : context.l10n.editEducation,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primary),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: isAiLoading ? null : () => _fetchAiSuggestions(
                              ctx3,
                              institutionCtrl,
                              degreeCtrl,
                              fieldCtrl,
                              achCtrl,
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
                                controller: institutionCtrl,
                                decoration: InputDecoration(
                                  labelText: context.l10n.institutionLabel,
                                  prefixIcon: Icon(Icons.account_balance_outlined),
                                ),
                                validator: (v) => (v == null || v.isEmpty) ? context.l10n.required : null,
                                textCapitalization: TextCapitalization.words,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: degreeCtrl,
                                decoration: InputDecoration(
                                  labelText: context.l10n.degreeLabel,
                                  prefixIcon: Icon(Icons.workspace_premium_outlined),
                                ),
                                validator: (v) => (v == null || v.isEmpty) ? context.l10n.required : null,
                                textCapitalization: TextCapitalization.words,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: fieldCtrl,
                                decoration: InputDecoration(
                                  labelText: context.l10n.fieldOfStudy,
                                  prefixIcon: Icon(Icons.book_outlined),
                                ),
                                textCapitalization: TextCapitalization.words,
                              ),
                              const SizedBox(height: 12),
                              if (_educationLevels.isNotEmpty)
                                DropdownButtonFormField<int>(
                                  value: selectedLevelId,
                                  decoration: InputDecoration(
                                    labelText: context.l10n.educationLevel,
                                    prefixIcon: Icon(Icons.bar_chart_outlined),
                                  ),
                                  isExpanded: true,
                                  items: _educationLevels.map((level) {
                                    final l = level as Map<String, dynamic>;
                                    return DropdownMenuItem<int>(
                                      value: l['id'] as int?,
                                      child: Text(l['name'] as String? ?? ''),
                                    );
                                  }).toList(),
                                  onChanged: (v) => setSheetState(() => selectedLevelId = v),
                                ),
                              if (_educationLevels.isNotEmpty) const SizedBox(height: 12),
                              // Start Year
                              TextFormField(
                                initialValue: startYear?.toString() ?? '',
                                decoration: InputDecoration(
                                  labelText: context.l10n.startYearLabel,
                                  prefixIcon: Icon(Icons.calendar_today_outlined),
                                  hintText: 'e.g. 2018',
                                ),
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.isEmpty) return context.l10n.required;
                                  final y = int.tryParse(v);
                                  if (y == null || y < 1900 || y > currentYear) return context.l10n.enterValidYear;
                                  return null;
                                },
                                onChanged: (v) => startYear = int.tryParse(v),
                              ),
                              const SizedBox(height: 8),
                              SwitchListTile(
                                title: Text(context.l10n.currentlyStudying, style: TextStyle(fontSize: 14)),
                                value: isCurrent,
                                activeColor: primary,
                                contentPadding: EdgeInsets.zero,
                                onChanged: (v) => setSheetState(() {
                                  isCurrent = v;
                                  if (isCurrent) endYear = null;
                                }),
                              ),
                              if (!isCurrent) ...[
                                TextFormField(
                                  initialValue: endYear?.toString() ?? '',
                                  decoration: InputDecoration(
                                    labelText: context.l10n.endYearLabel,
                                    prefixIcon: Icon(Icons.calendar_today_outlined),
                                    hintText: 'e.g. 2022',
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (!isCurrent) {
                                      if (v == null || v.isEmpty) return context.l10n.required;
                                      final y = int.tryParse(v);
                                      if (y == null || y < 1900 || y > currentYear + 10) return context.l10n.enterValidYear;
                                      if (startYear != null && y < startYear!) return context.l10n.mustBeAfterStart;
                                    }
                                    return null;
                                  },
                                  onChanged: (v) => endYear = int.tryParse(v),
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextFormField(
                                controller: achCtrl,
                                decoration: InputDecoration(
                                  labelText: context.l10n.achievementsDescription,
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
                                          final edu = Education(
                                            id: existing?.id,
                                            institution: institutionCtrl.text,
                                            degree: degreeCtrl.text,
                                            fieldOfStudy: fieldCtrl.text.isNotEmpty ? fieldCtrl.text : null,
                                            achievements: achCtrl.text.isNotEmpty ? achCtrl.text : null,
                                            startDate: startYear ?? 0,
                                            endDate: isCurrent ? null : endYear?.toString(),
                                            isCurrent: isCurrent,
                                            educationLevelId: selectedLevelId,
                                          );
                                          if (existing == null) {
                                            resumeBloc.add(AddEducation(education: edu, candidateId: _candidateId));
                                          } else {
                                            resumeBloc.add(UpdateEducation(education: edu, candidateId: _candidateId));
                                          }
                                        }
                                      },
                                icon: isSaving
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                    : const Icon(Icons.save_outlined),
                                label: Text(isSaving ? 'Saving...' : context.l10n.saveEducation),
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
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Education edu) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(context.l10n.deleteEducation),
        content: Text(context.l10n.removeEducationConfirm(edu.degree, edu.institution)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              resumeBloc.add(DeleteEducation(educationId: edu.id!, candidateId: _candidateId));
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
          onPressed: () => context.goNamed(AppRouter.resumeEditExperience),
        ),
        actions: [ResumeEditNavigationWidget(currentScreen: AppRouter.resumeEditEducation)],
      ),
      bottomNavigationBar: SafeArea(top: false, child: ResumeNavButtons(
                      prevRoute: AppRouter.resumeEditExperience,
                      nextRoute: AppRouter.resumeEditSkills,
                    )),
      body: BlocConsumer<ResumeBloc, ResumeState>(
        listener: (context, state) {
          if (state is ResumeSectionLoaded) {
            setState(() {
              _candidateId = state.response.data['candidate_id'] as int? ?? state.response.selectedCandidateId;
              _countries = state.response.countries ?? {};
              _educationLevels = state.response.data['education_levels'] as List<dynamic>? ?? [];
              final list = state.response.data['education'] as List<dynamic>?;
              if (list != null) {
                _educations = list.map((e) {
                  final m = e as Map<String, dynamic>;
                  return Education(
                    id: m['id'] as int?,
                    institution: m['institute'] as String? ?? '',
                    degree: m['degree_title'] as String? ?? '',
                    fieldOfStudy: m['field_of_study'] as String?,
                    startDate: m['start_year'] as int? ?? 0,
                    endDate: m['end_year']?.toString(),
                    isCurrent: (m['currently_studying'] as int?) == 1,
                    educationLevelId: m['education_level_id'] as int?,
                  );
                }).toList();
              } else {
                _educations = [];
              }
            });
          } else if (state is EducationAdded) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Row(children: [Icon(Icons.check_circle, color: Colors.white, size: 18), SizedBox(width: 8), Text(context.l10n.educationAdded)]),
              backgroundColor: primary, behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ));
            resumeBloc.add(const GetResumeSection(section: 'education'));
          } else if (state is EducationUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Row(children: [Icon(Icons.check_circle, color: Colors.white, size: 18), SizedBox(width: 8), Text(context.l10n.educationUpdated)]),
              backgroundColor: primary, behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ));
            resumeBloc.add(const GetResumeSection(section: 'education'));
          } else if (state is EducationDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Row(children: [Icon(Icons.check_circle, color: Colors.white, size: 18), SizedBox(width: 8), Text(context.l10n.educationRemoved)]),
              backgroundColor: primary, behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ));
            resumeBloc.add(const GetResumeSection(section: 'education'));
          } else if (state is ResumeError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message), backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ));
          }
        },
        builder: (context, state) {
          if (state is ResumeLoading && _educations.isEmpty) {
            return const ResumeEditSkeleton();
          }

          return Column(
            children: [
              ResumeSectionProgressBar(currentScreen: AppRouter.resumeEditEducation),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 100),
                  children: [
                    ResumeSectionHeader(
                      title: context.l10n.sectionEducation,
                      icon: Icons.school_outlined,
                      subtitle: context.l10n.educationSub,
                    ),

                    if (_educations.isEmpty)
                      ResumeSectionCard(
                        child: Column(
                          children: [
                            Icon(Icons.school_outlined, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            const SizedBox(height: 12),
                            Text(context.l10n.noEducationTitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 4),
                            Text(context.l10n.noEducationHint,
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12), textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => _showEducationSheet(context),
                              icon: const Icon(Icons.add),
                              label: Text(context.l10n.addEducation),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primary, side: BorderSide(color: primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._educations.map((edu) {
                        final endStr = edu.isCurrent ? context.l10n.present : (edu.endDate ?? '');
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 44, height: 44,
                                  decoration: BoxDecoration(color: primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                                  child: Icon(Icons.school_outlined, color: primary, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(edu.degree, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                      Text(edu.institution, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
                                      if (edu.fieldOfStudy != null && edu.fieldOfStudy!.isNotEmpty)
                                        Text(edu.fieldOfStudy!, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today_outlined, size: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                          const SizedBox(width: 4),
                                          Text(endStr.isEmpty ? '${edu.startDate}' : '${edu.startDate} – $endStr', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (v) {
                                    if (v == 'edit') _showEducationSheet(context, existing: edu);
                                    if (v == 'delete') _confirmDelete(context, edu);
                                  },
                                  itemBuilder: (_) => [
                                    PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 16), SizedBox(width: 8), Text(context.l10n.edit)])),
                                    PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 16, color: Colors.red), SizedBox(width: 8), Text(context.l10n.delete, style: TextStyle(color: Colors.red))])),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),

                    if (_educations.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: OutlinedButton.icon(
                          onPressed: () => _showEducationSheet(context),
                          icon: const Icon(Icons.add),
                          label: Text(context.l10n.addEducation),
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
