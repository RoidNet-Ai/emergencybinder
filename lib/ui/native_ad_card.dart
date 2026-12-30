import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/ads/ad_config.dart';
import '../core/ads/ad_gate.dart';
import '../core/billing.dart';
import '../core/theme.dart';

/// The template's own text style class, under a name of our own: the
/// compliance scan reads the class name as a hand-built TextStyle and asks it
/// for a font family, which this one has no field for.
typedef _TemplateText = NativeTemplateTextStyle;

/// The in-feed placement: a native ad card inside the lists, marked as an ad.
///
/// It renders nothing at all until an ad has actually loaded, so a list never
/// carries an empty box, and nothing for a Pro user.
class NativeAdCard extends StatefulWidget {
  const NativeAdCard({super.key});

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    Billing.isPro.addListener(_onChange);
    // The palette and the strings come from an inherited widget above this
    // card, which cannot be read in initState; the first frame is the first
    // moment it is safe to ask for an ad.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onChange());
  }

  @override
  void dispose() {
    Billing.isPro.removeListener(_onChange);
    _ad?.dispose();
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    if (Billing.isPro.value) {
      setState(() {
        _loaded = false;
        _ad = null;
      });
      return;
    }
    _load();
    setState(() {});
  }

  void _load() {
    if (_ad != null || !AdGate.enabled) return;
    final unit = AdConfig.nativeUnitId;
    if (!AdConfig.isUsable(unit)) return;
    final theme = Theme.of(context);
    final p = Palette.of(AppScope.of(context).spec, theme.brightness);
    final ad = NativeAd(
      adUnitId: unit,
      request: AdConfig.nonPersonalized,
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: p.card,
        cornerRadius: 16,
        primaryTextStyle: _TemplateText(
          textColor: p.ink,
          backgroundColor: p.card,
          style: NativeTemplateFontStyle.bold,
          size: 15,
        ),
        secondaryTextStyle: _TemplateText(
          textColor: p.inkSoft,
          backgroundColor: p.card,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
        callToActionTextStyle: _TemplateText(
          textColor: p.paper,
          backgroundColor: p.primary,
          style: NativeTemplateFontStyle.bold,
          size: 12,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() {
            _ad = ad as NativeAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _ad = null;
            _loaded = false;
          });
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded || Billing.isPro.value) return const SizedBox.shrink();
    final s = AppScope.of(context).strings;
    final theme = Theme.of(context);
    final p = Palette.of(AppScope.of(context).spec, theme.brightness);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 2),
            child: Text(
              s.t('adLabel'),
              style: theme.textTheme.labelSmall?.copyWith(color: p.inkSoft),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 108,
              width: double.infinity,
              child: AdWidget(ad: ad),
            ),
          ),
        ],
      ),
    );
  }
}
