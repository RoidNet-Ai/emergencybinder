import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The first close of the paywall is what earns the offer, once. A second
/// close does not, or the sheet becomes a loop with a price on it. The offer
/// itself carries no price of its own: it reads the store's.
void main() {
  test('the discount follows the first close only, and is real', () {
    final paywall = File('lib/ui/paywall.dart').readAsStringSync();
    expect(paywall.contains('_closesWithoutBuying != 1'), isTrue,
        reason: 'the offer must be shown once, not on every close');
    expect(paywall.contains('Billing.packageById(IapConfig.launch)'), isTrue,
        reason: 'the price must come from the store, not from the app');
    expect(paywall.contains("t('discountCta'"), isTrue);
    expect(paywall.contains('popUntil'), isTrue,
        reason: 'closing the offer must land on the first tab');
    // No hard-coded price anywhere in the sheet: a number written here would
    // disagree with the store the first time a price changed.
    expect(RegExp(r'\\\$\d').hasMatch(paywall), isFalse);
  });
}
