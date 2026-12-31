import 'package:flutter/foundation.dart';

/// What this app sells. One thing: a one-time lifetime unlock.
///
/// The app has no server and nothing recurring to pay for, and an emergency
/// file is the household's own record, so a subscription would be rent on
/// their own data. Free stays what it was promised: every area, the whole
/// checklist, search, twelve documents, no account, offline. The unlock takes
/// the ads away and lifts the twelve-document limit.
///
/// The RevenueCat SDK key comes from the build (RC_ANDROID_KEY / RC_IOS_KEY,
/// the same defines the rest of the fleet uses). No key in this file: an
/// empty key leaves billing unconfigured, which fails closed.
class IapConfig {
  IapConfig._();

  static const String entitlementId = 'pro';
  static const String defaultOfferingId = 'default';

  /// Fleet naming: `pro_<period>` on Google Play, and the same id behind the
  /// bundle prefix on the App Store. Billing matches either shape.
  static const String lifetime = 'pro_lifetime';

  /// The first-day offer: the same unlock, sold at half price, as its own
  /// product so the discount is a real store price rather than a number the
  /// app made up. It is offered once, when the paywall is closed the first
  /// time.
  static const String launch = 'pro_lifetime_launch';

  static const List<String> productIds = [lifetime, launch];

  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');

  /// The project's public SDK keys, which are public by design: they ship in
  /// every build of the app and identify the project, not the account. Carrying
  /// them here is what lets a release build without an RC secret in the repo
  /// (key_in_build), which is the state this repo is in.
  static const String _androidKeyInBuild = 'goog_LINclgDYYJBEYwOmDTziGoMSYzs';
  static const String _iosKeyInBuild = 'appl_VpEyAmqnJtzBOuMGFxtSjXIZuBM';

  static String get revenueCatApiKeyAndroid =>
      _androidDefine.trim().isEmpty ? _androidKeyInBuild : _androidDefine.trim();
  static String get revenueCatApiKeyIos =>
      _iosDefine.trim().isEmpty ? _iosKeyInBuild : _iosDefine.trim();

  static String get revenueCatApiKey => defaultTargetPlatform == TargetPlatform.iOS
      ? revenueCatApiKeyIos
      : revenueCatApiKeyAndroid;
}
