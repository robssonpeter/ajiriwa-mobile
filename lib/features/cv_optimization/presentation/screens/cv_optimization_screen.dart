import '../../../../core/l10n/locale_controller.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import '../../../resume/presentation/screens/cv_pdf_preview_screen.dart';
import '../../data/optimized_cv_pdf.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/cv_optimization.dart';
import '../../../payments/presentation/unlock_feature.dart';
import '../bloc/cv_optimization_bloc.dart';
import '../bloc/cv_optimization_event.dart';
import '../bloc/cv_optimization_state.dart';
import 'subscription_screen.dart';

class CvOptimizationScreen extends StatefulWidget {
  final int? jobId;
  final String? jobTitle;
  final String? companyName;

  const CvOptimizationScreen({
    super.key,
    this.jobId,
    this.jobTitle,
    this.companyName,
  });

  @override
  State<CvOptimizationScreen> createState() => _CvOptimizationScreenState();
}

class _CvOptimizationScreenState extends State<CvOptimizationScreen> {
  final TextEditingController _refinementController = TextEditingController();
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _loadOptimizations();
  }

  void _loadOptimizations() {
    if (widget.jobId != null) {
      context.read<CvOptimizationBloc>().add(LoadOptimizationsForJob(widget.jobId!));
    } else {
      context.read<CvOptimizationBloc>().add(const LoadOptimizations());
    }
  }

  void _openPlans() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: context.read<CvOptimizationBloc>(),
        child: const SubscriptionScreen(),
      ),
    ));
  }

  /// The plan does not include optimizing a CV: offer a one-off purchase or the plans, and run
  /// the optimization the user asked for as soon as they have paid.
  /// Set once the server has said this account cannot optimize CVs, so the button can show a
  /// lock instead of looking like it will work.
  bool _lockedSeen = false;

  Future<void> _offerUnlock(CvOptimizationLocked locked) async {
    setState(() => _lockedSeen = true);
    final bloc = context.read<CvOptimizationBloc>();
    final unlocked = await offerFeatureUnlock(
      context,
      featureKey: 'allow_cv_optimizations',
      featureName: context.l10n.featureCvOptimization,
      jobId: locked.retry.jobId,
      onSeePlans: _openPlans,
    );
    if (unlocked) bloc.add(locked.retry);
  }

  /// While an optimization runs, the list refreshes quietly until it is done.
  void _syncPolling(List<CvOptimization> optimizations) {
    final running = optimizations.any((o) => o.isProcessing);
    if (running && _pollTimer == null) {
      _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!mounted || widget.jobId == null) return;
        context.read<CvOptimizationBloc>().add(LoadOptimizationsForJob(widget.jobId!, silent: true));
      });
    } else if (!running) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _refinementController.dispose();
    super.dispose();
  }

  int _candidateId() {
    final auth = context.read<AuthBloc>().state;
    if (auth is! Authenticated) return 0;
    final user = auth.user;
    return user.selectedCandidateId ?? user.candidates?.first['id'] as int? ?? 0;
  }

  void _optimize() {
    context.read<CvOptimizationBloc>().add(CreateOptimization(
          jobId: widget.jobId!,
          candidateId: _candidateId(),
          refinementInstruction: _refinementController.text.trim(),
        ));
    _refinementController.clear();
    FocusScope.of(context).unfocus();
  }

  void _view(CvOptimization opt) {
    final name = [opt.jobTitle ?? widget.jobTitle ?? 'job', 'v${opt.version}']
        .join(' ')
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CvPdfPreviewScreen(
        title: context.l10n.optimizedCvVersion(opt.version),
        saveFileName: 'CV-$name.pdf',
        loader: (_) => loadOptimizedCvPdf(opt.id),
        canLeaveApp: () async => true,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.cvoTitle),
            if (widget.jobTitle != null)
              Text(
                widget.jobTitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        ),
      ),
      body: BlocConsumer<CvOptimizationBloc, CvOptimizationState>(
        listener: (context, state) {
          if (state is CvOptimizationsLoaded) {
            _syncPolling(state.optimizations);
          } else if (state is CvOptimizationCreated) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.optimizationStarted)));
            _loadOptimizations();
          } else if (state is CvOptimizationDeleted) {
            _loadOptimizations();
          } else if (state is CvOptimizationLocked) {
            _offerUnlock(state);
          } else if (state is CvOptimizationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: theme.colorScheme.error),
            );
          }
        },
        builder: (context, state) {
          if (state is CvOptimizationLoading) return _buildSkeleton();

          final optimizations = switch (state) {
            CvOptimizationsLoaded s => s.optimizations,
            CvOptimizationActionLoading s => s.optimizations,
            CvOptimizationError s => s.optimizations,
            CvOptimizationLocked s => s.optimizations,
            _ => <CvOptimization>[],
          };
          final busy = state is CvOptimizationActionLoading || optimizations.any((o) => o.isProcessing);
          final newestCompleted = optimizations.where((o) => o.isCompleted).fold<CvOptimization?>(
              null, (best, o) => best == null || o.createdAt.isAfter(best.createdAt) ? o : best);

          return RefreshIndicator(
            onRefresh: () async => _loadOptimizations(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (widget.jobId != null) _buildIntro(context, busy, hasOptimized: optimizations.isNotEmpty),
                if (optimizations.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      widget.jobId != null ? l10n.cvEmptyForJob : l10n.cvEmptyGeneral,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
                    child: Text(l10n.cvoVersions, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  for (final opt in optimizations)
                    _OptimizationCard(
                      optimization: opt,
                      isNewest: identical(opt, newestCompleted),
                      canApply: widget.jobId != null,
                      onView: () => _view(opt),
                      onApply: () => Navigator.of(context).pop(true),
                      onDelete: () => _confirmDelete(context, opt.id),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// What optimizing does, an optional focus, and the button.
  Widget _buildIntro(BuildContext context, bool busy, {required bool hasOptimized}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(Icons.auto_fix_high_rounded, color: scheme.onPrimaryContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l10n.tailorHero,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer)),
              ),
            ]),
            const SizedBox(height: 8),
            Text(l10n.cvoIntro, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer)),
            const SizedBox(height: 16),
            TextField(
              controller: _refinementController,
              enabled: !busy,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.cvoRefineLabel,
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: busy ? null : _optimize,
              icon: busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(_lockedSeen ? Icons.lock_outline_rounded : Icons.auto_fix_high_rounded, size: 18),
              label: Text(hasOptimized ? l10n.cvoOptimizeAgain : l10n.optimizeMyCv),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deleteOptimization),
        content: Text(context.l10n.deleteOptimizationConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<CvOptimizationBloc>().add(DeleteOptimization(id));
            },
            child: Text(context.l10n.delete, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    final scheme = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: scheme.outlineVariant,
      highlightColor: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(height: 220, decoration: BoxDecoration(color: scheme.surface, borderRadius: BorderRadius.circular(16))),
            const SizedBox(height: 24),
            ...List.generate(
              2,
              (_) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                height: 110,
                decoration: BoxDecoration(color: scheme.surface, borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One optimized version: its state, and what can be done with it.
class _OptimizationCard extends StatelessWidget {
  final CvOptimization optimization;
  final bool isNewest;
  final bool canApply;
  final VoidCallback onView;
  final VoidCallback onApply;
  final VoidCallback onDelete;

  const _OptimizationCard({
    required this.optimization,
    required this.isNewest,
    required this.canApply,
    required this.onView,
    required this.onApply,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final opt = optimization;
    final date = MaterialLocalizations.of(context).formatMediumDate(opt.createdAt.toLocal());

    final (statusText, statusColor) = opt.isCompleted
        ? (l10n.statusCompleted, scheme.primary)
        : opt.isFailed
            ? (l10n.statusFailed, scheme.error)
            : (l10n.statusProcessing, scheme.tertiary);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(l10n.cvoVersion(opt.version),
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      if (isNewest) ...[
                        const SizedBox(width: 8),
                        _Chip(l10n.cvoNewest, scheme.primary),
                      ],
                    ]),
                    const SizedBox(height: 2),
                    Text(
                      [date, if (opt.refinementInstruction?.trim().isNotEmpty ?? false) '“${opt.refinementInstruction!.trim()}”']
                          .join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              _Chip(statusText, statusColor),
              PopupMenuButton<String>(
                onSelected: (_) => onDelete(),
                itemBuilder: (_) => [PopupMenuItem(value: 'delete', child: Text(l10n.delete))],
              ),
            ]),
            if (opt.isProcessing) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      // The server's own progress when it reports one, else an indeterminate bar.
                      child: LinearProgressIndicator(
                        minHeight: 6,
                        value: (opt.progressPercent ?? 0) > 0 ? opt.progressPercent!.clamp(0, 100) / 100 : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      (opt.progressPercent ?? 0) > 0 ? '${l10n.cvoWorking} ${opt.progressPercent}%' : l10n.cvoWorking,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
            if (opt.isFailed)
              Padding(
                padding: const EdgeInsets.only(top: 8, right: 12),
                child: Text(l10n.cvoFailed, style: theme.textTheme.bodySmall?.copyWith(color: scheme.error)),
              ),
            if (opt.isCompleted && opt.matchScore != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l10n.cvoMatchScore(opt.matchScore!.round()),
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600)),
              ),
            if (opt.isCompleted) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  FilledButton.tonalIcon(
                    onPressed: onView,
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: Text(l10n.cvoViewCv),
                  ),
                  if (canApply && isNewest)
                    FilledButton.icon(
                      onPressed: onApply,
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: Text(l10n.cvoApplyWithThis),
                    ),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;

  const _Chip(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
