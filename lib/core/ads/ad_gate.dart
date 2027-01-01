import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../billing.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// The full-screen placements, behind one gate.
///
/// This app ships five placements: a banner above the tab bar, an interstitial
/// at a natural break, an app-open ad when the app comes back from the
/// background, a native card inside the lists, and a rewarded ad that opens one
/// more free entry. Every one of them is off for a Pro user, off in a capture
/// build, and skipped rather than retried when it fails to load: an ad that
/// cannot be fetched must never stand between a person and a document.
class AdGate {
  AdGate._();

  /// How many saved documents between interstitials. Three is the point where
  /// the person has finished something and is not mid-sentence.
  static const int interstitialEvery = 3;

  static int _saves = 0;
  static bool _appOpenShown = false;

  static bool get enabled =>
      AdsInit.adsReady.value && !Billing.isPro.value && !AdConfig.captureActive;

  /// A full-screen ad at a break, on every third save, when one loads.
  static Future<void> onRecordSaved() async {
    if (!enabled) return;
    _saves++;
    if (_saves % interstitialEvery != 0) return;
    final unit = AdConfig.interstitialUnitId;
    if (!AdConfig.isUsable(unit)) return;
    final done = Completer<void>();
    InterstitialAd.load(
      adUnitId: unit,
      request: AdConfig.nonPersonalized,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!done.isCompleted) done.complete();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!done.isCompleted) done.complete();
            },
          );
          ad.show();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ads: interstitial not loaded ($error)');
          if (!done.isCompleted) done.complete();
        },
      ),
    );
    await done.future.timeout(const Duration(seconds: 8), onTimeout: () {});
  }

  /// Once per launch, when the app comes back from the background. A cold
  /// start shows nothing: the first screen is the app, not an ad.
  static Future<void> onReturnFromBackground() async {
    if (!enabled || _appOpenShown) return;
    final unit = AdConfig.appOpenUnitId;
    if (!AdConfig.isUsable(unit)) return;
    _appOpenShown = true;
    final done = Completer<void>();
    AppOpenAd.load(
      adUnitId: unit,
      request: AdConfig.nonPersonalized,
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!done.isCompleted) done.complete();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!done.isCompleted) done.complete();
            },
          );
          ad.show();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ads: app open not loaded ($error)');
          if (!done.isCompleted) done.complete();
        },
      ),
    );
    await done.future.timeout(const Duration(seconds: 8), onTimeout: () {});
  }

  /// A rewarded ad, watched on purpose. True only when the reward was earned;
  /// a failed load, a dismissal or an unconfigured unit is false, and the
  /// caller keeps the free limit where it was.
  static Future<bool> showRewarded() async {
    if (!enabled) return false;
    final unit = AdConfig.rewardedUnitId;
    if (!AdConfig.isUsable(unit)) return false;
    final done = Completer<bool>();
    var earned = false;
    RewardedAd.load(
      adUnitId: unit,
      request: AdConfig.nonPersonalized,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!done.isCompleted) done.complete(earned);
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!done.isCompleted) done.complete(earned);
            },
          );
          ad.show(onUserEarnedReward: (ad, reward) => earned = true);
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ads: rewarded not loaded ($error)');
          if (!done.isCompleted) done.complete(false);
        },
      ),
    );
    return done.future.timeout(const Duration(minutes: 2), onTimeout: () => false);
  }
}
