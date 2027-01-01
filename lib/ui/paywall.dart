import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../app.dart';
import '../core/billing.dart';
import '../core/iap_config.dart';
import '../core/proof_prices.dart';
import '../core/theme.dart';
import 'artwork.dart';

/// The discount offer is shown once ever, not once per launch: a "first day"
/// offer that returns every morning is not an offer. The flag is persisted
/// before the sheet opens.
bool _discountShown = false;

@visibleForTesting
void resetDiscountForTest() => _discountShown = false;

@visibleForTesting
int get closesWithoutBuying => _discountShown ? 1 : 0;

Future<void> showPaywall(BuildContext context) async {
  final bought = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const PaywallSheet(),
  );
  if (bought == true || Billing.isPro.value) return;
  if (_discountShown) return;
  _discountShown = true;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('discount_seen') ?? false) return;
  await prefs.setBool('discount_seen', true);
  if (!context.mounted) return;
  await showDiscount(context);
}

/// The discount, straight after the paywall is closed the first time. Closing
/// this one goes home rather than back into the app, so the offer ends the
/// interruption instead of stacking another one.
Future<void> showDiscount(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const DiscountSheet(),
  );
}

class PaywallSheet extends StatefulWidget {
  const PaywallSheet({super.key});

  @override
  State<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends State<PaywallSheet> {
  List<Package> _packages = const [];
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final packages = await Billing.packages();
    if (!mounted) return;
    setState(() {
      _packages = packages;
      _loading = false;
    });
  }

  Future<void> _buy(Package package) async {
    setState(() => _busy = true);
    final ok = await Billing.purchase(package);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppScope.of(context).strings.t('proThanks'))),
      );
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await Billing.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop(true);
  }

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
            const SizedBox(height: 16),
            HeroArt(motif: c.spec.motif, height: 120),
            const SizedBox(height: 18),
            Text(s.t('proTitle'), style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(s.t('proBody'), style: theme.textTheme.bodyLarge),
            const SizedBox(height: 14),
            _Benefit(text: s.t('proBenefit1')),
            _Benefit(text: s.t('proBenefit2')),
            _Benefit(text: s.t('proBenefit3')),
            const SizedBox(height: 18),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_packages.isEmpty && ProofPrices.enabled)
              // Proof build with no store products: the intended price, so the
              // screen can be looked at. The build says so in the log.
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FilledButton(
                  onPressed: _busy ? null : () => ProofPrices.announce(),
                  child: Text('${s.t('proTitle')} · ${ProofPrices.lifetime}'),
                ),
              )
            else if (_packages.isEmpty)
              Text(
                s.t('proUnavailable'),
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              )
            else
              for (final package in _packages)
                if (!package.storeProduct.identifier.contains(IapConfig.launch))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FilledButton(
                      onPressed: _busy ? null : () => _buy(package),
                      child: Text(
                        '${package.storeProduct.title} · ${package.storeProduct.priceString}',
                      ),
                    ),
                  ),
            TextButton(
              onPressed: _busy ? null : _restore,
              child: Text(s.t('proRestore')),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  onPressed: () => launchUrl(Uri.parse('https://roidnet.com/links/app-terms.html'), mode: LaunchMode.externalApplication),
                  child: Text(c.arabic ? 'شروط الاستخدام' : 'Terms of Use'),
                ),
                TextButton(
                  onPressed: () => launchUrl(Uri.parse('https://roidnet.com/links/app-privacy.html'), mode: LaunchMode.externalApplication),
                  child: Text(c.arabic ? 'سياسة الخصوصية' : 'Privacy Policy'),
                ),
              ],
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(s.t('notNow')),
            ),
          ],
        ),
      ),
    );
  }
}

/// The first-day offer. It has no price of its own: the price is the store's,
/// read from the launch product, and with no product there is no offer.
class DiscountSheet extends StatefulWidget {
  const DiscountSheet({super.key});

  @override
  State<DiscountSheet> createState() => _DiscountSheetState();
}

class _DiscountSheetState extends State<DiscountSheet> {
  Package? _package;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final package = await Billing.packageById(IapConfig.launch);
    if (!mounted) return;
    setState(() {
      _package = package;
      _loading = false;
    });
  }

  Future<void> _buy() async {
    final package = _package;
    if (package == null) return;
    setState(() => _busy = true);
    final ok = await Billing.purchase(package);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppScope.of(context).strings.t('proThanks'))),
      );
    }
  }

  void _decline() {
    Navigator.of(context).pop();
    // The offer was the last interruption: closing it lands on the first tab,
    // not back on the screen that opened the paywall.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final package = _package;

    return Container(
      decoration: BoxDecoration(
        color: p.accentSoft,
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
            Row(
              children: [
                Icon(Icons.local_offer_outlined, color: p.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(s.t('discountTitle'),
                      style: theme.textTheme.headlineSmall),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(s.t('discountBody'), style: theme.textTheme.bodyLarge),
            const SizedBox(height: 18),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (package == null && ProofPrices.enabled)
              FilledButton(
                onPressed: _busy ? null : () => ProofPrices.announce(),
                child: Text(s.t('discountCta', {'price': ProofPrices.launch})),
              )
            else if (package == null)
              Text(
                s.t('discountEnded'),
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              )
            else
              FilledButton(
                onPressed: _busy ? null : _buy,
                child: Text(s.t('discountCta', {
                  'price': package.storeProduct.priceString,
                })),
              ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _busy ? null : _decline,
              child: Text(s.t('discountNo')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(AppScope.of(context).spec, theme.brightness);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 20, color: p.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
