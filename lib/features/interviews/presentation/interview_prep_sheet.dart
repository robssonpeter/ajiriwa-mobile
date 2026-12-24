import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart' as di;
import '../../../core/l10n/locale_controller.dart';
import '../data/interviews_api.dart';
import '../domain/interview.dart';
import 'interviews_cubit.dart';
import '../../../core/widgets/app_loader.dart';

/// Shows (and if needed makes) preparation tips for an interview scheduled on Ajiriwa.
Future<void> showInterviewPrep(BuildContext context, Interview interview) {
  final cubit = context.read<InterviewsCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => InterviewPrepSheet(
      interview: interview,
      api: di.sl<InterviewsApi>(),
      onMade: (prep) => cubit.rememberPrep(interview, prep),
    ),
  );
}

class InterviewPrepSheet extends StatefulWidget {
  final Interview interview;
  final InterviewsApi api;
  final void Function(InterviewPrep prep)? onMade;

  const InterviewPrepSheet(
      {super.key, required this.interview, required this.api, this.onMade});

  @override
  State<InterviewPrepSheet> createState() => _InterviewPrepSheetState();
}

class _InterviewPrepSheetState extends State<InterviewPrepSheet> {
  InterviewPrep? _prep;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _prep = widget.interview.prep;
    if (_prep == null) _fetch();
  }

  Future<void> _fetch({bool refresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final prep = await widget.api.prep(widget.interview.id, refresh: refresh);
      if (!mounted) return;
      if (prep.isEmpty) throw Exception('empty');
      widget.onMade?.call(prep);
      setState(() {
        _prep = prep;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst(RegExp(r'^\w*Exception:\s*'), '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final prep = _prep;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(l10n.interviewPrepTitle,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('${widget.interview.jobTitle} · ${widget.interview.companyName}',
              style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  const AppLoader(),
                  const SizedBox(height: 16),
                  Text(l10n.interviewPrepMaking),
                ],
              ),
            )
          else if (_error != null)
            Column(
              children: [
                Text(_error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.error)),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _fetch, child: Text(l10n.retry)),
              ],
            )
          else if (prep != null) ...[
            _section(context, Icons.lightbulb_outline, l10n.interviewPrepTips,
                prep.tips),
            _section(context, Icons.help_outline, l10n.interviewPrepLikely,
                prep.likelyQuestions),
            _section(context, Icons.question_answer_outlined,
                l10n.interviewPrepAsk, prep.questionsToAsk),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _fetch(refresh: true),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.interviewPrepRefresh),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _section(
      BuildContext context, IconData icon, String title, List<String> lines) {
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon,
                  size: 20, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                      padding: EdgeInsets.only(top: 7, right: 10),
                      child: Icon(Icons.circle, size: 5)),
                  Expanded(
                      child: Text(line, style: const TextStyle(height: 1.4))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
