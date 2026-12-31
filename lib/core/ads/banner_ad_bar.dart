import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../billing.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// The banner that sits under a page. Renders nothing at all unless consent
/// allowed ads, the SDK initialised and the user is not on Pro: no empty
/// grey box, no layout shift.
class BannerAdBar extends StatefulWidget {
  const BannerAdBar({super.key});

  @override
  State<BannerAdBar> createState() => _BannerAdBarState();
}

class _BannerAdBarState extends State<BannerAdBar> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    // No listeners and no request in a capture build: a banner that is asked
    // for while the frames are being shot can arrive between the shot and the
    // composition, and a store frame may never carry an ad.
    if (AdConfig.captureActive) return;
    Billing.isPro.addListener(_onChange);
    AdsInit.adsReady.addListener(_onReady);
    _onReady();
  }

  @override
  void dispose() {
    Billing.isPro.removeListener(_onChange);
    AdsInit.adsReady.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  void _onReady() {
    if (!mounted) return;
    if (AdConfig.captureActive) return;
    if (!AdsInit.adsReady.value || Billing.isPro.value || _ad != null) return;
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdConfig.bannerUnitId,
      request: AdConfig.nonPersonalized,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          debugPrint('Ads: banner loaded');
          if (!mounted) return;
          setState(() => _loaded = true);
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
    // A capture build draws no banner at all, whatever state the SDK reached:
    // the guard is the first thing in build so no path can paint an ad first.
    if (AdConfig.captureActive) return const SizedBox.shrink();
    final ad = _ad;
    if (ad == null || !_loaded || Billing.isPro.value) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}

