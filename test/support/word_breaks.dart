import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Words that a laid-out text under [of] has split across two lines.
List<String> brokenWords(WidgetTester tester, Finder of) {
  final broken = <String>[];
  void visit(RenderObject node) {
    if (node is RenderParagraph) {
      final text = node.text.toPlainText();
      for (final word in RegExp('[A-Za-z]+').allMatches(text)) {
        final boxes = node.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        );
        if (boxes.map((b) => b.top).toSet().length > 1) broken.add(word[0]!);
      }
    }
    node.visitChildren(visit);
  }

  visit(tester.renderObject(of));
  return broken;
}
