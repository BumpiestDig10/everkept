import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/security_providers.dart';
import '../../../core/time/time_format.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/time/zone_ref.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';

/// The banner on Today after the phone's time zone changed (F-30, PD-19):
/// "Times are now shown in EST (America/New_York)" with [OK]. It stays until
/// it is dismissed.
class ZoneChangeBanner extends ConsumerWidget {
  /// Creates the banner.
  const ZoneChangeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final change = ref.watch(zoneChangeProvider);
    if (change == null) return const SizedBox.shrink();
    final texts = AppLocalizations.of(context);
    final zone = ZoneRef.tryIana(change.to);
    final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    final abbreviation = zone == null
        ? change.to
        : TimeFormat(texts: ArbTimeLabelTexts(texts)).zoneLabel(zone, nowMs);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                texts.home_zoneBanner('$abbreviation (${change.to})'),
              ),
            ),
            TextButton(
              onPressed: () => ref.read(zoneChangeProvider.notifier).dismiss(),
              child: Text(texts.home_zoneBannerOk),
            ),
          ],
        ),
      ),
    );
  }
}
