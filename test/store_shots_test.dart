// Store-art captures, not regression goldens.
//
// Every frame is this app's own widget tree drawn at phone size and written
// straight to PNG through RepaintBoundary.toImage. Nothing is compared by the
// suite, so a plain `flutter test` writes nothing: the captures are rebuilt on
// purpose only.
//
//   flutter test --dart-define=CAPTURE_MODE=true test/store_shots_test.dart \
//     --plain-name "capture en"
//
// One test per language, because on Flutter 3.50.3 a second widget test in the
// same file can hang. Data is seeded through the same prefs keys the app reads,
// with the worked example turned off and its banner gone, so the frames show a
// household's own records rather than the app's example.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/app.dart';
import 'package:emergencybinder/core/theme.dart';
import 'package:emergencybinder/data/store.dart';
import 'package:emergencybinder/ui/library_page.dart';
import 'package:emergencybinder/ui/records_page.dart';
import 'package:emergencybinder/ui/profile_page.dart';
import 'package:emergencybinder/ui/record_editor.dart';
import 'package:emergencybinder/ui/signature_page.dart';

Map<String, Object?> _rec(String id, String document, String area,
        String location, String holder, String reviewed, String expires,
        bool done, String note) =>
    {
      'id': id,
      'document': document,
      'area': area,
      'location': location,
      'holder': holder,
      'reviewed': reviewed,
      'expires': expires,
      'done': done,
      'note': note,
    };

final _recordsEn = [
  _rec('r1', 'Passport', 'identity', 'Study, top drawer', 'Both of us',
      '2027-01-05', '2027-06-01', true, 'Renewed at the post office.'),
  _rec('r2', 'Insurance policy', 'insurance', 'Shared online folder',
      'Both of us', '2027-02-10', '2027-03-02', true, 'Policy number is on page one.'),
  _rec('r3', 'Will', 'property', "Solicitor's office", 'Our solicitor',
      '2027-04-01', '', true, 'Signed copy, witnessed last October.'),
  _rec('r4', 'Spare keys', 'property', 'Hall cupboard', 'Both of us',
      '2027-05-20', '', false, 'Two sets, one for the neighbour.'),
  _rec('r5', 'Bank accounts', 'money', 'Online, see the note', 'Both of us',
      '2027-01-15', '2027-01-15', true, 'Two current accounts, one savings.'),
  _rec('r6', 'Prescriptions', 'medical', 'Bathroom cabinet', 'Both of us',
      '2027-02-02', '2027-03-30', true, 'Repeat prescriptions at the pharmacy.'),
  _rec('r7', 'Email recovery codes', 'digital', 'Sealed envelope, safe', 'My brother',
      '2027-03-03', '2027-08-01', true, 'Printed, not on a phone.'),
  _rec('r8', 'Photo backup', 'digital', 'Cloud account', 'Both of us',
      '2027-04-04', '2027-02-08', false, 'Recovery code is in the safe.'),
];

final _recordsAr = [
  _rec('r1', 'جواز السفر', 'identity', 'درج المكتب، فوق', 'أنا وزوجتي',
      '2027-01-05', '2027-06-01', true, 'جُدّد في مكتب البريد.'),
  _rec('r2', 'بوليصة التأمين', 'insurance', 'المجلد المشترك على الإنترنت',
      'أنا وزوجتي', '2027-02-10', '2027-03-02', true, 'رقم البوليصة في الصفحة الأولى.'),
  _rec('r3', 'الوصية', 'property', 'مكتب المحامي', 'محامينا', '2027-04-01',
      '', true, 'نسخة موقّعة ومشهود عليها.'),
  _rec('r4', 'مفاتيح احتياطية', 'property', 'خزانة المدخل', 'أنا وزوجتي',
      '2027-05-20', '', false, 'مجموعتان، واحدة للجار.'),
  _rec('r5', 'الحسابات البنكية', 'money', 'عبر الإنترنت، انظر الملاحظة',
      'أنا وزوجتي', '2027-01-15', '2027-01-15', true, 'حسابان جاريان وحساب توفير.'),
  _rec('r6', 'الوصفات الطبية', 'medical', 'خزانة الحمام', 'أنا وزوجتي',
      '2027-02-02', '2027-03-30', true, 'الوصفات المتكررة في الصيدلية.'),
  _rec('r7', 'رموز استعادة البريد', 'digital', 'ظرف مغلق، الخزنة', 'أخي',
      '2027-03-03', '2027-08-01', true, 'مطبوعة، ليست على هاتف.'),
  _rec('r8', 'نسخة الصور الاحتياطية', 'digital', 'حساب سحابي', 'أنا وزوجتي',
      '2027-04-04', '2027-02-08', false, 'رمز الاستعادة في الخزنة.'),
];

/// Six of the eleven steps in "Start with five things" and two in "Money and
/// access": the checklist opens showing work already done and work still open,
/// not a row of untouched boxes.
const _tasks = <String, bool>{
  'a1t1': true,
  'a1t2': true,
  'a1t3': true,
  'a2t1': true,
  'a2t2': true,
  'a3t1': true,
  'a3t2': false,
  'b1t1': true,
  'b1t2': true,
  'b2t1': true,
  // The health and digital chapters too: a checklist that reads "0 of 7" on two
  // of the four cards on screen looks like an app nobody has opened, which is the
  // one thing a store frame must not say.
  'c1t1': true,
  'c1t2': true,
  'c1t3': true,
  'c2t1': true,
  'd1t1': true,
  'd1t2': true,
  // Every later chapter too, one step each: the library frame lists them all,
  // and a chapter nobody has started reads "0 of 7" beside the ones in
  // progress. One ticked step per chapter is the smallest honest seed.
  'e1t1': true,
  'mp1-1': true,
  'f1-1': true,
  'nt1-1': true,
  'oth1s1': true,
  'aft1s1': true,
  'dr1s1': true,
};

const _profileEn = <String, String>{
  'household': 'Me, my wife, two children (9 and 6).',
  // A fixture string here is product copy: whatever the harness types into a
  // field is what the frame shows. The household's numbers were in this table
  // long after the app's own seed dropped them, and the frame carried them. No
  // string in this file may look like a person's number, in either language.
  'firstCall': 'Wife, number saved',
  'secondCall': 'My brother, number saved',
  'doctor': 'Dr Aydin, family practice, Kadikoy',
  'conditions': 'Blood pressure tablets, morning and night.',
  'school': 'Primary school, 8:30 to 15:00',
  'binder': 'Blue folder, study, second shelf',
  'safe': 'Under the bed, key in the kitchen drawer',
  'will': "Solicitor's office, signed copy at home",
  'insurance': 'Home and car with the same insurer',
  'bank': 'Two current accounts, one savings',
  'digital': 'Password book in the safe',
  'utilities': 'Electricity and water on one bill',
  'shutoff': 'Water under the kitchen sink, gas on the balcony',
  'alarm': 'Alarm code written on the binder page',
  'pets': 'One cat, fed twice a day',
  'help': 'Cleaner on Thursdays',
};

const _profileAr = <String, String>{
  'household': 'أنا وزوجتي وطفلان (9 و6 سنوات).',
  // No phone number in the seed, in either language: a store image is public and
  // a household number in one is a real number on a listing. Masking it in the
  // crop would leave the next re-shoot free to put it back, so the seed itself
  // carries none.
  'firstCall': 'زوجتي، الرقم محفوظ',
  'secondCall': 'أخي، الرقم محفوظ',
  'doctor': 'د. أيدن، عيادة الأسرة، قاضي كوي',
  'conditions': 'حبوب ضغط، صباحاً ومساءً.',
  'school': 'المدرسة الابتدائية، 8:30 إلى 15:00',
  'binder': 'المجلد الأزرق، المكتب، الرف الثاني',
  'safe': 'تحت السرير، والمفتاح في درج المطبخ',
  'wills': 'مكتب المحامي، ونسخة موقّعة في البيت',
  'will': 'مكتب المحامي، ونسخة موقّعة في البيت',
  'insurance': 'البيت والسيارة عند نفس الشركة',
  'bank': 'حسابان جاريان وحساب توفير',
  'digital': 'دفتر كلمات المرور في الخزنة',
  'utilities': 'الكهرباء والماء في فاتورة واحدة',
  'shutoff': 'الماء تحت حوض المطبخ، والغاز في الشرفة',
  'alarm': 'رمز الإنذار مكتوب في صفحة المجلد',
  'pets': 'قطة واحدة، تُطعم مرتين في اليوم',
  'help': 'عاملة التنظيف أيام الخميس',
};

/// Which pass this run is: the default capture dir, or the Play one. A Play
/// frame must show the app laid out for a 9:16 phone, so Play is shot as its own
/// pass rather than composed from the 6.7-inch captures.
const _captureSubdir =
    String.fromEnvironment('CAPTURE_SUBDIR', defaultValue: 'captures');
const _shotSize = String.fromEnvironment('SHOT_SIZE', defaultValue: '');

/// The physical size for this pass: the documented default, or SHOT_SIZE.
Size _physicalSize() {
  if (_shotSize.isEmpty) return const Size(390 * 3, 844 * 3);
  final parts = _shotSize.split('x');
  return Size(double.parse(parts[0]), double.parse(parts[1]));
}

/// Where the frames go: the first ancestor holding a store/ directory.
String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/$_captureSubdir';
    d = d.parent;
  }
  return 'store/$_captureSubdir';
}

/// The app bundles Almarai for Arabic and Noto Sans for Latin, and the test
/// engine starts with neither, so both are loaded from the repo's own asset
/// folder. MaterialIcons comes from the SDK that is running this test.
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final families = <String, List<String>>{
    'Almarai': [
      'assets/fonts/almarai/Almarai-Regular.ttf',
      'assets/fonts/almarai/Almarai-Bold.ttf',
      'assets/fonts/almarai/Almarai-ExtraBold.ttf',
    ],
    'Noto Sans': [
      'assets/fonts/noto/NotoSans-Regular.ttf',
      'assets/fonts/noto/NotoSans-Bold.ttf',
    ],
    // A tick drawn in a sentence is not in either app font; DejaVu rides along
    // as the fallback so the frame does not ship a box where the phone shows a
    // tick. Nothing about the app changes.
    'DejaVu Sans': ['/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'],
    'MaterialIcons': [
      if (root != null && root.isNotEmpty)
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    var loaded = 0;
    for (final path in entry.value) {
      final file = File(path);
      if (!file.existsSync()) continue;
      loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      loaded++;
    }
    if (loaded > 0) await loader.load();
  }
}

const _sheetEn = <String, String>{
  'household': 'Me, my wife, two children (9 and 6).',
  // No number in the seed: see _profileAr above.
  'call1': 'Wife, number saved',
  'call2': 'My brother, number saved',
  'meds': 'Blood pressure, one tablet in the morning. Allergy to penicillin.',
  'papers': 'Blue folder in the study, second shelf.',
  'copy': 'My brother has a copy of the keys and the papers.',
};

const _sheetAr = <String, String>{
  'household': 'أنا وزوجتي وولدان، 9 و6 سنوات.',
  'call1': 'زوجتي، الرقم محفوظ',
  'call2': 'أخي، الرقم محفوظ',
  'meds': 'ضغط، حبة صباحًا. حساسية من البنسلين.',
  'papers': 'ملف أزرق في المكتب، الدور الثاني.',
  'copy': 'أخي عنده نسخة من المفاتيح والأوراق.',
};

const _captureMode = bool.fromEnvironment('CAPTURE_MODE');

/// The app strings the capture script finds widgets by, in one table keyed by
/// language. A finder that hard-codes the English string treats English as the
/// real language and the other as a variant: the Arabic pass then finds nothing
/// and fails at the end of a run, after the English has already captured. The
/// same mistake in the capture naming would be a file with no language token,
/// so every localized lookup comes through here and takes the language of the
/// pass it is running in.
const _strings = <String, Map<String, String>>{
  'en': {'expiringTitle': 'Expiring next'},
  'ar': {'expiringTitle': 'ينتهي قريباً'},
};

String _str(String lang, String key) {
  final row = _strings[lang];
  if (row == null || row[key] == null) {
    throw StateError('no $key string for $lang: add it to _strings');
  }
  return row[key]!;
}

Future<AppController> _boot({required bool arabic}) async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'language': arabic ? 'ar' : 'en',
    'records': jsonEncode(arabic ? _recordsAr : _recordsEn),
    'tasks': jsonEncode(_tasks),
    'profile': jsonEncode(arabic ? _profileAr : _profileEn),
    'example_seeded': true,
    'example_active': false,
  });
  return AppController.load();
}

void main() {
  setUpAll(() async {
    // A plain `flutter test` must never write into tracked store art.
    if (!_captureMode) return;
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  for (final arabic in [false, true]) {
    final lang = arabic ? 'ar' : 'en';
    testWidgets('capture $lang', (tester) async {
      // flutter_test paints every shadow as a solid black shape, which turns a
      // raised card into a black ring. The flag is read at paint time.
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);

      tester.view.physicalSize = _physicalSize();
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final controller = await _boot(arabic: arabic);
      final key = GlobalKey();

      // Framework assertions that a screen raises while it is drawn are logged
      // and drained: this file writes pictures, it does not police the app.
      // Anything they say about a frame shows up when the frame is looked at.
      void drain() {
        for (Object? e = tester.takeException();
            e != null;
            e = tester.takeException()) {
          debugPrint('drawn with: $e');
        }
      }

      Future<void> shot(String name) async {
        await tester.pump(const Duration(milliseconds: 400));
        drain();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 3.0);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('${captureDir()}/${lang}_$name.png');
          file.writeAsBytesSync(bytes!.buffer.asUint8List());
          // A capture that wrote nothing is not a frame. Saying so here is what
          // makes this file a store shot that checks its own work rather than
          // one that can pass having drawn nothing.
          expect(file.existsSync(), isTrue,
              reason: 'the frame ${file.path} was not written');
          expect(file.lengthSync(), greaterThan(1000),
              reason: 'the frame ${file.path} is empty');
          image.dispose();
        });
        // Tree evidence beside the frame, written only after the PNG above
        // was rewritten by this same run. The PNG is always overwritten -
        // never skipped because a file already exists - so a stale capture
        // can never sit beside fresh evidence claiming it is current.
        final texts = <String>{};
        var root = '';
        var errorWidget = false;
        void walk(Element element) {
          final type = element.widget.runtimeType.toString();
          if (root.isEmpty &&
              (type == 'RoidApp' || type == 'AppScope' || type == 'MaterialApp')) {
            root = type;
          }
          if (type == 'ErrorWidget') errorWidget = true;
          final widget = element.widget;
          String? text;
          if (widget is Text) text = widget.data;
          if (widget is RichText) text = widget.text.toPlainText();
          final clean = text?.replaceAll(RegExp(r'\s+'), ' ').trim();
          if (clean != null && clean.isNotEmpty) texts.add(clean);
          element.visitChildren(walk);
        }

        key.currentContext!.visitChildElements(walk);
        File('${captureDir()}/tree-${lang}_$name.txt').writeAsStringSync([
          'frame: ${lang}_$name.png',
          'root: $root',
          'route: /$name',
          'error-widget: ${errorWidget ? 'present' : 'absent'}',
          for (final text in texts.take(80)) 'text: $text',
          '',
        ].join('\n'));
      }

      Future<void> pumpPage(Widget page) async {
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: AppScope(
              controller: controller,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.build(controller.spec, Brightness.light,
                        arabic: controller.arabic)
                    .copyWith(
                  textTheme: AppTheme.build(controller.spec, Brightness.light,
                          arabic: controller.arabic)
                      .textTheme
                      .apply(fontFamilyFallback: const [
                    'DejaVu Sans',
                  ]),
                ),
                locale: Locale(arabic ? 'ar' : 'en'),
                home: page,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        drain();
      }

      await tester.pumpWidget(
        RepaintBoundary(key: key, child: RoidApp(controller: controller)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      drain();

      await shot('home');

      // One question, the way a stranger first meets it: the wizard's first step,
      // where «ليس الآن» sits beside «التالي» at the same weight.
      await tester.tap(find.byType(FilledButton).first);
      await tester.pump(const Duration(milliseconds: 400));
      drain();
      await shot('question');

      // Steps two to five as their own frames: ten different real screens per
      // language cannot come from the first question alone. Each step is
      // filled before it is shot, so no frame is a blank form; the two call
      // boxes carry names only, never a phone number as text on a store
      // frame.
      final wizardAnswers = arabic
          ? const <List<String>>[
              ['زوجتي', 'أخي'],
              ['ضغط، حبة صباحًا. حساسية من البنسلين.'],
              ['ملف أزرق في المكتب، الدور الثاني.'],
              ['أخي عنده نسخة من المفاتيح والأوراق.'],
            ]
          : const <List<String>>[
              ['My wife', 'My brother'],
              ['Blood pressure, one tablet in the morning. Allergy to penicillin.'],
              ['Blue folder in the study, second shelf.'],
              ['My brother has a copy of the keys and the papers.'],
            ];
      for (var step = 2; step <= 5; step++) {
        await tester.tap(find.byType(FilledButton).first);
        await tester.pump(const Duration(milliseconds: 400));
        drain();
        final fields = find.byType(TextField);
        for (var i = 0; i < wizardAnswers[step - 2].length; i++) {
          await tester.enterText(fields.at(i), wizardAnswers[step - 2][i]);
        }
        await tester.pump(const Duration(milliseconds: 300));
        drain();
        await shot('question$step');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        RepaintBoundary(key: key, child: RoidApp(controller: controller)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      drain();

      // The sheet itself, with the five answers in it: the page the app exists to
      // produce, captured from the widget tree rather than drawn.
      SharedPreferences.setMockInitialValues({
        'language': arabic ? 'ar' : 'en',
        'records': jsonEncode(arabic ? _recordsAr : _recordsEn),
        'tasks': jsonEncode(_tasks),
        'profile': jsonEncode(arabic ? _profileAr : _profileEn),
        'example_seeded': true,
        'example_active': false,
        'sheet_v1': jsonEncode(<String, dynamic>{
          'answers': arabic ? _sheetAr : _sheetEn,
          'updatedAt': '2026-12-30T20:00:00.000',
        }),
      });
      final sheetController = await AppController.load();
      // Dispose the first tree first: a second RoidApp at the same position
      // reuses the screen's State, so its initState never runs again and the
      // seeded sheet is never read.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        RepaintBoundary(key: key, child: RoidApp(controller: sheetController)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      drain();
      await shot('sheet');

      final nav = controller.spec.nav;
      for (var i = 0; i < nav.length; i++) {
        // The nav bar is laid out right to left in Arabic, so the same pixel is
        // a different page: count from the other end or every Arabic frame is
        // filed under the English page's name.
        final slot = arabic ? nav.length - 1 - i : i;
        // Placed against the view's own logical size: pinned to 390x844 the tap
        // landed below a 360x640 Play screen, hit nothing, and every Play capture
        // came back as the home screen.
        final logical = tester.view.physicalSize / tester.view.devicePixelRatio;
        final x = (slot + 0.5) * logical.width / nav.length;
        await tester.tapAt(Offset(x, logical.height - 32));
        await tester.pump(const Duration(milliseconds: 400));
        await shot(nav[i]);
      }

      // The first chapter open with its first item expanded: the checklist is
      // where progress is visible, and a row of collapsed rows shows none.
      final chapter = controller.content.chapters.first;
      await pumpPage(ChapterPage(chapter: chapter));
      await tester.tap(find.text(chapter.items.first.title(arabic)));
      await tester.pump(const Duration(milliseconds: 400));
      drain();
      await shot('chapter');

      if (controller.spec.profile != null) {
        await pumpPage(const ProfilePage());
        await shot('profile');
      }

      // Two screens are taller than a phone: the documents list runs past the
      // bottom of the page, and the household page's first card is longer than
      // the screen. A frame of either needs a window that ends under a card, so
      // the page is scrolled and the whole page is kept: the card's closing
      // border and the paper below it are what the crop lands on.
      await pumpPage(const RecordsPage());
      // A drag lands wherever the pixels fall, and on this page it moved
      // nothing: records_b came back as the same picture as records, which put
      // one screen in two slots. What this frame is for is the rows past the
      // bottom of an unscrolled page, so the list's own end is set, not flung.
      final recordsScroll = tester
          .state<ScrollableState>(find
              .descendant(
                  of: find.byType(RecordsPage),
                  matching: find.byType(Scrollable))
              .first)
          .position;
      // ignore: avoid_print
      print('records_b: maxScrollExtent ${recordsScroll.maxScrollExtent}');
      recordsScroll.jumpTo(recordsScroll.maxScrollExtent);
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('records_b');

      await pumpPage(const ProfilePage());
      await tester.drag(find.byType(ListView).first, const Offset(0, -520));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('profile_b');

      // The first question of the editor: the one screen that shows the app
      // asking rather than listing. The field is filled, because an empty box
      // under "What is the document?" is a frame of a form nobody has touched.
      await pumpPage(const RecordEditorPage());
      await tester.enterText(find.byType(TextField).first, 'Life insurance policy');
      await tester.pump(const Duration(milliseconds: 300));
      drain();
      await shot('editor');

      // The start-here page scrolled to its expiry card: the question this app
      // exists to answer, and a different screen from the same page's top.
      await pumpPage(const SignaturePage());
      await tester.drag(find.byType(ListView).first, const Offset(0, -430));
      await tester.pump(const Duration(milliseconds: 500));
      // A drag lands wherever the pixels fall, and in English it left the lower
      // half of a line sitting on the card's top edge. The expiry card is aligned
      // near the top of the viewport instead, so the frame opens on a whole card
      // rather than on a slice of one, in both languages. The heading is
      // localized; the table holds it per language.
      //
      // Five per cent, not zero: alignment 0.0 puts the text box's top on the
      // viewport's top edge, and Arabic's ascenders and hamza sit above that box,
      // so the Arabic capture started inside the heading while the English one
      // did not. The margin is the space those marks need, in both languages.
      await Scrollable.ensureVisible(
          tester.element(find.text(_str(lang, 'expiringTitle'))),
          alignment: 0.05, duration: Duration.zero);
      await tester.pump(const Duration(milliseconds: 300));
      drain();
      await shot('signature_b');

      await tester.pumpWidget(const SizedBox.shrink());
    },
        // Declared, not returned from: the run reports a skipped capture rather
        // than a green test that drew nothing.
        skip: !_captureMode,
        timeout: const Timeout(Duration(seconds: 90)));
  }
}
