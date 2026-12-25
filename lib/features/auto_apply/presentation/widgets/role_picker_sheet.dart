import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../data/datasources/auto_apply_data_source.dart';

/// Picks the roles Auto-Apply looks for, as on the website: real job titles appear as you type,
/// and "Suggest roles from my CV" asks AI for ideas. Several can be picked; returns the new ones.
Future<List<String>?> showRolePicker(BuildContext context, {required List<String> existing}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _RolePickerSheet(existing: existing),
  );
}

class _RolePickerSheet extends StatefulWidget {
  final List<String> existing;

  const _RolePickerSheet({required this.existing});

  @override
  State<_RolePickerSheet> createState() => _RolePickerSheetState();
}

class _RolePickerSheetState extends State<_RolePickerSheet> {
  final _source = sl<AutoApplyDataSource>();
  final _input = TextEditingController();
  final List<String> _picked = [];
  List<String> _matches = const [];
  List<String> _suggested = const [];
  bool _suggesting = false;
  String? _suggestError;
  Timer? _debounce;
  int _query = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _input.dispose();
    super.dispose();
  }

  bool _has(String title) =>
      [...widget.existing, ..._picked].any((e) => e.toLowerCase() == title.trim().toLowerCase());

  void _onType(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q.length < 2) {
      setState(() => _matches = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final mine = ++_query;
      try {
        final found = await _source.jobTitles(q);
        if (mounted && mine == _query) setState(() => _matches = found);
      } catch (_) {
        if (mounted && mine == _query) setState(() => _matches = const []);
      }
    });
  }

  void _toggle(String title) {
    final t = title.trim();
    if (t.isEmpty) return;
    setState(() {
      final i = _picked.indexWhere((e) => e.toLowerCase() == t.toLowerCase());
      if (i >= 0) {
        _picked.removeAt(i);
      } else if (!_has(t)) {
        _picked.add(t);
      }
    });
  }

  void _addTyped(String title) {
    if (title.trim().isEmpty) return;
    if (!_has(title)) _toggle(title);
    _input.clear();
    setState(() => _matches = const []);
  }

  Future<void> _suggest() async {
    FocusScope.of(context).unfocus(); // the keyboard hid most of the suggestions
    setState(() {
      _suggesting = true;
      _suggestError = null;
    });
    try {
      final list = await _source.suggestTitles();
      if (!mounted) return;
      setState(() {
        _suggested = list;
        if (list.isEmpty) _suggestError = context.l10n.aaSuggestNone;
      });
    } catch (_) {
      if (mounted) setState(() => _suggestError = context.l10n.aaSuggestFailed);
    } finally {
      if (mounted) setState(() => _suggesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final typed = _input.text.trim();
    final showTyped = typed.isNotEmpty && !_matches.any((m) => m.toLowerCase() == typed.toLowerCase());

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(l10n.aaAddRoles, style: Theme.of(context).textTheme.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _input,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: l10n.aaRoleTypeHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
                onChanged: _onType,
                onSubmitted: _addTyped,
              ),
            ),
            if (_picked.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final t in _picked) InputChip(label: Text(t), selected: true, onDeleted: () => _toggle(t)),
                ]),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                children: [
                  if (showTyped)
                    ListTile(
                      leading: const Icon(Icons.add_rounded),
                      title: Text(l10n.aaAddTyped(typed)),
                      onTap: () => _addTyped(typed),
                    ),
                  for (final m in _matches)
                    ListTile(
                      leading: Icon(_has(m) ? Icons.check_circle_rounded : Icons.work_outline_rounded,
                          color: _has(m) ? scheme.primary : null),
                      title: Text(m),
                      onTap: () => _addTyped(m),
                    ),
                  if (typed.isEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: OutlinedButton.icon(
                        onPressed: _suggesting ? null : _suggest,
                        icon: _suggesting
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.auto_awesome),
                        label: Text(_suggesting ? l10n.aaSuggesting : l10n.aaSuggestFromCv),
                      ),
                    ),
                    if (_suggestError != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: Text(_suggestError!, style: TextStyle(color: scheme.error)),
                      ),
                    if (_suggested.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l10n.aaSuggestedForYou, style: TextStyle(color: scheme.onSurfaceVariant)),
                          const SizedBox(height: 6),
                          Wrap(spacing: 8, runSpacing: 4, children: [
                            for (final s in _suggested)
                              FilterChip(
                                label: Text(s),
                                selected: _picked.any((e) => e.toLowerCase() == s.toLowerCase()),
                                onSelected: widget.existing.any((e) => e.toLowerCase() == s.toLowerCase())
                                    ? null
                                    : (_) => _toggle(s),
                              ),
                          ]),
                        ]),
                      ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: ElevatedButton(
                  onPressed: () {
                    if (typed.isNotEmpty && !_has(typed) && _picked.isEmpty) _picked.add(typed);
                    Navigator.pop(context, List<String>.of(_picked));
                  },
                  child: Text(_picked.isEmpty ? l10n.done : l10n.aaAddCount(_picked.length)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
