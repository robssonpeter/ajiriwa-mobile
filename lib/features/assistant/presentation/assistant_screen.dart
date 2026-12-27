import 'ari_animation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/navigation/app_router.dart';
import '../../applications/presentation/screens/application_details_screen.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../../payments/presentation/upgrade_access.dart';
import '../data/assistant_api.dart';
import '../domain/assistant_models.dart';
import 'assistant_cubit.dart';
import 'assistant_navigation.dart';
import 'widgets/assistant_cards.dart';
import 'widgets/assistant_markdown.dart';
import '../../../core/widgets/app_loader.dart';
import '../../auth/domain/entities/user_display.dart';

/// The Ajiriwa assistant, full screen. Opened from the floating button on the main tabs (and
/// from a job), it knows which screen it came from; the conversation is kept until a new chat.
class AssistantScreen extends StatefulWidget {
  final AssistantScreenContext? screen;

  /// The job title when opened from a job, for its suggestions.
  final String? jobTitle;

  /// A question asked as soon as it opens (e.g. help with one fix from the application analysis).
  final String? firstMessage;

  /// Opened on one fix of the application analysis: when the text is agreed, Use this closes the
  /// chat and returns it (Navigator.pop with the text).
  final String? fixTitle;

  const AssistantScreen({super.key, this.screen, this.jobTitle, this.firstMessage, this.fixTitle});

  /// Opens the assistant about [location] (the app screen it is opened from).
  static void open(BuildContext context, {required String location, String? jobTitle, String? firstMessage}) {
    final screen = screenContextFor(location);
    context.push(
      AppRouter.assistantPath,
      extra: AssistantScreenArgs(
        jobTitle == null
            ? screen
            : AssistantScreenContext(
                path: screen.path, title: jobTitle, data: {...?screen.data, 'job_title': jobTitle}),
        jobTitle: jobTitle,
        firstMessage: firstMessage,
      ),
    );
  }

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

/// What [AppRouter] passes to the assistant route.
class AssistantScreenArgs {
  final AssistantScreenContext? screen;
  final String? jobTitle;
  final String? firstMessage;

  const AssistantScreenArgs(this.screen, {this.jobTitle, this.firstMessage});
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late final AssistantCubit _cubit = sl<AssistantCubit>();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthBloc>().state;
    _cubit.ensureOwner(auth is Authenticated ? auth.user.id : null);
    final first = widget.firstMessage;
    if (first != null && first.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _send(first));
    }
    // Coming back to a conversation: start at the latest message, not the first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    _input.clear();
    _stickToBottom = true;
    _cubit.send(text, screen: widget.screen);
    _scrollToEnd();
  }

  /// Keep the newest text in view while it arrives, unless the user scrolled up to read.
  bool _stickToBottom = true;

  bool _onScroll(ScrollNotification n) {
    // Only the user's own scrolling decides; the chat's own jumps end at the bottom anyway.
    if (n is ScrollEndNotification || (n is ScrollUpdateNotification && n.dragDetails != null)) {
      _stickToBottom = n.metrics.maxScrollExtent - n.metrics.pixels < 80;
    }
    return false;
  }

  void _scrollToEnd() {
    if (!_stickToBottom) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients || !_stickToBottom) return;
      final end = _scroll.position.maxScrollExtent;
      if (_cubit.state.busy) {
        // Text arrives in many small pieces: jump, so animations don't queue up behind it.
        _scroll.jumpTo(end);
      } else {
        _scroll.animateTo(end, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  void _openPlans() {
    final mode = sl<AppConfig>().paymentMode;
    if (mode == PaymentMode.web) {
      openWebUpgrade(context);
    } else if (mode == PaymentMode.hidden) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.notSwitchedOn)));
    } else {
      context.push(AppRouter.subscriptionPath);
    }
  }

  void _follow(AssistantLink link) {
    switch (destinationFor(link.route)) {
      case GoToTab(:final location):
        context.go(location);
      case PushScreen(:final location):
        context.push(location);
      case OpenPlans():
        _openPlans();
      case null:
        break;
    }
  }

  late final CardActions _actions = CardActions(
    openJob: (slug) => context.push(AppRouter.jobViewPath.replaceFirst(':slug', Uri.encodeComponent(slug))),
    openApplication: (id) => ApplicationDetailsScreen.open(Navigator.of(context), id),
    send: _send,
    openPlans: _openPlans,
    useText: widget.fixTitle == null ? null : (text) => Navigator.of(context).pop(text),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<AssistantCubit, AssistantState>(
        // Every change: new bubbles, text streaming in, cards, the status line and chips below.
        listener: (_, __) => _scrollToEnd(),
        builder: (context, state) {
          final last = state.entries.lastOrNull;
          final chips = (!state.busy && last != null && !last.fromUser)
              ? distinctChips([
                  ...last.options.map((o) => (o.label, o.value)),
                  ...last.followUp.map((f) => (f, f)),
                ])
              : const <(String, String)>[];

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.assistantTitle),
              actions: [
                if (state.entries.isNotEmpty)
                  IconButton(
                    tooltip: l10n.assistantNewChat,
                    onPressed: state.busy ? null : _cubit.reset,
                    icon: const Icon(Icons.add_comment_outlined),
                  ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: state.entries.isEmpty
                        ? _Welcome(jobTitle: widget.jobTitle, onPick: _send)
                        : NotificationListener<ScrollNotification>(
                            onNotification: _onScroll,
                            child: SelectionArea(
                              child: ListView.builder(
                                controller: _scroll,
                                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                                itemCount: state.entries.length,
                                itemBuilder: (context, i) => _Bubble(
                                  entry: state.entries[i],
                                  actions: _actions,
                                  onFollow: _follow,
                                  onRate: (helpful) => _cubit.rate(i, helpful),
                                  fixTitle: widget.fixTitle,
                                  onUseFixText:
                                      widget.fixTitle == null ? null : (text) => Navigator.of(context).pop(text),
                                ),
                              ),
                            ),
                          ),
                  ),
                  if (state.busy) _Status(label: toolStatusLabel(l10n, state.tool)),
                  if (state.error != null) _ErrorBar(error: state.error!, onRetry: _cubit.retry),
                  if (chips.isNotEmpty)
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        scrollDirection: Axis.horizontal,
                        itemCount: chips.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) => ActionChip(
                          label: Text(chips[i].$1),
                          onPressed: () => _send(chips[i].$2),
                        ),
                      ),
                    ),
                  _Composer(
                    controller: _input,
                    busy: state.busy,
                    onSend: () => _send(_input.text),
                    onStop: _cubit.stop,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  final String? jobTitle;
  final ValueChanged<String> onPick;

  const _Welcome({required this.jobTitle, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final auth = context.read<AuthBloc>().state;
    final name = auth is Authenticated ? auth.user.displayFirstName : '';
    final starters = jobTitle != null
        ? [l10n.assistantStartFit, l10n.assistantStartJobSummary, l10n.assistantStartCoverLetter]
        : [
            l10n.assistantStartFindJobs,
            l10n.assistantStartImproveCv,
            l10n.assistantStartApplications,
            l10n.assistantStartHowTo
          ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      children: [
        // Ari walks in, turns to you and waves, then waits.
        const Center(child: AriAnimation(mood: AriMood.walkIn, size: 170)),
        const SizedBox(height: 8),
        Text(
          name.isEmpty ? l10n.assistantGreetingNoName : l10n.assistantGreeting(name),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          jobTitle != null ? l10n.assistantIntroJob(jobTitle!) : l10n.assistantIntro,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        for (final s in starters)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onPressed: () => onPick(s),
              child: Text(s),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatEntry entry;
  final CardActions actions;
  final ValueChanged<AssistantLink> onFollow;
  final ValueChanged<bool> onRate;

  final String? fixTitle;
  final ValueChanged<String>? onUseFixText;

  const _Bubble({
    required this.entry,
    required this.actions,
    required this.onFollow,
    required this.onRate,
    this.fixTitle,
    this.onUseFixText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    if (entry.fromUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(top: 8, bottom: 4, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(18).copyWith(bottomRight: const Radius.circular(4)),
          ),
          child: Text(entry.text, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onPrimary)),
        ),
      );
    }

    final link = entry.link;
    final destination = link == null ? null : destinationFor(link.route);

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4, right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (entry.text.trim().isNotEmpty) AssistantMarkdown(entry.text),
          for (final card in entry.cards) AssistantCardView(card: card, actions: actions),
          // The text agreed for the analysis fix: one tap puts it into the application.
          if (entry.fixText != null && onUseFixText != null && !entry.streaming)
            Card(
              margin: const EdgeInsets.only(top: 8),
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.assistantFixReady(fixTitle ?? ''),
                        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
                    const SizedBox(height: 6),
                    Text(entry.fixText!,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () => onUseFixText!(entry.fixText!),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(l10n.fixUseThis),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (link != null && destination != null && !entry.streaming)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: FilledButton.tonalIcon(
                onPressed: () => onFollow(link),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(link.title == null ? l10n.assistantOpen : l10n.assistantOpenScreen(link.title!)),
              ),
            ),
          if (entry.eventId != null && !entry.streaming && entry.text.trim().isNotEmpty)
            Row(children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.assistantHelpful,
                onPressed: entry.helpful == null ? () => onRate(true) : null,
                icon: Icon(entry.helpful == true ? Icons.thumb_up : Icons.thumb_up_outlined, size: 18),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.assistantNotHelpful,
                onPressed: entry.helpful == null ? () => onRate(false) : null,
                icon: Icon(entry.helpful == false ? Icons.thumb_down : Icons.thumb_down_outlined, size: 18),
              ),
            ]),
        ],
      ),
    );
  }
}

class _Status extends StatelessWidget {
  final String label;

  const _Status({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
      child: Row(children: [
        // Ari thinking while the answer is being worked out, big enough to see what he's doing
        const AriAnimation(mood: AriMood.thinking, size: 104),
        const SizedBox(width: 4),
        Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
      ]),
    );
  }
}

class _ErrorBar extends StatelessWidget {
  final AssistantError error;
  final VoidCallback onRetry;

  const _ErrorBar({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final message = switch (error) {
      AssistantError.offline => l10n.noInternetCheck,
      AssistantError.busy => l10n.assistantErrorBusy,
      AssistantError.failed => l10n.assistantErrorFailed,
    };
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Expanded(child: Text(message, style: TextStyle(color: theme.colorScheme.onErrorContainer))),
        TextButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
      ]),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSend;
  final VoidCallback onStop;

  const _Composer({required this.controller, required this.busy, required this.onSend, required this.onStop});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: l10n.assistantInputHint,
                filled: true,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 6),
          busy
              ? IconButton.filledTonal(
                  tooltip: l10n.assistantStop, onPressed: onStop, icon: const Icon(Icons.stop_rounded))
              : ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, value, __) => IconButton.filled(
                    tooltip: l10n.assistantSend,
                    onPressed: value.text.trim().isEmpty ? null : onSend,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ),
        ],
      ),
    );
  }
}


/// Drops suggestions that say the same thing twice ("Write cover letter" and "Write a cover letter
/// for me" both showed): compared without small words, case or punctuation.
List<(String, String)> distinctChips(List<(String, String)> chips) {
  const small = {'a', 'an', 'the', 'my', 'me', 'for', 'to', 'of', 'please', 'kwa', 'yangu', 'wangu'};
  String key(String label) => label
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .split(' ')
      .where((w) => w.isNotEmpty && !small.contains(w))
      .join(' ');
  final seen = <String>[];
  final out = <(String, String)>[];
  for (final chip in chips) {
    final k = key(chip.$1);
    if (k.isEmpty || seen.contains(k)) continue;
    seen.add(k);
    out.add(chip);
  }
  return out;
}
