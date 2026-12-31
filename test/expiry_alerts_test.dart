import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/data/store.dart';

/// The question the app exists to answer: what expires next, and what has
/// already expired. The boundaries are where a date feature goes wrong
/// silently, so they are tested directly rather than looked at on a screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppController> boot(List<Map<String, dynamic>> records) async {
    SharedPreferences.setMockInitialValues({
      'language': 'en',
      'records': '[{"id":"x","document":"Placeholder","area":"identity",'
          '"location":"-","holder":"-","reviewed":"2026-01-01","done":true}]',
      'example_seeded': true,
      'example_active': false,
    });
    final c = await AppController.load();
    c.records
      ..clear()
      ..addAll(records);
    return c;
  }

  Map<String, dynamic> doc(String id, String expires) => {
        'id': id,
        'document': 'Doc $id',
        'area': 'identity',
        'location': 'Drawer',
        'holder': 'Both',
        'reviewed': '2026-01-01',
        'expires': expires,
        'done': true,
      };

  final now = DateTime(2026, 12, 30);

  test('today is inside the window, and so is the last day of it', () async {
    final c = await boot([
      doc('today', '2026-12-30'),
      doc('edge', '2027-02-28'),
      doc('past', '2026-12-29'),
      doc('far', '2027-06-01'),
      doc('none', ''),
    ]);
    final ids = c.expiring(days: 60, now: now).map((r) => r['id']).toList();
    expect(ids, ['past', 'today', 'edge']);
    expect(ids.contains('far'), isFalse);
    expect(ids.contains('none'), isFalse);
  });

  test('expired means before today, not on it', () async {
    final c = await boot([doc('today', '2026-12-30'), doc('past', '2026-12-29')]);
    expect(c.hasExpired({'expires': '2026-12-29'}, now: now), isTrue);
    expect(c.hasExpired({'expires': '2026-12-30'}, now: now), isFalse);
    expect(c.hasExpired({'expires': ''}, now: now), isFalse);
  });

  test('a document with no expiry is never listed', () async {
    final c = await boot([doc('none', '')]);
    expect(c.expiring(days: 3650, now: now), isEmpty);
  });
}
