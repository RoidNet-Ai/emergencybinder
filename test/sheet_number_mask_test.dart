import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:emergencybinder/core/ads/ad_config.dart';
import 'package:emergencybinder/core/l10n.dart';
import 'package:emergencybinder/core/sheet.dart';
import 'package:emergencybinder/core/sheet_copy.dart';
import 'package:emergencybinder/ui/sheet_page.dart';

/// A store frame may not carry a phone number as text, so a capture build draws
/// "Number saved" where the sheet would print the digits. The mask reads
/// [AdConfig.captureActive], the same flag the ad guard uses.
///
/// The bug this guards against is the one the flag already caused once: a guard
/// that was set and then silently overwritten, so the frame looked guarded and
/// was not. Here the danger is the other direction - a mask that is stuck on
/// would take the number out of a real user's sheet, and the sheet exists to be
/// dialled from. So both states are proved, not just the capture one.
void main() {
  const number = '0500 000 00 00';

  Sheet sheet() => Sheet().withAnswer('call1', 'Wife, $number');

  Widget view() => MaterialApp(
        home: Scaffold(
          body: SheetView(
            copy: SheetCopy(L('en', baseStrings['en']!)),
            sheet: sheet(),
            onEdit: () {},
          ),
        ),
      );

  tearDown(() => AdConfig.captureOverride = false);

  testWidgets('a real build draws the number the user typed', (tester) async {
    AdConfig.captureOverride = false;
    await tester.pumpWidget(view());
    await tester.pump();

    expect(find.textContaining(number), findsOneWidget,
        reason: 'a real user has to see the number they typed');
    expect(find.textContaining('Number saved'), findsNothing,
        reason: 'the capture label must not reach a real build');
  });

  testWidgets('a capture build draws the saved-number label instead', (tester) async {
    AdConfig.captureOverride = true;
    await tester.pumpWidget(view());
    await tester.pump();

    expect(find.textContaining('Number saved'), findsOneWidget,
        reason: 'a store frame may not carry a phone number as text');
    expect(find.textContaining(number), findsNothing,
        reason: 'the digits may not be drawn in a capture');
    expect(find.textContaining('Wife'), findsOneWidget,
        reason: 'the name stays: the section must not read as incomplete');
  });
}
