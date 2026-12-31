import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/ads/ad_gate.dart';
import '../core/billing.dart';
import '../core/theme.dart';
import 'paywall.dart';

/// What happens when the free twelve are used up.
///
/// Two honest ways out, in the order that respects the person: buy the unlock,
/// or watch one short ad for one more entry. A third button closes the sheet
/// and changes nothing. The rewarded path only counts when the ad actually
/// paid out; a failed load leaves the limit where it was.
Future<bool> showFreeLimit(BuildContext context) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _FreeLimitSheet(),
  );
  if (choice == 'pro') {
    if (!context.mounted) return false;
    await showPaywall(context);
    return false;
  }
  if (choice == 'reward') {
    final earned = await AdGate.showRewarded();
    if (!earned) return false;
    if (!context.mounted) return false;
    await AppScope.of(context).addBonusEntry();
    return true;
  }
  return false;
}

class _FreeLimitSheet extends StatelessWidget {
  const _FreeLimitSheet();

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);

    return Container(
      decoration: BoxDecoration(
        color: p.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: p.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(s.t('freeLimitTitle'), style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(s.t('freeLimitBody'), style: theme.textTheme.bodyLarge),
            const SizedBox(height: 6),
            Text(
              s.t('freeLeft', {'n': '${c.records.length}'}),
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop('pro'),
              child: Text(s.t('unlockPro')),
            ),
            const SizedBox(height: 8),
            if (AdGate.enabled)
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop('reward'),
                icon: const Icon(Icons.play_circle_outline, size: 20),
                label: Text(s.t('rewardCta')),
              ),
            const SizedBox(height: 6),
            Text(
              s.t('rewardBody'),
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('none'),
              child: Text(s.t('notNow')),
            ),
          ],
        ),
      ),
    );
  }
}

/// True when the person may add one more document: under the limit, or just
/// earned an entry from a rewarded ad.
Future<bool> mayAddRecord(BuildContext context) async {
  final c = AppScope.of(context);
  if (!c.atFreeLimit) return true;
  return showFreeLimit(context);
}

/// Pro users are never asked; the gate reads the same flag the paywall sets.
bool get freeGateOpen => !Billing.isPro.value;
