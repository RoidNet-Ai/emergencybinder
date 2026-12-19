import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/data/store.dart';

/// The gaps card prints two counted lines. Arabic needs the dual for two, the
/// 3-10 plural and the 11+ singular, and a fallback to the plain key reads as
/// "one review date" when two have passed - a card that looks finished and
/// tells the person less than the truth.
///
/// The strings come from AppController.load(), which is the path the screen
/// takes, not from a map this test builds itself. A test that assembles its own
/// copy of the strings can pass while the app renders something else.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('both gaps lines take the right Arabic form, through the app loader',
      () async {
    SharedPreferences.setMockInitialValues({'language': 'ar'});
    final c = await AppController.load();
    final s = c.strings;

    // Written out, not derived from the picker: if these two ever agree with
    // each other but not with Arabic, the test has to fail.
    expect(s.tn('gapsOverdue', 1), 'فات تاريخ مراجعة واحد.');
    expect(s.tn('gapsOverdue', 2), 'فات تاريخا مراجعة.');
    expect(s.tn('gapsOverdue', 3), 'فاتت 3 تواريخ مراجعة.');
    expect(s.tn('gapsOverdue', 11), 'فات 11 تاريخ مراجعة.');

    expect(s.tn('gapsUnconfirmed', 1), 'وثيقة واحدة غير مؤكَّدة بعد.');
    expect(s.tn('gapsUnconfirmed', 2), 'وثيقتان غير مؤكَّدتين بعد.');
    expect(s.tn('gapsUnconfirmed', 3), '3 وثائق غير مؤكَّدة بعد.');
    expect(s.tn('gapsUnconfirmed', 11), '11 وثيقة غير مؤكَّدة بعد.');
  });
}
