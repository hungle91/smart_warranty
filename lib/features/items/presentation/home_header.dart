import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';

String homeGreeting(AppLocalizations l, DateTime now) => switch (now.hour) {
  >= 5 && < 11 => l.homeGreetingMorning,
  >= 11 && < 13 => l.homeGreetingNoon,
  >= 13 && < 18 => l.homeGreetingAfternoon,
  _ => l.homeGreetingEvening,
};

class HomeHeader extends ConsumerStatefulWidget {
  const HomeHeader({super.key});

  @override
  ConsumerState<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<HomeHeader> {
  Timer? _nextHour;

  /// Timers do not run while the app is suspended.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _scheduleNextHour();
  }

  @override
  void dispose() {
    _nextHour?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {});
    _scheduleNextHour();
  }

  /// The date and every greeting change on the hour.
  void _scheduleNextHour() {
    _nextHour?.cancel();
    final now = ref.read(clockProvider)();
    final next = DateTime(now.year, now.month, now.day, now.hour + 1);
    _nextHour = Timer(
      next.difference(now) + const Duration(seconds: 1),
      _refresh,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final now = ref.watch(clockProvider)();
    final date = l.homeDate(
      DateFormat.EEEE(tag).format(now),
      DateFormat.Md(tag).format(now),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.lg,
        Space.pageTop,
        Space.lg,
        Space.sm,
      ),
      child: Column(
        // Stretch keeps the text at the start; a shrunk column gets centred.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            date,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              homeGreeting(l, now),
              style: theme.textTheme.headlineSmall,
            ),
          ),
        ],
      ),
    );
  }
}
