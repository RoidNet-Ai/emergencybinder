import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/app.dart';
import 'package:emergencybinder/core/ads/ad_config.dart';
import 'package:emergencybinder/core/ads/banner_ad_bar.dart';
import 'package:emergencybinder/data/store.dart';

/// A store frame may not carry an ad, and the two surfaces that build
/// themselves out of a loaded ad - the banner and the native card - never pass
/// through AdGate, so nothing stopped an ad reaching a capture.
///
/// This holds the guard in three ways: the two files must ask the question
/// before they build an ad widget, the flag must answer for a capture build and
/// for a test, and a pumped app with the guard on must draw its page with no ad
/// widget in the tree.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String read(String path) => File(path).readAsStringSync();

  test('the banner asks before it builds an ad', () {
    final source = read('lib/core/ads/banner_ad_bar.dart');
    final guard = source.indexOf('AdConfig.captureActive');
    final ad = source.indexOf('AdWidget(');
    expect(guard, greaterThan(-1), reason: 'the banner has no capture guard');
    expect(ad, greaterThan(-1), reason: 'the banner builds no ad widget at all');
    expect(guard, lessThan(ad),
        reason: 'the guard has to come before the first AdWidget');
    expect(source.contains('if (AdConfig.captureActive) return;'), isTrue,
        reason: 'initState has to stop before it listens or requests');
  });

  test('the native card asks before it builds an ad', () {
    final source = read('lib/ui/native_ad_card.dart');
    final guard = source.indexOf('AdConfig.captureActive');
    final ad = source.indexOf('AdWidget(');
    expect(guard, greaterThan(-1), reason: 'the card has no capture guard');
    expect(ad, greaterThan(-1), reason: 'the card builds no ad widget at all');
    expect(guard, lessThan(ad),
        reason: 'the guard has to come before the first AdWidget');
    expect(source.contains('if (AdConfig.captureActive) return;'), isTrue,
        reason: '_load has to stop before it requests');
  });

  test('the flag answers for a capture build and for a test', () {
    addTearDown(() => AdConfig.captureOverride = false);
    AdConfig.captureOverride = false;
    expect(AdConfig.captureActive, AdConfig.captureMode);
    AdConfig.captureOverride = true;
    expect(AdConfig.captureActive, isTrue);
    // The gate and the configured check read the same answer, so a capture
    // build cannot look wired while it is drawing.
    expect(AdConfig.isConfigured, isFalse);
  });

  testWidgets('a capture build draws the page and no ad', (tester) async {
    AdConfig.captureOverride = true;
    addTearDown(() => AdConfig.captureOverride = false);
    SharedPreferences.setMockInitialValues({});

    final controller = await AppController.load();
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(AdWidget), findsNothing,
        reason: 'a capture build drew an ad widget');
    expect(find.byType(BannerAdBar), findsOneWidget,
        reason: 'the shell still places the bar; it just draws nothing');
  });
}
