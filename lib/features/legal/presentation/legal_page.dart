import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/error_state.dart';
import '../domain/legal_doc.dart';
import '../providers.dart';
import 'markdown_view.dart';

class LegalPage extends ConsumerWidget {
  const LegalPage({super.key, required this.doc});

  final LegalDoc doc;

  void _open(WidgetRef ref, String href) {
    final uri = Uri.tryParse(href);
    if (uri == null) return;
    switch (uri.scheme) {
      case 'https':
        ref.read(legalUrlOpenerProvider)(uri);
      case 'mailto':
        ref.read(urlOpenerProvider)(uri);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final key = (doc: doc, locale: Localizations.localeOf(context).toString());
    final text = ref.watch(legalTextProvider(key));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          doc == LegalDoc.privacy ? l.privacyPolicyTitle : l.termsTitle,
        ),
      ),
      body: text.when(
        skipLoadingOnReload: true,
        data: (source) => SingleChildScrollView(
          padding: const EdgeInsets.all(Space.lg),
          child: MarkdownView(
            source: source,
            onLink: (href) => _open(ref, href),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            ErrorState(onRetry: () => ref.invalidate(legalTextProvider(key))),
      ),
    );
  }
}
