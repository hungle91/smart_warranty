import 'package:material_ui/material_ui.dart';

import '../../../app/theme/spacing.dart';

class SummaryTile extends StatelessWidget {
  const SummaryTile({super.key, required this.child, this.semanticsLabel});

  final Widget child;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.all(Space.md),
      child: Align(alignment: AlignmentDirectional.centerStart, child: child),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: semanticsLabel == null
          ? content
          : Semantics(
              label: semanticsLabel,
              excludeSemantics: true,
              child: content,
            ),
    );
  }
}
