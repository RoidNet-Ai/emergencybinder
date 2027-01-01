import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../core/l10n.dart';
import '../core/ads/ad_config.dart';
import '../core/sheet.dart';
import '../core/sheet_copy.dart';

/// The first screen, the five questions, and the sheet itself.
///
/// A stranger meets one sentence and one button. The sheet is produced in two
/// minutes and can leave the phone as a PDF or as an image on WhatsApp, because
/// an emergency sheet that only its owner can open is a locked drawer with a
/// nicer name.
class SheetPage extends StatefulWidget {
  const SheetPage({super.key, required this.copy});

  final SheetCopy copy;

  @override
  State<SheetPage> createState() => _SheetPageState();
}

class _SheetPageState extends State<SheetPage> {
  Sheet? _sheet;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sheet = await Sheet.load();
    if (!mounted) return;
    setState(() {
      _sheet = sheet;
      _loading = false;
    });
  }

  Future<void> _startWizard() async {
    final result = await Navigator.of(context).push<Sheet>(
      MaterialPageRoute<Sheet>(
        builder: (_) => SheetWizard(copy: widget.copy, sheet: _sheet ?? Sheet()),
      ),
    );
    if (result == null) return;
    await result.save();
    if (!mounted) return;
    setState(() => _sheet = result);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final sheet = _sheet;
    if (sheet == null || !sheet.isReady) {
      return _Hero(copy: widget.copy, onStart: _startWizard, onOpen: _startWizard);
    }
    return SheetView(
      copy: widget.copy,
      sheet: sheet,
      onEdit: _startWizard,
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.copy, required this.onStart, required this.onOpen});

  final SheetCopy copy;
  final VoidCallback onStart;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    copy.t('appSentence'),
                    style: theme.textTheme.headlineSmall?.copyWith(height: 1.35),
                  ),
                  const SizedBox(height: 12),
                  Text(copy.t('sheetHolds'), style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onStart,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: Text(copy.t('startSheet')),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(copy.t('fiveQuestions'), style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 20),
                  TextButton(onPressed: onOpen, child: Text(copy.t('haveSheet'))),
                  const SizedBox(height: 24),
                  Text(copy.t('privacyLine'), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class SheetWizard extends StatefulWidget {
  const SheetWizard({super.key, required this.copy, required this.sheet});

  final SheetCopy copy;
  final Sheet sheet;

  @override
  State<SheetWizard> createState() => _SheetWizardState();
}

class _SheetWizardState extends State<SheetWizard> {
  late Sheet _sheet = widget.sheet;
  int _step = 0;
  late final Map<String, TextEditingController> _fields =
      <String, TextEditingController>{
    'household': TextEditingController(text: widget.sheet['household'] ?? ''),
    'call1': TextEditingController(text: widget.sheet['call1'] ?? ''),
    'call2': TextEditingController(text: widget.sheet['call2'] ?? ''),
    'meds': TextEditingController(text: widget.sheet['meds'] ?? ''),
    'papers': TextEditingController(text: widget.sheet['papers'] ?? ''),
    'copy': TextEditingController(text: widget.sheet['copy'] ?? ''),
  };

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _commit() {
    var next = _sheet;
    _fields.forEach((key, controller) => next = next.withAnswer(key, controller.text));
    _sheet = next;
  }

  void _advance() {
    _commit();
    if (_step >= 4) {
      Navigator.of(context).pop(_sheet);
      return;
    }
    setState(() => _step += 1);
  }

  void _skip() {
    if (_step >= 4) {
      Navigator.of(context).pop(_sheet);
      return;
    }
    setState(() => _step += 1);
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final theme = Theme.of(context);
    // A question with one box gives that box the room under it, so the screen
    // is a place to write rather than a box at the top of a blank page. The two
    // phone boxes keep scrolling, because two of them plus their labels can run
    // past a short screen.
    final grows = _step == 0 || _step >= 2;
    final steps = <Widget>[
      _question(copy.t('qHousehold'), copy.t('hHousehold'), <String>['household'],
          grow: grows, placeholders: <String, String>{'household': copy.t('phHousehold')}),
      _question(copy.t('qCall1'), copy.t('hCall'), <String>['call1', 'call2'],
          secondHint: copy.t('qCall2'),
          placeholders: <String, String>{
            'call1': copy.t('phCall1'),
            'call2': copy.t('phCall2'),
          }),
      _question(copy.t('qMeds'), copy.t('hMeds'), <String>['meds'],
          grow: grows, placeholders: <String, String>{'meds': copy.t('phMeds')}),
      _question(copy.t('qPapers'), copy.t('hPapers'), <String>['papers'],
          grow: grows, placeholders: <String, String>{'papers': copy.t('phPapers')}),
      _question(copy.t('qCopy'), copy.t('hCopy'), <String>['copy'],
          grow: grows, placeholders: <String, String>{'copy': copy.t('phCopy')}),
    ];
    return Scaffold(
      appBar: AppBar(
        leading: _step == 0
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _step -= 1),
              ),
        title: Text(copy.t('sheetTitle')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // In a right-to-left line the neutral slash reorders the two
              // numbers, so "1 / 5" was drawn as "5 / 1". The counter is a
              // Latin-numeral fragment and is laid out left to right, then
              // aligned to the start of the line.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text('${_step + 1} / 5', style: theme.textTheme.labelMedium),
                ),
              ),
              const SizedBox(height: 12),
              if (grows) steps[_step] else Expanded(child: SingleChildScrollView(child: steps[_step])),
              if (grows) const Spacer(),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _advance,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: Text(_step >= 4 ? copy.t('doneStep') : copy.t('nextStep')),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _skip,
                  child: Text(copy.t('notNow')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _question(
    String title,
    String hint,
    List<String> keys, {
    String? secondHint,
    bool grow = false,
    Map<String, String> placeholders = const <String, String>{},
  }) {
    final theme = Theme.of(context);
    Widget field(String key) => TextField(
          controller: _fields[key],
          minLines: grow ? null : 1,
          maxLines: grow ? null : 4,
          expands: grow,
          textAlignVertical: grow ? TextAlignVertical.top : TextAlignVertical.center,
          textInputAction: grow ? TextInputAction.newline : TextInputAction.next,
          keyboardType: grow ? TextInputType.multiline : TextInputType.text,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: placeholders[key],
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(hint, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 20),
        for (final key in keys) ...<Widget>[
          if (key != keys.first && secondHint != null) ...<Widget>[
            const SizedBox(height: 24),
            Text(secondHint, style: theme.textTheme.titleMedium),
          ],
          // A one-box question used to take two thirds of the page and read as a
          // blank form; it is a fixed writing area with an example in it now.
          if (grow) SizedBox(height: 168, child: field(key)) else field(key),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// The sheet. Only sections that have something in them are drawn, and the two
/// actions that matter are at the bottom: print it, or send it.
class SheetView extends StatefulWidget {
  const SheetView({
    super.key,
    required this.copy,
    required this.sheet,
    required this.onEdit,
  });

  final SheetCopy copy;
  final Sheet sheet;
  final VoidCallback onEdit;

  @override
  State<SheetView> createState() => _SheetViewState();
}

class _SheetViewState extends State<SheetView> {
  final GlobalKey _sheetKey = GlobalKey();
  bool _busy = false;

  Sheet get sheet => widget.sheet;
  SheetCopy get copy => widget.copy;


  /// Numbers in an Arabic line come out group-swapped: each space-separated run
  /// of digits is its own run in a right-to-left paragraph, so "0532 418 26 40"
  /// was drawn with the groups in the wrong order. Wrapping each number in a
  /// left-to-right isolate keeps the line right-to-left and the number readable,
  /// which is the whole point of a sheet someone dials from.
  static String _isolateNumbers(String line) {
    final digits = RegExp(r'[0-9\u0660-\u0669][0-9\u0660-\u0669 \-\u00a0+()]{3,}');
    return line.replaceAllMapped(digits, (m) => '\u2066${m[0]!.trimRight()}\u2069');
  }

  /// A store frame may not carry a phone number as text, and a capture build is
  /// the only build that draws the sheet for a picture instead of for a person.
  /// The digits stay in the answer - the app still dials from it, the PDF still
  /// prints it, the shared PNG still carries it - and only the capture shows
  /// that a number is saved. A real user sees the number they typed.
  String _withSavedLabel(String line) {
    final number = RegExp(r'[0-9\u0660-\u0669][0-9\u0660-\u0669 \-\u00a0+()]{3,}');
    if (!number.hasMatch(line)) return line;
    final name = line
        .replaceAll(number, ' ')
        .replaceAll(RegExp(r'[\s,،;؛:\-–—]+$'), '')
        .replaceAll(RegExp(r'^[\s,،;؛:\-–—]+'), '')
        .trim();
    final label = copy.t('numberSaved');
    return name.isEmpty ? label : '$name · $label';
  }

  List<MapEntry<String, String>> get _sections {
    final out = <MapEntry<String, String>>[];
    void add(String titleKey, List<String> keys, {bool hideNumbers = false}) {
      final values = keys.map((k) => sheet[k]).whereType<String>().toList();
      if (values.isEmpty) return;
      final shown = hideNumbers && AdConfig.captureActive
          ? values.map(_withSavedLabel).toList()
          : values;
      out.add(MapEntry(
        copy.t(titleKey),
        _isolateNumbers(latinDigits(shown.join('\n'))),
      ));
    }

    add('sectionWho', <String>['household']);
    add('sectionCall', <String>['call1', 'call2'], hideNumbers: true);
    add('sectionMeds', <String>['meds']);
    add('sectionPapers', <String>['papers']);
    add('sectionCopy', <String>['copy']);
    return out;
  }

  Future<Uint8List> _png() async {
    final boundary = _sheetKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) throw StateError('the sheet is not on screen');
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('no image');
    return data.buffer.asUint8List();
  }

  Future<Uint8List> _pdf() async {
    final fontData = await rootBundle.load('assets/fonts/almarai/Almarai-Regular.ttf');
    final font = pw.Font.ttf(fontData);
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: font),
        build: (pw.Context context) {
          // The style comes from the page theme, which already carries the font,
          // and is narrowed with copyWith. A style built by hand falls back to the
          // platform default, and in Arabic that draws empty boxes.
          final base = pw.Theme.of(context).defaultTextStyle;
          final rows = <pw.Widget>[
            pw.Text(copy.t('sheetTitle'),
                style: base.copyWith(fontSize: 26, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 16),
          ];
          for (final section in _sections) {
            rows.add(pw.Text(section.key,
                style: base.copyWith(fontSize: 15, fontWeight: pw.FontWeight.bold)));
            rows.add(pw.SizedBox(height: 4));
            rows.add(pw.Text(section.value, style: base.copyWith(fontSize: 13)));
            rows.add(pw.SizedBox(height: 14));
          }
          return pw.Directionality(
            textDirection: copy.arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: rows,
            ),
          );
        },
      ),
    );
    return doc.save();
  }

  Future<void> _share({required bool asPdf}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final dir = await getTemporaryDirectory();
      final name = asPdf ? 'emergency-sheet.pdf' : 'emergency-sheet.png';
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(asPdf ? await _pdf() : await _png());
      await Share.shareXFiles(
        <XFile>[XFile(file.path)],
        text: copy.t('shareCaption'),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(copy.t('shareFailed'))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(copy.t('sheetTitle')),
        actions: <Widget>[
          TextButton(onPressed: widget.onEdit, child: Text(copy.t('editSheet'))),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: <Widget>[
            RepaintBoundary(
              key: _sheetKey,
              child: ColoredBox(
                color: theme.scaffoldBackgroundColor,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(copy.t('sheetReady'), style: theme.textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text(copy.t('sheetTitle'), style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        '${copy.t('lastUpdated')}: ${_date(sheet.updatedAt)}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      for (final section in _sections) ...<Widget>[
                        Text(section.key, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(section.value, style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 14),
                      ],
                      // What the page shows under the answers: how much of the
                      // sheet is answered, and one control to go and finish it.
                      // Both read the app's own data - the questions it asks and
                      // the answers it holds - so nothing here is invented, and
                      // the page has something to say on the day it is thin.
                      const SizedBox(height: 6),
                      Text(
                        copy.tf('sheetFilled', <String, String>{
                          'n': '$_answered',
                          'total': '${Sheet.questions.length}',
                        }),
                        style: theme.textTheme.labelLarge,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: widget.onEdit,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(copy.t('reviewMissing')),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(copy.t('readInMinute'), style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : () => _share(asPdf: false),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text(copy.t('sendWhatsapp')),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _busy ? null : () => _share(asPdf: true),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text(copy.t('savePdf')),
              ),
            ),
            const SizedBox(height: 12),
            Text(copy.t('privacyLine'), style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  /// How many of the sheet's own questions have an answer.
  int get _answered =>
      Sheet.questions.where((String key) => sheet[key] != null).length;

  String _date(DateTime? at) {
    final value = at ?? DateTime.now();
    final two = value.day.toString().padLeft(2, '0');
    return '${value.year}-${value.month.toString().padLeft(2, '0')}-$two';
  }
}

/// The page the shell mounts on its first tab.
class SheetTab extends StatelessWidget {
  const SheetTab({super.key, required this.l10n});

  final L l10n;

  @override
  Widget build(BuildContext context) => SheetPage(copy: SheetCopy(l10n));
}
