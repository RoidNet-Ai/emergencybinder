import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/app.dart';
import 'package:emergencybinder/data/store.dart';

/// Android's back button on the first tab: one press warns, a second press
/// inside two seconds leaves, and nothing else ever leaves. Back from another
/// tab goes to the first tab first.
///
/// The last test is the guard the order asked for: it reads the shell's own
/// source, so deleting the double-press rule fails the build here rather than
/// being noticed on a phone weeks later.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppController> boot() async {
    SharedPreferences.setMockInitialValues({
      'language': 'en',
      'example_seeded': true,
      'example_active': false,
    });
    return AppController.load();
  }

  testWidgets('the first back press warns and the app stays', (tester) async {
    final controller = await boot();
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.text(controller.strings.t('exitConfirm')), findsOneWidget);
    expect(calls.where((c) => c == 'SystemNavigator.pop'), isEmpty,
        reason: 'the first press must not leave the app');
  });

  testWidgets('the second press inside two seconds leaves', (tester) async {
    final controller = await boot();
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(calls.where((c) => c == 'SystemNavigator.pop'), isNotEmpty,
        reason: 'the second press is the one that leaves');
  });

  testWidgets('back from another tab goes to the first tab, not out',
      (tester) async {
    final controller = await boot();
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));

    final nav = controller.spec.nav;
    final logical = tester.view.physicalSize / tester.view.devicePixelRatio;
    await tester.tapAt(Offset(
      (1 + 0.5) * logical.width / nav.length,
      logical.height - 32,
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 1);

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    expect(calls.where((c) => c == 'SystemNavigator.pop'), isEmpty);
  });

  test('the double-press rule is still in the shell', () {
    final source = File('lib/app.dart').readAsStringSync();
    expect(source.contains('onPopInvokedWithResult'), isTrue,
        reason: 'the back button is not intercepted any more');
    expect(source.contains('SystemNavigator.pop'), isTrue,
        reason: 'the second press no longer leaves the app');
    expect(source.contains("t('exitConfirm')"), isTrue,
        reason: 'the warning is gone, so a press would leave silently');
    expect(source.contains('Duration(seconds: 2)'), isTrue,
        reason: 'the two-second window is gone');
  });
}
