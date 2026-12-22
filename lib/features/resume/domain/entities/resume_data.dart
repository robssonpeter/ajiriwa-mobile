import 'package:equatable/equatable.dart';

/// Resume data entity
class ResumeData extends Equatable {
  /// Template information
  final Map<String, dynamic> template;

  /// Candidate information
  final Map<String, dynamic> candidate;

  /// Resume sections
  final Map<String, dynamic> sections;

  /// Candidate options
  final List<Map<String, dynamic>> candidateOptions;

  /// Selected candidate ID
  final int selectedCandidateId;

  /// CV templates the user can choose from (name, slug, thumbnail, price, owned)
  final List<Map<String, dynamic>> templates;

  /// The template and colours the CV is shown with now ({template_slug, colors})
  final Map<String, dynamic> theme;

  /// Constructor
  const ResumeData({
    required this.template,
    required this.candidate,
    required this.sections,
    required this.candidateOptions,
    required this.selectedCandidateId,
    this.templates = const [],
    this.theme = const {},
  });

  @override
  List<Object?> get props => [
        template,
        candidate,
        sections,
        candidateOptions,
        selectedCandidateId,
        templates,
        theme,
      ];
}