import 'package:material_ui/material_ui.dart';

import '../../services/simple_markdown.dart';

class MarkdownText extends StatelessWidget {
  final String data;

  const MarkdownText(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    final lines = parseMarkdown(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final line in lines) _buildLine(line)],
    );
  }

  Widget _buildLine(MarkdownLine line) {
    if (line.kind == MarkdownKind.blank) return const SizedBox(height: 8);

    final text = Text.rich(
      TextSpan(
        children: [
          for (final span in line.spans)
            TextSpan(
              text: span.text,
              style: TextStyle(
                fontWeight: span.bold ? FontWeight.bold : null,
                fontStyle: span.italic ? FontStyle.italic : null,
              ),
            ),
        ],
      ),
      style: const TextStyle(height: 1.4),
    );

    final marker = switch (line.kind) {
      MarkdownKind.bullet => line.indent > 0 ? '◦' : '•',
      MarkdownKind.numbered => line.marker,
      _ => null,
    };

    return Padding(
      padding: EdgeInsets.only(
        left: line.indent * 12.0,
        top: line.kind == MarkdownKind.heading ? 6 : 2,
        bottom: 2,
      ),
      child: marker == null
          ? text
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 22, child: Text(marker)),
                Expanded(child: text),
              ],
            ),
    );
  }
}
