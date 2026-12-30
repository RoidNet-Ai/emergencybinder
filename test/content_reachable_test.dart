import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/app.dart';
import 'package:emergencybinder/data/store.dart';

/// An app can ship content nobody can open: giftplanner and homevault both did,
/// forty and forty-five items with no tab that reached them. This test opens the
/// library tab the way a user would and asserts the first chapter's own title is
/// on the screen, so content with no route fails here rather than looking
/// finished on a store page.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every chapter is reachable from a tab', (tester) async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();
    final chapters = controller.content.chapters;
    expect(chapters, isNotEmpty);

    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));

    // The content is reached from the cards screen: the first tab is the sheet
    // now, and the binder sits behind one tap from "More cards" rather than
    // behind a tab of its own.
    final cardsTab = find.text(controller.strings.t('tabExtra'));
    if (cardsTab.evaluate().isEmpty) {
      fail('no tab reaches the cards screen: "${controller.spec.id}" has '
          '${chapters.length} chapters and no "${controller.strings.t('tabExtra')}" tab');
    }
    await tester.tap(cardsTab.first);
    await tester.pump(const Duration(milliseconds: 400));

    final entry = find.text(controller.strings.t('tabLibrary'));
    if (entry.evaluate().isEmpty) {
      fail('the cards screen has no route to the content: "${controller.spec.id}" '
          'ships ${chapters.length} chapters and nothing that opens them');
    }
    await tester.tap(entry.first);
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.textContaining(chapters.first.title(false), skipOffstage: false),
      findsWidgets,
      reason: 'the first chapter title is not on the library screen',
    );
    expect(tester.takeException(), isNull);
  });
}
