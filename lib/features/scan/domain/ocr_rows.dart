/// One recognised piece of text and where it sits on the image.
typedef OcrFragment = ({String text, double left, double top, double bottom});

/// Rebuilds visual rows, top to bottom. A recogniser reports columns as
/// separate blocks, which splits "Total" from its amount.
// shortcut: assumes a roughly level photo; deskew by the line angle if tilted
// receipts start pairing the wrong rows.
List<String> joinOcrRows(List<OcrFragment> fragments) {
  double middle(OcrFragment f) => (f.top + f.bottom) / 2;
  final sorted = [...fragments]..sort((a, b) => middle(a).compareTo(middle(b)));
  final rows = <List<OcrFragment>>[];
  for (final f in sorted) {
    final first = rows.isEmpty ? null : rows.last.first;
    final sameRow =
        first != null &&
        (middle(f) - middle(first)).abs() < (first.bottom - first.top) / 2;
    sameRow ? rows.last.add(f) : rows.add([f]);
  }
  return [
    for (final row in rows)
      (row..sort((a, b) => a.left.compareTo(b.left)))
          .map((f) => f.text)
          .join(' '),
  ];
}
