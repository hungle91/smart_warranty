import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Draws an SVG from `assets/illustrations/` with its `{token}` placeholders
/// replaced by the current [ColorScheme], so it follows light and dark themes.
class OnboardingIllustration extends StatefulWidget {
  const OnboardingIllustration(this.asset, {super.key});

  final String asset;

  @override
  State<OnboardingIllustration> createState() => _OnboardingIllustrationState();
}

class _OnboardingIllustrationState extends State<OnboardingIllustration> {
  late Future<String> _source = rootBundle.loadString(widget.asset);

  @override
  void didUpdateWidget(OnboardingIllustration old) {
    super.didUpdateWidget(old);
    if (old.asset != widget.asset) {
      _source = rootBundle.loadString(widget.asset);
    }
  }

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final tokens = {
      'pc': s.primaryContainer,
      'card': s.surfaceContainerLowest,
      'pri': s.primary,
      'onpri': s.onPrimary,
      'sec': s.secondary,
      'onsec': s.onSecondary,
      'ov': s.outlineVariant,
      'on': s.onSurface,
    };
    return ExcludeSemantics(
      child: FutureBuilder<String>(
        future: _source,
        builder: (context, snap) {
          final raw = snap.data;
          if (raw == null) return const SizedBox(width: 280, height: 260);
          var svg = raw;
          tokens.forEach((k, v) => svg = svg.replaceAll('{$k}', _hex(v)));
          return SvgPicture.string(svg, width: 280, height: 260);
        },
      ),
    );
  }
}
