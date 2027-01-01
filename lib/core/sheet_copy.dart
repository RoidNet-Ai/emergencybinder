import 'l10n.dart';

/// The words for the emergency sheet.
///
/// They live in the app's one string table, so a key that a screen asks for is
/// checked in both languages by the same test as every other line. The rule the
/// table follows: no word that needs explaining. «ورقة» is the thing the app
/// makes - something you print and hand to a person - while «ملف» stays in the
/// app's name.
class SheetCopy {
  SheetCopy(this._l);

  final L _l;

  bool get arabic => _l.isArabic;

  String t(String key) => _l.t(key);

  /// A line with numbers in it, built through the one string table so both
  /// languages are checked by the same test as every other line.
  String tf(String key, Map<String, String> args) => _l.t(key, args);
}
