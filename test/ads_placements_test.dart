import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/core/ads/ad_config.dart';
import 'package:emergencybinder/core/iap_config.dart';
import 'package:emergencybinder/data/store.dart';

/// The five placements are not "wired": each one is drawn somewhere, and this
/// file names where. A placement that is configured but never built is the
/// failure this exists for - an ad unit id in a constant earns nothing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String read(String path) => File(path).readAsStringSync();

  test('the banner sits above the tab bar, not inside a page', () {
    final shell = read('lib/app.dart');
    expect(shell.contains('BannerAdBar()'), isTrue);
    expect(shell.contains('bottomNavigationBar: Column('), isTrue);
  });

  test('the interstitial, the app-open ad and the rewarded ad exist and are '
      'called at a break', () {
    final gate = read('lib/core/ads/ad_gate.dart');
    expect(gate.contains('InterstitialAd.load'), isTrue);
    expect(gate.contains('AppOpenAd.load'), isTrue);
    expect(gate.contains('RewardedAd.load'), isTrue);
    expect(read('lib/ui/record_editor.dart').contains('AdGate.onRecordSaved'),
        isTrue);
    expect(read('lib/app.dart').contains('onReturnFromBackground'), isTrue);
    expect(read('lib/ui/free_limit.dart').contains('AdGate.showRewarded'),
        isTrue);
  });

  test('the native card is drawn in the documents list and says it is an ad',
      () {
    expect(read('lib/ui/records_page.dart').contains('NativeAdCard()'), isTrue);
    final card = read('lib/ui/native_ad_card.dart');
    expect(card.contains("t('adLabel')"), isTrue);
  });

  test('every placement has an id and none of them is a test id in release',
      () {
    expect(AdConfig.isUsable('ca-app-pub-1234567890123456/1234567890'), isTrue);
    expect(AdConfig.isUsable('${AdConfig.testPublisher}/1234567890'), isFalse,
        reason: 'a test publisher id must never pass as a shipping id');
    expect(AdConfig.isUsable(''), isFalse);
    expect(AdConfig.isUsable('not-an-id'), isFalse);
  });

  test('the discount is a real product next to the unlock', () async {
    expect(IapConfig.productIds.contains(IapConfig.launch), isTrue);
    SharedPreferences.setMockInitialValues({'language': 'en'});
    final c = await AppController.load();
    // The offer is only ever a store price: with no store product the sheet
    // says the offer has ended instead of inventing a number.
    expect(c.strings.t('discountEnded').trim().isEmpty, isFalse);
  });
}
