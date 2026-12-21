import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/navigation/app_router.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/entities.dart';
import '../bloc/bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../widgets/resume_edit_navigation_widget.dart';

/// Resume edit career screen - for editing career objective / personal summary
class ResumeEditCareerScreen extends StatefulWidget {
  /// Constructor
  const ResumeEditCareerScreen({Key? key}) : super(key: key);

  @override
  State<ResumeEditCareerScreen> createState() => _ResumeEditCareerScreenState();
}

class _ResumeEditCareerScreenState extends State<ResumeEditCareerScreen> {
  final TextEditingController _objectiveController = TextEditingController();
  int? _candidateId;
  bool _isSaving = false;
  bool _isLoadingSuggestions = false;
  String _currentText = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResumeBloc>().add(const GetResumeSection(section: 'career'));
    });
  }

  @override
  void dispose() {
    _objectiveController.dispose();
    super.dispose();
  }

  void _save() async {
    setState(() => _isSaving = true);
    final text = _objectiveController.text;
    final career = Career(careerObjective: text);
    context
        .read<ResumeBloc>()
        .add(UpdateCareer(career: career, candidateId: _candidateId));
  }

  /// True while the text differs from what was last saved or loaded.
  bool get _dirty => _objectiveController.text.trim() != _currentText.trim();

  Future<bool> _confirmLeave() async =>
      !_dirty || await confirmDiscardChanges(context);

  Future<void> _goBack() async {
    if (!await _confirmLeave() || !mounted) return;
    context.goNamed(AppRouter.resumeEditPersonal);
  }

  Future<void> _fetchSuggestions() async {
    if (_candidateId == null) return;

    setState(() => _isLoadingSuggestions = true);

    try {
      final apiClient = sl<ApiClient>();
      final response =
          await apiClient.post('/ai/career-objective/templates', data: {
        'candidate_id': _candidateId,
      });

      if (response != null && response is List) {
        _showSuggestionsDialog(response);
      } else if (response != null && response['error'] != null) {
        _showError(response['error']);
      }
    } catch (e) {
      _showError('Failed to fetch suggestions: $e');
    } finally {
      setState(() => _isLoadingSuggestions = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuggestionsDialog(List suggestions) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Professional Suggestions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Text(
                'Tap the option you like. You can edit it afterwards.',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: suggestions.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final suggestion = suggestions[index];
                    final template = suggestion['template'] as String;
                    final questions = suggestion['questions'] as List?;
                    final needsAnswers =
                        questions != null && questions.isNotEmpty;

                    return Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          if (needsAnswers) {
                            _showQuestionsDialog(template, questions);
                          } else {
                            setState(
                                () => _objectiveController.text = template);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Option ${index + 1}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: Theme.of(context).colorScheme.secondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                template,
                                maxLines: 6,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    const TextStyle(fontSize: 14, height: 1.45),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    needsAnswers
                                        ? 'Personalise this'
                                        : 'Use this',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Theme.of(context).colorScheme.secondary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(Icons.arrow_forward,
                                      size: 18,
                                      color: Theme.of(context).colorScheme.secondary),
                                ],
                              ),
                            ],
                          ),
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

  void _showQuestionsDialog(String template, List questions) {
    final List<TextEditingController> controllers =
        questions.map((q) => TextEditingController()).toList();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Refine Suggestion'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                    'Provide a few more details to personalize this objective:'),
                const SizedBox(height: 16),
                ...List.generate(questions.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: controllers[index],
                      decoration: InputDecoration(
                        labelText: questions[index],
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final answers = controllers.map((c) => c.text).toList();
                Navigator.pop(context);
                _completeTemplate(template, answers);
              },
              child: const Text('Complete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _completeTemplate(String template, List<String> answers) async {
    setState(() => _isLoadingSuggestions = true);
    try {
      final apiClient = sl<ApiClient>();
      final response =
          await apiClient.post('/ai/career-objective/complete', data: {
        'candidate_id': _candidateId,
        'template': template,
        'answers': answers,
      });

      if (response != null && response['final_template'] != null) {
        setState(() => _objectiveController.text = response['final_template']);
      } else if (response != null && response['error'] != null) {
        _showError(response['error']);
      }
    } catch (e) {
      _showError('Failed to complete template: $e');
    } finally {
      setState(() => _isLoadingSuggestions = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Profile Builder'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _goBack,
          ),
          actions: [
            ResumeEditNavigationWidget(
              currentScreen: AppRouter.resumeEditCareer,
              beforeNavigate: _confirmLeave,
            ),
          ],
        ),
        body: BlocConsumer<ResumeBloc, ResumeState>(
          listener: (context, state) {
            setState(() => _isSaving = false);
            if (state is ResumeSectionLoaded) {
              setState(() {
                _candidateId = state.response.data['candidate_id'] as int? ??
                    state.response.selectedCandidateId;
              });
              // The API has no `career` block for this section: it returns the candidate
              // under `personal`, and the objective is that record's `career_objective`.
              final career =
                  state.response.data['career'] as Map<String, dynamic>?;
              final personal =
                  state.response.data['personal'] as Map<String, dynamic>?;
              final objective = career?['career_objective'] as String? ??
                  career?['objective'] as String? ??
                  personal?['career_objective'] as String? ??
                  '';
              setState(() => _currentText = objective);
              if (objective.isNotEmpty && _objectiveController.text.isEmpty) {
                setState(() => _objectiveController.text = objective);
              }
            } else if (state is CareerUpdated) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text('Career objective saved!'),
                    ],
                  ),
                  backgroundColor: primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  duration: const Duration(seconds: 2),
                ),
              );
              _currentText = _objectiveController.text;
              context.goNamed(AppRouter.resumeEditExperience);
            } else if (state is ResumeError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red.shade600,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is ResumeLoading && _currentText.isEmpty) {
              return const ResumeEditSkeleton();
            }

            return Column(
              children: [
                ResumeSectionProgressBar(
                    currentScreen: AppRouter.resumeEditCareer),
                Expanded(
                  child: ListView(
                    children: [
                      const ResumeSectionHeader(
                        title: 'Career Objective',
                        icon: Icons.flag_outlined,
                        subtitle: 'A brief summary of your professional goals',
                      ),
                      ResumeSectionCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Write a compelling summary that highlights your skills, experience, and career goals.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _isLoadingSuggestions
                                      ? null
                                      : _fetchSuggestions,
                                  icon: _isLoadingSuggestions
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))
                                      : const Icon(Icons.auto_awesome,
                                          size: 16),
                                  label: const Text('Get Suggestions',
                                      style: TextStyle(fontSize: 12)),
                                  style: TextButton.styleFrom(
                                      foregroundColor: primary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _objectiveController,
                              onChanged: (_) => setState(() {}),
                              maxLines: 10,
                              minLines: 8,
                              decoration: InputDecoration(
                                hintText:
                                    'Write your career objective or personal summary here...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: primary, width: 2),
                                ),
                                filled: true,
                                fillColor: Theme.of(context).colorScheme.surface,
                              ),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ElevatedButton.icon(
                          onPressed: _isSaving ? null : _save,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.save_outlined),
                          label:
                              Text(_isSaving ? 'Saving...' : 'Save & Continue'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      ResumeNavButtons(
                        prevRoute: AppRouter.resumeEditPersonal,
                        nextRoute: AppRouter.resumeEditExperience,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
