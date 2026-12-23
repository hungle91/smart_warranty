import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/widgets/press_scale.dart';
import '../../../core/widgets/themed_svg.dart';
import '../../scan/presentation/quick_add_sheet.dart';

class HomeEmptyState extends StatelessWidget {
  const HomeEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: Space.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ThemedSvg(
                'assets/illustrations/home_empty.svg',
                width: 200,
                height: 170,
              ),
              const SizedBox(height: Space.md),
              Text(
                l.emptyHomeTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: Space.md),
              Text(
                l.emptyHomeBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.xl),
              SizedBox(
                width: double.infinity,
                child: PressScale(
                  child: FilledButton.icon(
                    style: primaryActionStyle,
                    icon: const Icon(AppIcons.plus),
                    label: Text(l.emptyHomeAction),
                    onPressed: () => showQuickAdd(context),
                  ),
                ),
              ),
              const SizedBox(height: Space.sm),
              TextButton(
                onPressed: () => context.push('/item/sweep'),
                child: Text(l.sweepTitle),
              ),
              TextButton(
                onPressed: () => context.push('/restore'),
                child: Text(l.restoreBackupAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
