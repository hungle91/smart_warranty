import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/env.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../items/providers.dart';
import '../application/diagnostics.dart';
import '../application/feedback_mail.dart';
import '../providers.dart';
import 'settings_group.dart';

final _playUrl =
    'https://play.google.com/store/apps/details?id=${Env.playStoreId}';

class SupportSection extends ConsumerWidget {
  const SupportSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SettingsGroup(
      title: l.settingsSupportSection,
      children: [
        SettingsRow(
          icon: AppIcons.envelopeSimple,
          title: l.feedbackTitle,
          subtitle: l.feedbackSubtitle,
          onTap: () => _feedback(context, ref),
        ),
        SettingsRow(
          icon: AppIcons.star,
          title: l.rateTitle,
          onTap: () => _rate(ref),
        ),
        SettingsRow(
          icon: AppIcons.shareNetwork,
          title: l.shareTitle,
          onTap: () => ref.read(textSharerProvider)(l.shareText(_playUrl)),
        ),
      ],
    );
  }

  Future<void> _rate(WidgetRef ref) async {
    final launch = ref.read(urlLauncherProvider);
    if (await launch(Uri.parse('market://details?id=${Env.playStoreId}'))) {
      return;
    }
    await launch(Uri.parse(_playUrl));
  }

  Future<void> _feedback(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final device = await ref
        .read(deviceDetailsProvider.future)
        .catchError((_) => (model: '—', android: '—'));
    final version = await ref
        .read(appVersionProvider.future)
        .catchError((_) => '—');
    if (!context.mounted) return;
    final lines = [
      l.feedbackDevice(device.model),
      l.feedbackAndroid(device.android),
      l.feedbackAppVersion(version),
      l.feedbackLocale(locale),
    ];
    final send = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.feedbackPreviewTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.feedbackPreviewNote),
            const SizedBox(height: Space.md),
            for (final line in lines) Text(line),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.feedbackSend),
          ),
        ],
      ),
    );
    if (send != true) return;
    final opened = await ref.read(urlLauncherProvider)(
      feedbackUri(subject: l.feedbackSubject, lines: lines),
    );
    if (opened || !context.mounted) return;
    await Clipboard.setData(ClipboardData(text: Env.supportEmail));
    if (!context.mounted) return;
    showAppSnackBar(
      ScaffoldMessenger.of(context),
      l.feedbackNoMail(Env.supportEmail),
    );
  }
}
