// Tiny Markdown reader for chat answers: headings, bullets, numbered lines,
// **bold** and *italic*. Tolerates the stray asterisks AI models produce.

class MarkdownSpan {
  final String text;
  final bool bold;
  final bool italic;

  const MarkdownSpan(this.text, {this.bold = false, this.italic = false});
}

enum MarkdownKind { paragraph, heading, bullet, numbered, blank }

class MarkdownLine {
  final MarkdownKind kind;
  final int indent; // 0, 1, 2...
  final String marker; // "1." for numbered lines
  final List<MarkdownSpan> spans;

  const MarkdownLine(
    this.kind,
    this.spans, {
    this.indent = 0,
    this.marker = '',
  });
}

final _heading = RegExp(r'^\s{0,3}#{1,6}\s+(.*)$');
// "* text", "- text", and the broken "** text" some answers produce.
final _bullet = RegExp(r'^(\s*)(?:\*{1,2}|-|•)\s+(.*)$');
final _numbered = RegExp(r'^(\s*)(\d+[.)])\s+(.*)$');
final _inline = RegExp(r'\*\*(.+?)\*\*|(?<![*\w])\*([^*\n]+?)\*(?![*\w])');

List<MarkdownSpan> parseInline(String text) {
  final spans = <MarkdownSpan>[];
  var last = 0;

  void plain(String value) {
    // Whatever asterisks are left are formatting mistakes, not content.
    final clean = value.replaceAll('*', '');
    if (clean.isNotEmpty) spans.add(MarkdownSpan(clean));
  }

  for (final match in _inline.allMatches(text)) {
    plain(text.substring(last, match.start));
    final bold = match.group(1);
    final content = (bold ?? match.group(2)!).replaceAll('*', '');
    if (content.isNotEmpty) {
      spans.add(
        MarkdownSpan(content, bold: bold != null, italic: bold == null),
      );
    }
    last = match.end;
  }
  plain(text.substring(last));

  return spans;
}

List<MarkdownLine> parseMarkdown(String source) {
  final lines = <MarkdownLine>[];

  for (final raw in source.replaceAll('\r', '').split('\n')) {
    if (raw.trim().isEmpty) {
      if (lines.isNotEmpty && lines.last.kind != MarkdownKind.blank) {
        lines.add(const MarkdownLine(MarkdownKind.blank, []));
      }
      continue;
    }

    final heading = _heading.firstMatch(raw);
    final bullet = _bullet.firstMatch(raw);
    final numbered = _numbered.firstMatch(raw);

    if (heading != null) {
      final spans = parseInline(heading.group(1)!)
          .map((s) => MarkdownSpan(s.text, bold: true, italic: s.italic))
          .toList();
      lines.add(MarkdownLine(MarkdownKind.heading, spans));
    } else if (bullet != null) {
      lines.add(
        MarkdownLine(
          MarkdownKind.bullet,
          parseInline(bullet.group(2)!),
          indent: bullet.group(1)!.length >= 2 ? 1 : 0,
        ),
      );
    } else if (numbered != null) {
      lines.add(
        MarkdownLine(
          MarkdownKind.numbered,
          parseInline(numbered.group(3)!),
          marker: numbered.group(2)!,
        ),
      );
    } else {
      // A line indented under a bullet belongs to that bullet.
      final indented =
          raw.startsWith('  ') &&
          lines.isNotEmpty &&
          (lines.last.kind == MarkdownKind.bullet ||
              lines.last.kind == MarkdownKind.numbered);
      lines.add(
        MarkdownLine(
          MarkdownKind.paragraph,
          parseInline(raw.trim()),
          indent: indented ? 2 : 0,
        ),
      );
    }
  }

  while (lines.isNotEmpty && lines.last.kind == MarkdownKind.blank) {
    lines.removeLast();
  }
  return lines;
}
