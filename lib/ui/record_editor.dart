import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/ads/ad_gate.dart';
import '../core/theme.dart';
import '../data/spec.dart';
import '../data/store.dart';

/// Adding a document, one question at a time.
///
/// A form of eight fields is a form nobody finishes on the first evening. This
/// asks one thing per page, in the order a person can answer them, and shows
/// where they are: step two of eight. The last page is the answers, so a wrong
/// one is caught before it is saved.
class RecordEditorPage extends StatefulWidget {
  const RecordEditorPage({super.key, this.record});
  final Map<String, dynamic>? record;

  @override
  State<RecordEditorPage> createState() => _RecordEditorPageState();
}

class _RecordEditorPageState extends State<RecordEditorPage> {
  final Map<String, TextEditingController> _text = {};
  final Map<String, dynamic> _values = {};
  final PageController _pages = PageController();
  int _step = 0;
  bool _saving = false;
  bool _initialised = false;

  bool get _isNew => widget.record == null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final record = widget.record;
    final spec = AppScope.of(context).spec;
    for (final field in spec.fields) {
      final initial = record?[field.id];
      if (field.isNumber || field.type == 'text' || field.type == 'note') {
        _text[field.id] =
            TextEditingController(text: initial == null ? '' : '$initial');
      } else if (field.isDate) {
        _values[field.id] = initial;
      } else if (field.isChoice) {
        _values[field.id] = initial ??
            (field.options.isNotEmpty ? field.options.first.id : null);
      } else if (field.isBool) {
        _values[field.id] = initial == true;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _text.values) {
      controller.dispose();
    }
    _pages.dispose();
    super.dispose();
  }

  List<FieldSpec> get _fields => AppScope.of(context).spec.fields;

  Future<void> _pickDate(FieldSpec field) async {
    final now = DateTime.now();
    final initial = parseDate(_values[field.id]) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 30),
      lastDate: DateTime(now.year + 30),
    );
    if (picked != null) setState(() => _values[field.id] = isoDate(picked));
  }

  bool _answered(FieldSpec field) {
    if (!field.required) return true;
    if (field.type == 'text' || field.type == 'note' || field.isNumber) {
      return (_text[field.id]?.text.trim() ?? '').isNotEmpty;
    }
    if (field.isChoice) return _values[field.id] != null;
    return true;
  }

  void _next() {
    final fields = _fields;
    if (_step < fields.length && !_answered(fields[_step])) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(AppScope.of(context).strings.t('requiredField'))));
      return;
    }
    if (_step < fields.length) {
      _pages.nextPage(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    } else {
      _save();
    }
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).pop();
      return;
    }
    _pages.previousPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  Future<void> _save() async {
    final c = AppScope.of(context);
    final s = c.strings;
    setState(() => _saving = true);
    // Editing the worked example is not editing it in place: the example stays
    // as it was, and what the person typed becomes their own record with its own
    // id. Otherwise Clear would wipe their work, or the example would silently
    // turn into a record they did not make.
    final fromExample =
        widget.record != null && AppController.isExampleRecord(widget.record!);
    final record = <String, dynamic>{
      ...?widget.record,
      if (fromExample) ...{
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
      } else
        'id': widget.record?['id'] ??
            DateTime.now().microsecondsSinceEpoch.toString(),
      'createdAt': widget.record?['createdAt'] ?? DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
    if (fromExample) record.remove('example');
    for (final field in c.spec.fields) {
      if (field.isNumber) {
        final raw = _text[field.id]?.text.trim() ?? '';
        record[field.id] = raw.isEmpty ? null : num.tryParse(raw);
      } else if (field.type == 'text' || field.type == 'note') {
        record[field.id] = _text[field.id]?.text.trim() ?? '';
      } else {
        record[field.id] = _values[field.id];
      }
    }
    await c.saveRecord(record);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.t('saved'))),
    );
    // The interstitial sits at the break after a save, never mid-question.
    await AdGate.onRecordSaved();
  }

  Future<void> _delete() async {
    final c = AppScope.of(context);
    final s = c.strings;
    final id = widget.record?['id'];
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.t('deleteTitle')),
        content: Text(s.t('deleteBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.t('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await c.deleteRecord('$id');
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final fields = _fields;
    final total = fields.length + 1;
    final onSummary = _step >= fields.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? s.t('addRecord') : s.t('editRecord')),
        actions: [
          if (!_isNew)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: s.t('delete'),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('stepOf', {'i': '${_step + 1}', 'n': '$total'}),
                    style: theme.textTheme.labelMedium?.copyWith(color: p.inkSoft),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / total,
                      minHeight: 6,
                      backgroundColor: p.cardDeep,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _step = i),
                itemCount: total,
                itemBuilder: (context, index) {
                  if (index >= fields.length) return _summary(context, c, fields);
                  return _question(context, c, fields[index], index == 0);
                },
              ),
            ),
            if (!_isNew)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: OutlinedButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(s.t('delete')),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : _back,
                      child: Text(s.t('backStep')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _saving ? null : _next,
                      child: Text(onSummary ? s.t('wizardSave') : s.t('nextStep')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _question(
    BuildContext context,
    AppController c,
    FieldSpec field,
    bool first,
  ) {
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        Text(field.label(c.arabic), style: theme.textTheme.headlineSmall),
        if (field.hint(c.arabic).isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            field.hint(c.arabic),
            style: theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft),
          ),
        ],
        if (first && _isNew) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.edit_outlined, size: 20, color: p.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    c.strings.t('editHint'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        _input(context, c, field),
      ],
    );
  }

  Widget _input(BuildContext context, AppController c, FieldSpec field) {
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);

    if (field.isBool) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          c.strings.t('yes'),
          style: theme.textTheme.titleLarge,
        ),
        value: _values[field.id] == true,
        onChanged: (value) => setState(() => _values[field.id] = value),
      );
    }

    if (field.isDate) {
      final date = parseDate(_values[field.id]);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: () => _pickDate(field),
            icon: const Icon(Icons.calendar_today_outlined, size: 20),
            label: Text(
              date == null ? c.strings.t('pickDate') : formatDate(date, c.arabic),
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (date != null)
            TextButton(
              onPressed: () => setState(() => _values[field.id] = null),
              child: Text(c.strings.t('clearField')),
            ),
        ],
      );
    }

    if (field.isChoice) {
      return Column(
        children: [
          for (final option in field.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _values[field.id] = option.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  decoration: BoxDecoration(
                    color: _values[field.id] == option.id ? p.primarySoft : p.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _values[field.id] == option.id ? p.primary : p.line,
                      width: _values[field.id] == option.id ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label(c.arabic),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (_values[field.id] == option.id)
                        Icon(Icons.check_circle, color: p.primary, size: 22),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    }

    if (field.type == 'note') {
      return TextField(
        controller: _text[field.id],
        maxLines: 6,
        autofocus: true,
        style: theme.textTheme.bodyLarge,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      );
    }

    return TextField(
      controller: _text[field.id],
      autofocus: true,
      keyboardType: field.isNumber ? TextInputType.number : TextInputType.text,
      textInputAction: TextInputAction.next,
      style: theme.textTheme.titleLarge,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        suffixText: field.unit(c.arabic).isEmpty ? null : field.unit(c.arabic),
        prefixText: field.isMoney ? currencySymbols[c.currency] : null,
      ),
    );
  }

  Widget _summary(BuildContext context, AppController c, List<FieldSpec> fields) {
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        Text(c.strings.t('summaryTitle'), style: theme.textTheme.headlineSmall),
        const SizedBox(height: 14),
        for (final field in fields)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.label(c.arabic),
                  style: theme.textTheme.labelMedium?.copyWith(color: p.inkSoft),
                ),
                const SizedBox(height: 2),
                Text(_answer(c, field), style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text(
          c.strings.t('storedOnPhone'),
          style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
        ),
      ],
    );
  }

  String _answer(AppController c, FieldSpec field) {
    if (field.isBool) {
      return _values[field.id] == true ? c.strings.t('yes') : c.strings.t('no');
    }
    if (field.isChoice) {
      final raw = '${_values[field.id] ?? ''}';
      final text = c.spec.choiceText(field.id, raw, c.arabic);
      return text.isEmpty ? c.strings.t('notFilled') : text;
    }
    if (field.isDate) {
      final date = parseDate(_values[field.id]);
      return date == null ? c.strings.t('notFilled') : formatDate(date, c.arabic);
    }
    final raw = _text[field.id]?.text.trim() ?? '';
    return raw.isEmpty ? c.strings.t('notFilled') : raw;
  }
}
