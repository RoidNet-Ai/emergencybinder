import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/app.dart';
import 'package:emergencybinder/data/store.dart';

/// The home page prints one all-clear line, and it must only print when there
/// is nothing to clear. It used to print whenever every area had a record,
/// while the two lines under it counted overdue reviews and unconfirmed
/// documents - so the seeded home said "no review date has passed" directly
/// above "2 review dates have passed". One controller per file: a second
/// AppController.load() in the same isolate never returns.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the all-clear line appears only when nothing is wrong', (
    tester,
  ) async {
    final fixedNow = DateTime(2026, 12, 20, 12);
    final today = fixedNow.toIso8601String().substring(0, 10);
    await withClock(Clock.fixed(fixedNow), () async {
      // A tall surface, so the gaps card below the fold is built and findable.
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final controller = await AppController.load();
      final s = controller.strings;

      // Every area the page counts has something recorded, so the only thing
      // left to vary is whether any of it is stale or unconfirmed.
      for (final area in [
        'contacts',
        'medical',
        'insurance',
        'identity',
        'property',
        'money',
        'digital',
      ]) {
        if (!controller.records.any((r) => r['area'] == area)) {
          controller.records.add({
            'id': 'test-$area',
            'area': area,
            'document': area,
            'reviewed': today,
            'done': true,
          });
        }
      }
      // Nothing wrong: every record confirmed, every review date today.
      for (final r in controller.records) {
        r['done'] = true;
        r['reviewed'] = today;
      }
      await tester.pumpWidget(RoidApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text(s.t('gapsNone')),
        findsWidgets,
        reason: 'a binder with nothing wrong should say so',
      );

      // One review date in the past: the all-clear must go, and the count stays.
      controller.records.first['reviewed'] = '2020-01-01';
      await tester.pumpWidget(RoidApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text(s.t('gapsNone')),
        findsNothing,
        reason: 'the all-clear must not print beside an overdue review',
      );
      expect(
        find.text(s.tn('gapsOverdue', 1)),
        findsWidgets,
        reason: 'the overdue count is what the page should say instead',
      );
    });
  });
}
