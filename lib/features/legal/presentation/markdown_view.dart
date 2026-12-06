import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/spacing.dart';

const _supportEmail = 'support@xocami.com';

final _inline = RegExp(
  r'\*\*(.+?)\*\*|\[([^\]]+)\]\(([^)]+)\)|' + RegExp.escape(_supportEmail),
);
final _heading = RegExp(r'^(#{1,3})\s+(.*)');
final _bullet = RegExp(r'^\s*[-*]\s+(.*)');
final _numbered = RegExp(r'^\s*(\d+)[.)]\s+(.*)');

/// The subset of Markdown the legal texts use (the same one the website
/// builds): headings 1-3, bullet and numbered lists, bold, links, paragraphs.
class MarkdownView extends StatefulWidget {
  const MarkdownView({super.key, required this.source, required this.onLink});

  final String source;
  final void Function(String href) onLink;

  @override
  State<MarkdownView> createState() => _MarkdownViewState();
}

class _MarkdownViewState extends State<MarkdownView> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  TapGestureRecognizer _tap(String href) {
    final r = TapGestureRecognizer()..onTap = () => widget.onLink(href);
    _recognizers.add(r);
    return r;
  }

  List<InlineSpan> _spans(String text, TextStyle base, Color link) {
    final spans = <InlineSpan>[];
    var at = 0;
    for (final m in _inline.allMatches(text)) {
      if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
      if (m.group(1) != null) {
        spans.add(
          TextSpan(
            text: m.group(1),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        );
      } else {
        final href = m.group(3) ?? 'mailto:$_supportEmail';
        spans.add(
          TextSpan(
            text: m.group(2) ?? _supportEmail,
            style: TextStyle(
              color: link,
              decoration: TextDecoration.underline,
              decorationColor: link,
            ),
            recognizer: _tap(href),
          ),
        );
      }
      at = m.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge!;
    final link = theme.colorScheme.primary;

    Widget block(String text, TextStyle style, {String? marker}) => Padding(
      padding: EdgeInsets.only(bottom: Space.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (marker != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: Space.sm),
              child: Text(marker, style: style),
            ),
          Expanded(
            child: Text.rich(
              TextSpan(children: _spans(text, style, link)),
              style: style,
            ),
          ),
        ],
      ),
    );

    final children = <Widget>[];
    for (final line in widget.source.split(RegExp(r'\r?\n'))) {
      if (line.trim().isEmpty) continue;
      RegExpMatch? m;
      if ((m = _heading.firstMatch(line)) != null) {
        final level = m!.group(1)!.length;
        final style = switch (level) {
          1 => theme.textTheme.headlineSmall!,
          2 => theme.textTheme.titleLarge!,
          _ => theme.textTheme.titleMedium!,
        };
        children.add(
          Semantics(
            header: true,
            child: Padding(
              padding: EdgeInsets.only(
                top: level == 1 ? 0 : Space.lg,
                bottom: Space.sm,
              ),
              child: Text.rich(
                TextSpan(children: _spans(m.group(2)!, style, link)),
                style: style,
              ),
            ),
          ),
        );
      } else if ((m = _bullet.firstMatch(line)) != null) {
        children.add(block(m!.group(1)!, body, marker: '•'));
      } else if ((m = _numbered.firstMatch(line)) != null) {
        children.add(block(m!.group(2)!, body, marker: '${m.group(1)}.'));
      } else {
        children.add(block(line, body));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
