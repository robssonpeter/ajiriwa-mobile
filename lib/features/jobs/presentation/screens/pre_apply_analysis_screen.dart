import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../payments/presentation/upgrade_access.dart';
import '../../domain/entities/pre_apply_analysis.dart';
import '../bloc/pre_apply_bloc.dart';
import '../bloc/pre_apply_event.dart';
import '../bloc/pre_apply_state.dart';

class PreApplyAnalysisScreen extends StatelessWidget {
  final String jobSlug;
  final String jobTitle;
  final String? coverLetter;
  final Map<String, dynamic>? screeningResponses;
  final int? cvOptimizationId;

  /// Run a fresh analysis even with an empty cover letter and no screening answers (the user
  /// tapped Analyze on the form). Without it, a screen opened with nothing to analyse only loads
  /// an earlier result.
  final bool runNow;

  const PreApplyAnalysisScreen({
    Key? key,
    required this.jobSlug,
    required this.jobTitle,
    this.coverLetter,
    this.screeningResponses,
    this.cvOptimizationId,
    this.runNow = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = sl<PreApplyBloc>();
        // If we have content to analyse, run fresh analysis; otherwise load existing
        if (runNow || coverLetter != null || screeningResponses != null) {
          bloc.add(RunAnalysisEvent(
            jobSlug: jobSlug,
            coverLetter: coverLetter,
            screeningResponses: screeningResponses,
            cvOptimizationId: cvOptimizationId,
          ));
        } else {
          bloc.add(LoadExistingAnalysisEvent(jobSlug));
        }
        return bloc;
      },
      child: _PreApplyAnalysisView(jobSlug: jobSlug, jobTitle: jobTitle),
    );
  }
}

class _PreApplyAnalysisView extends StatelessWidget {
  final String jobSlug;
  final String jobTitle;
  const _PreApplyAnalysisView({required this.jobSlug, required this.jobTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Analysis'),
        centerTitle: false,
      ),
      body: BlocBuilder<PreApplyBloc, PreApplyState>(
        builder: (context, state) {
          if (state is PreApplyLoading || state is PreApplyInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is PreApplyAnalyzing) {
            return const _AnalyzingView();
          }

          if (state is PreApplyNoExisting) {
            return _buildRunPrompt(context);
          }

          if (state is PreApplyError) {
            return _buildError(context, state);
          }

          if (state is PreApplyLoaded) {
            return _buildResults(context, state.analysis);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildRunPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.analytics_outlined, size: 72, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              'No analysis yet for this job',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Go to the apply form, fill in your cover letter and screening answers, then tap "Analyze My Application" to get AI-powered feedback.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => context.pop(),
              child: const Text('Back to Job'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, PreApplyError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              state.isSubscriptionRequired ? Icons.lock_outline : Icons.error_outline,
              size: 64,
              color: state.isSubscriptionRequired ? AppTheme.primaryColor : Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              state.isSubscriptionRequired
                  ? 'Subscription Required'
                  : 'Analysis Failed',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              state.isSubscriptionRequired
                  ? "Pre-application analysis isn't switched on for your account."
                  : state.message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            if (state.isSubscriptionRequired)
              UpgradeButton(inAppLabel: 'View Plans', onInApp: () => context.push('/subscription'))
            else
              ElevatedButton(
                onPressed: () => context.read<PreApplyBloc>().add(
                      RunAnalysisEvent(jobSlug: jobSlug),
                    ),
                child: const Text('Retry'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context, PreApplyAnalysis analysis) {
    final reasoning = analysis.shortlistReasoning.trim();
    final summary = analysis.screeningSummary.trim();
    final improvements = [...analysis.cons, ...analysis.improvementTips];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // One score, one sentence
          _ScoreCard(analysis: analysis),
          if (reasoning.isNotEmpty || (summary.isNotEmpty && summary != reasoning)) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(reasoning.isNotEmpty ? reasoning : summary, style: const TextStyle(height: 1.4)),
            ),
          ],
          const SizedBox(height: 16),

          // Strengths
          if (analysis.pros.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.thumb_up_outlined,
              title: 'Strengths',
              child: Column(
                children: analysis.pros.map((p) => _BulletPoint(p, color: Colors.green.shade700)).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // What to improve, each with a way to act on it
          if (improvements.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.build_circle_outlined,
              title: 'To improve',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...improvements.map((t) {
                    final isCoverLetter = t.toLowerCase().contains('cover letter');
                    return _BulletPoint(
                      t,
                      color: AppTheme.warningText,
                      actionLabel: isCoverLetter ? 'Write it for me' : null,
                      onAction: isCoverLetter ? () => Navigator.of(context).pop(PreApplyAction.writeCoverLetter) : null,
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Keywords
          if (analysis.matchedKeywords.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.check_circle_outline,
              title: 'Matched Keywords',
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: analysis.matchedKeywords.map((kw) => _KeywordChip(kw, matched: true)).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (analysis.missingKeywords.isNotEmpty) ...[
            _InfoCard(
              icon: Icons.highlight_off,
              title: 'Missing Keywords',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: analysis.missingKeywords.map((kw) => _KeywordChip(kw, matched: false)).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Only add skills you really have.',
                    style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => context.pushNamed(AppRouter.resumeEditSkills),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                    child: const Text('Add skills I have'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Improve my application'),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the analysis screen asks the apply form to do when it closes.
enum PreApplyAction { writeCoverLetter }

class _AnalyzingView extends StatelessWidget {
  const _AnalyzingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              'Analyzing your application...',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Our AI is reviewing your profile and application against the job requirements.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final PreApplyAnalysis analysis;
  const _ScoreCard({required this.analysis});

  @override
  Widget build(BuildContext context) {
    final color = analysis.scoreColor;
    final textColor = analysis.scoreTextColor;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: analysis.score / 100,
                    backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    strokeWidth: 8,
                  ),
                  Center(
                    child: Text(
                      '${analysis.score}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${analysis.score}/100',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    'Shortlist chance: ${analysis.shortlistLikelihood}',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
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

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  const _InfoCard({required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _BulletPoint(this.text, {required this.color, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: const TextStyle(fontSize: 14, height: 1.35)),
                if (actionLabel != null && onAction != null)
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 36), alignment: Alignment.centerLeft),
                    child: Text(actionLabel!),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeywordChip extends StatelessWidget {
  final String keyword;
  final bool matched;
  const _KeywordChip(this.keyword, {required this.matched});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(keyword, style: const TextStyle(fontSize: 12)),
      backgroundColor: matched ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
      side: BorderSide(
        color: matched ? Colors.green.shade300 : Colors.red.shade300,
      ),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}
