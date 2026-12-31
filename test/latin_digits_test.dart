import 'package:flutter_test/flutter_test.dart';

import 'package:emergencybinder/core/l10n.dart';
import 'package:emergencybinder/core/sheet.dart';

/// Every number in this app is Latin 0-9: a phone number, a date, an age.
/// Arabic-Indic digits (٠-٩) are the same digits written the other way, and on a
/// right-to-left line their groups come out swapped, which is how a number
/// someone dials from a sheet was once drawn in the wrong order. The rule is
/// enforced where the answer is stored, so it holds for anything anyone types,
/// not only for the strings written today.
void main() {
  final arabicIndic = RegExp(r'[\u0660-\u0669\u06F0-\u06F9]');

  test('an answer typed in Arabic-Indic digits is stored in Latin digits', () {
    final sheet = Sheet().withAnswer('call1', 'زوجتي، ٠٥٣٢ ٤١٨ ٢٦ ٤٠');
    expect(sheet['call1'], 'زوجتي، 0532 418 26 40');
    expect(arabicIndic.hasMatch(sheet['call1']!), isFalse);
  });

  test('a date typed in Arabic-Indic digits is stored in Latin digits', () {
    final sheet = Sheet().withAnswer('papers', 'ملف في المكتب، ٢٠٢٦');
    expect(sheet['papers'], 'ملف في المكتب، 2026');
    expect(arabicIndic.hasMatch(sheet['papers']!), isFalse);
  });

  test('the display helper turns Arabic-Indic digits into Latin ones', () {
    final ar = L('ar', baseStrings['ar']!);
    final shown = ar.d('آخر تحديث: ٣٠-١٢-٢٠٢٦');
    expect(shown.contains('30-12-2026'), isTrue);
    expect(arabicIndic.hasMatch(shown), isFalse);
  });
}
