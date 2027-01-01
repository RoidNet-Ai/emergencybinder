import 'package:flutter/foundation.dart';

/// The intended prices, for a proof build only.
///
/// A release build shows a price only when the store has one: with no product
/// there is no number to show, and inventing one would be a lie the store then
/// contradicts. A proof build exists to be looked at before the store records
/// exist, so it shows the prices this app is meant to sell at, from the config
/// in this file, and says so in the log rather than on the screen.
class ProofPrices {
  ProofPrices._();

  /// Compiled in only when the build asks for it: the proof lane passes
  /// --dart-define=PROOF_PRICES=true, and nothing else does.
  static const bool enabled =
      bool.fromEnvironment('PROOF_PRICES') && !kReleaseMode;

  /// Pro, one-time. Chosen from the competitor study in docs/competitors.md.
  static const String lifetime = r'$6.99';

  /// The first-day offer, one-time.
  static const String launch = r'$3.49';

  static void announce() {
    if (!enabled) return;
    debugPrint('ProofPrices: proof build, showing configured prices '
        '($lifetime / $launch) because the store has no products yet');
  }
}
