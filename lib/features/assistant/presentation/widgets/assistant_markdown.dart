import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// The little Markdown the assistant writes (paragraphs, bullet and numbered lists, headings,
/// **bold**, *italic*, `code` and links), as Flutter text.
class AssistantMarkdown extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const AssistantMarkdown(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyLarge!;
    final blocks = <Widget>[];
    for (final block in parseBlocks(text)) {
      final spans = inlineSpans(block.text, base, context);
      final rich = Text.rich(TextSpan(children: spans),
          style: block.heading ? base.copyWith(fontWeight: FontWeight.w700) : base);
      blocks.add(Padding(
        padding: EdgeInsets.only(top: blocks.isEmpty ? 0 : (block.marker != null ? 4 : 10)),
        child: block.marker == null
            ? rich
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 22, child: Text(block.marker!, style: base)),
                  Expanded(child: rich),
                ],
              ),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: blocks);
  }
}

/// A paragraph, heading or list item.
class MdBlock {
  final String text;

  /// "•" or "1." for list items.
  final String? marker;
  final bool heading;

  const MdBlock(this.text, {this.marker, this.heading = false});
}

List<MdBlock> parseBlocks(String text) {
  final blocks = <MdBlock>[];
  final paragraph = <String>[];
  void flush() {
    if (paragraph.isNotEmpty) {
      blocks.add(MdBlock(paragraph.join(' ')));
      paragraph.clear();
    }
  }

  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) {
      flush();
      continue;
    }
    final bullet = RegExp(r'^[-*•]\s+(.*)$').firstMatch(line);
    final numbered = RegExp(r'^(\d{1,2})[.)]\s+(.*)$').firstMatch(line);
    final heading = RegExp(r'^#{1,4}\s+(.*)$').firstMatch(line);
    if (bullet != null) {
      flush();
      blocks.add(MdBlock(bullet.group(1)!, marker: '•'));
    } else if (numbered != null) {
      flush();
      blocks.add(MdBlock(numbered.group(2)!, marker: '${numbered.group(1)}.'));
    } else if (heading != null) {
      flush();
      blocks.add(MdBlock(heading.group(1)!, heading: true));
    } else {
      paragraph.add(line);
    }
  }
  flush();
  return blocks;
}

// No _italics_: underscores appear in ordinary words the assistant quotes.
final _inline = RegExp(r'\*\*(.+?)\*\*|\[([^\]]+)\]\((https?://[^)\s]+)\)|`([^`]+)`|\*([^*\s][^*]*?)\*');

List<InlineSpan> inlineSpans(String text, TextStyle base, BuildContext context) {
  final spans = <InlineSpan>[];
  var at = 0;
  for (final m in _inline.allMatches(text)) {
    if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
    if (m.group(1) != null) {
      spans.add(TextSpan(text: m.group(1), style: const TextStyle(fontWeight: FontWeight.w700)));
    } else if (m.group(2) != null) {
      final url = m.group(3)!;
      final color = Theme.of(context).colorScheme.primary;
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: GestureDetector(
          onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
          child: Text(m.group(2)!,
              style: base.copyWith(color: color, decoration: TextDecoration.underline, decorationColor: color)),
        ),
      ));
    } else if (m.group(4) != null) {
      spans.add(TextSpan(text: m.group(4), style: const TextStyle(fontFamily: 'monospace')));
    } else {
      spans.add(TextSpan(text: m.group(5), style: const TextStyle(fontStyle: FontStyle.italic)));
    }
    at = m.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return spans;
}
