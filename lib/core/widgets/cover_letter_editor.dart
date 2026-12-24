import '../l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart';

/// Makes the server's letter HTML survive [HtmlToDelta], which puts no line break after a `<p>`
/// (so "<p>address</p><p>Subject</p>" came out as "addressSubject"). Each paragraph becomes its
/// own block followed by a blank line, like the website's editor shows it; line breaks inside a
/// paragraph (the address block, the sign-off) stay line breaks.
String prepareCoverLetterHtml(String html) {
  return html
      // Newlines the model put between tags are not content
      .replaceAll(RegExp(r'>\s*\n\s*<'), '><')
      .replaceAll(RegExp(r'<p(\s[^>]*)?>', caseSensitive: false), '<div>')
      .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '</div><div><br></div>')
      .replaceAllMapped(RegExp(r'</(ul|ol)>', caseSensitive: false), (m) => '</${m[1]}><div><br></div>')
      // An empty paragraph is already a blank line; do not add a second one
      .replaceAll(RegExp(r'<div>\s*</div>', caseSensitive: false), '')
      .replaceAll(RegExp(r'<div>\s*<br\s*/?>\s*</div>(<div><br></div>)+', caseSensitive: false), '<div><br></div>')
      // ...and none at the very end
      .replaceAll(RegExp(r'(<div>\s*<br\s*/?>\s*</div>)+\s*$', caseSensitive: false), '');
}

/// Plain text as letter HTML: blank lines separate paragraphs, a single line break stays a line
/// break ("Sincerely,\nPeter").
String plainTextToLetterHtml(String text) {
  String esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
  return text
      .trim()
      .split(RegExp(r'\n\s*\n'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .map((p) => '<p>${p.split('\n').map((l) => esc(l.trim())).join('<br>')}</p>')
      .join();
}

/// Whether [text] is a whole letter (several paragraphs ending in a sign-off), not a sentence or two.
bool isWholeLetter(String text) {
  final paragraphs = text.trim().split(RegExp(r'\n\s*\n')).where((p) => p.trim().isNotEmpty).length;
  return paragraphs >= 3 && closingOffset('${text.trim()}\n') != null;
}

/// Where new content goes in a letter: the start of the closing remark just above the sign-off, or
/// of the sign-off itself; null when the letter has no sign-off. [plain] is the editor's text.
int? closingOffset(String plain) {
  final signOff = RegExp(
    r'^(yours (sincerely|faithfully|truly)|sincerely|kind regards|best regards|warm regards|regards|respectfully|'
    r'thank you|with thanks|wako( mtiifu| mwaminifu| kwa dhati)?|kwa heshima|asante)\b',
    caseSensitive: false,
  );
  final closingRemark = RegExp(
    r'(look forward|thank you for (your )?(time|consideration)|natumaini kusikia|nasubiri kusikia|nashukuru kwa muda)',
    caseSensitive: false,
  );

  // Line starts, from the bottom; a sign-off is near the end.
  final lines = <(int, String)>[];
  var start = 0;
  for (final line in plain.split('\n')) {
    lines.add((start, line.trim()));
    start += line.length + 1;
  }
  final content = lines.where((l) => l.$2.isNotEmpty).toList();
  final tail = content.length > 6 ? content.sublist(content.length - 6) : content;
  final signIndex = tail.lastIndexWhere((l) => signOff.hasMatch(l.$2));
  if (signIndex < 0) return null;
  // The closing remark right above it goes after the new content too.
  if (signIndex > 0 && closingRemark.hasMatch(tail[signIndex - 1].$2)) return tail[signIndex - 1].$1;
  // A remark sharing the sign-off's paragraph ("I look forward…. Sincerely,") stays with it.
  return tail[signIndex].$1;
}

/// A rich text editor widget for cover letters.
/// Reads and writes HTML, compatible with TipTap output from the web app.
class CoverLetterEditor extends StatefulWidget {
  /// Optional initial HTML content to pre-populate the editor.
  final String? initialHtml;

  /// Called whenever the content changes, with the current HTML string.
  final ValueChanged<String>? onChanged;

  const CoverLetterEditor({
    super.key,
    this.initialHtml,
    this.onChanged,
  });

  @override
  State<CoverLetterEditor> createState() => CoverLetterEditorState();
}

class CoverLetterEditorState extends State<CoverLetterEditor> {
  late QuillController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = _controllerFromHtml(widget.initialHtml);
    _controller.addListener(_onChanged);
  }

  QuillController _controllerFromHtml(String? html) {
    if (html != null && html.trim().isNotEmpty) {
      try {
        final delta = HtmlToDelta().convert(html);
        return QuillController(
          document: Document.fromDelta(delta),
          selection: const TextSelection.collapsed(offset: 0),
        );
      } catch (_) {
        // Fall back to empty controller if HTML parsing fails
      }
    }
    return QuillController.basic();
  }

  void _onChanged() {
    widget.onChanged?.call(getHtml());
  }

  /// Returns the current content as an HTML string.
  String getHtml() {
    try {
      final deltaJson = _controller.document.toDelta().toJson();
      final converter = QuillDeltaToHtmlConverter(
        List<Map<String, dynamic>>.from(deltaJson),
        ConverterOptions.forEmail(),
      );
      return converter.convert().trim();
    } catch (_) {
      return _controller.document.toPlainText().trim();
    }
  }

  /// Returns the current content as plain text (for display/validation).
  String getPlainText() => _controller.document.toPlainText().trim();

  /// Runs [change] with the editor read-only, so changing its content from code never opens the
  /// keyboard (an editable Quill editor asks for it on every change, and it covered the letter as
  /// it appeared). Read-only is applied on a rebuild, so it waits one frame first.
  Future<void> _withoutKeyboard(Future<void> Function() change) async {
    if (!mounted) return;
    _focusNode.unfocus();
    if (!_controller.readOnly) {
      setState(() => _controller.readOnly = true);
      await WidgetsBinding.instance.endOfFrame;
    }
    try {
      await change();
    } finally {
      if (mounted && !_isAnimating) {
        // The read-only editor can take focus while its content changes, and would open the keyboard
        // the moment it becomes editable again: drop the focus first.
        _focusNode.unfocus();
        await WidgetsBinding.instance.endOfFrame;
        if (mounted) {
          _focusNode.unfocus();
          setState(() => _controller.readOnly = false);
        }
      }
    }
  }

  /// Adds [text] as its own paragraph where a letter's new content belongs: before the closing
  /// remark ("I look forward to hearing from you") and the sign-off ("Sincerely, Peter"), or at the
  /// end when there is none. Edits the document in place: rebuilding the letter from HTML merged
  /// its paragraphs, and the added text landed under the signature.
  void insertParagraph(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    _withoutKeyboard(() async {
      final plain = _controller.document.toPlainText();
      final at = closingOffset(plain);
      if (at == null) {
        // No sign-off: after the last line.
        _controller.replaceText(plain.trimRight().length, 0, '\n\n$t', null);
      } else {
        _controller.replaceText(at, 0, '$t\n\n', null);
      }
      _onChanged();
    });
  }

  /// Replaces [before] with [after] where it is in the letter; when [before] is not there (empty,
  /// or the letter was edited since), adds [after] as a paragraph instead (see [insertParagraph]).
  void replaceOrInsert(String before, String after) {
    final b = before.trim();
    final plain = _controller.document.toPlainText();
    final at = b.isEmpty ? -1 : plain.indexOf(b);
    if (at < 0) {
      insertParagraph(after);
      return;
    }
    _withoutKeyboard(() async {
      _controller.replaceText(at, b.length, after.trim(), null);
      _onChanged();
    });
  }

  /// Replaces the editor content with the given HTML string.
  void setHtml(String html) {
    _isAnimating = false;
    _withoutKeyboard(() async => _putHtml(html));
  }

  void _putHtml(String html) {
    try {
      final delta = HtmlToDelta().convert(prepareCoverLetterHtml(html));
      _controller.document = Document.fromDelta(delta);
      _controller.moveCursorToEnd();
    } catch (_) {
      // If HTML parsing fails, fall back to treating as plain text
      _controller.clear();
      _controller.compose(
        Delta()..insert(html),
        const TextSelection.collapsed(offset: 0),
        ChangeSource.remote,
      );
    }
  }

  /// Animates the content as if being typed, then swaps to the full rich HTML.
  /// Mirrors the typing effect seen in the web TipTap editor.
  Future<void> animateSetHtml(String html) async {
    // Cancel any in-progress animation
    _isAnimating = false;
    // Yield so any running loop can observe the flag change
    await Future.delayed(const Duration(milliseconds: 20));
    if (!mounted) return;

    _isAnimating = true;
    final plainText = _htmlToPlainText(html);

    await _withoutKeyboard(() async {
      _controller.clear();
      await _bringIntoView();

      for (int i = 0; i < plainText.length; i++) {
        if (!_isAnimating || !mounted) return;
        _controller.replaceText(
          i, 0, plainText[i],
          TextSelection.collapsed(offset: i + 1),
        );
        await Future.delayed(const Duration(milliseconds: 8));
      }

      if (!_isAnimating || !mounted) return;

      // Animation done: swap plain text for the fully-formatted HTML
      _isAnimating = false;
      _putHtml(html);
    });
  }

  /// Scrolls the page so the editor (toolbar and text area) sits near the top of the screen.
  Future<void> _bringIntoView() async {
    if (!mounted) return;
    try {
      await Scrollable.ensureVisible(
        context,
        alignment: 0.03,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    } catch (_) {
      // Not inside a scrollable: nothing to scroll.
    }
  }

  /// Strips HTML tags to get the plain text for the typing animation.
  String _htmlToPlainText(String html) {
    try {
      final delta = HtmlToDelta().convert(prepareCoverLetterHtml(html));
      return Document.fromDelta(delta).toPlainText().trim();
    } catch (_) {
      return html
          .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
          .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
          .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
          .replaceAll(RegExp(r'<[^>]+>'), '')
          .replaceAll('&nbsp;', ' ')
          .replaceAll('&amp;', '&')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .trim();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Toolbar
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
            border: Border.all(color: theme.dividerColor),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: QuillSimpleToolbar(
            controller: _controller,
            config: const QuillSimpleToolbarConfig(
              toolbarIconAlignment: WrapAlignment.start,
              showBoldButton: true,
              showItalicButton: true,
              showUnderLineButton: false,
              showStrikeThrough: false,
              showListBullets: true,
              showListNumbers: true,
              showListCheck: false,
              showCodeBlock: false,
              showQuote: false,
              showInlineCode: false,
              showLink: false,
              showSearchButton: false,
              showSubscript: false,
              showSuperscript: false,
              showSmallButton: false,
              showHeaderStyle: false,
              showFontFamily: false,
              showFontSize: false,
              showAlignmentButtons: false,
              showBackgroundColorButton: false,
              showColorButton: false,
              showClearFormat: false,
              showDividers: false,
              showUndo: true,
              showRedo: false,
              showClipboardCut: false,
              showClipboardCopy: false,
              showClipboardPaste: false,
              showLeftAlignment: false,
              showCenterAlignment: false,
              showRightAlignment: false,
              showJustifyAlignment: false,
              showDirection: false,
              showIndent: false,
            ),
          ),
        ),
        // Editor body
        GestureDetector(
          onTap: () => _focusNode.requestFocus(),
          child: Container(
            constraints: const BoxConstraints(minHeight: 180),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: Theme.of(context).dividerColor),
                right: BorderSide(color: Theme.of(context).dividerColor),
                bottom: BorderSide(color: Theme.of(context).dividerColor),
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: QuillEditor(
              controller: _controller,
              focusNode: _focusNode,
              scrollController: ScrollController(),
              config: QuillEditorConfig(
                placeholder: context.l10n.coverLetterPlaceholder,
                padding: EdgeInsets.all(12),
                autoFocus: false,
                expands: false,
                scrollable: true,
                maxHeight: 320,
                minHeight: 180,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
