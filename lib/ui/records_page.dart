import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/store.dart';
import 'free_limit.dart';
import 'native_ad_card.dart';
import 'record_editor.dart';
import 'record_view.dart';
import 'widgets.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  String _query = '';
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;

    final choiceField = c.spec.fields.where((f) => f.isChoice).firstOrNull;
    final all = c.sortedRecords;
    final filtered = all.where((record) {
      if (_filter != 'all' && choiceField != null) {
        if ('${record[choiceField.id] ?? ''}' != _filter) return false;
      }
      if (_query.trim().isEmpty) return true;
      final needle = _query.trim().toLowerCase();
      for (final field in c.spec.fields) {
        final value = '${record[field.id] ?? ''}'.toLowerCase();
        if (value.contains(needle)) return true;
      }
      return false;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () async {
          if (!await mayAddRecord(context)) return;
          if (!context.mounted) return;
          await Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      body: fabSafeBody(Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                PageHeader(
                  kicker: s.t('yourRecords'),
                  title: s.t('tabRecords'),
                  trailing: Pill(
                    text: s.tn('recordsCount', all.length),
                    tone: PillTone.quiet,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: s.t('searchHint'),
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 12),
                if (choiceField != null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterChip(
                        label: s.t('filterAll'),
                        selected: _filter == 'all',
                        onTap: () => setState(() => _filter = 'all'),
                      ),
                      for (final option in choiceField.options)
                        _FilterChip(
                          label: option.label(c.arabic),
                          selected: _filter == option.id,
                          onTap: () => setState(() => _filter = option.id),
                        ),
                    ],
                  ),
                const SizedBox(height: 14),
                SectionCard(
                  child: Figure(
                    value: '${filtered.length}',
                    label: s.t('yourRecords'),
                  ),
                ),
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  SectionCard(
                    child: EmptyState(
                      title: all.isEmpty ? s.t('noRecordsTitle') : s.t('searchEmpty'),
                      body: all.isEmpty
                          ? s.t('noRecordsBody')
                          : s.t('searchEmptyBody'),
                      icon: all.isEmpty ? Icons.inbox_outlined : Icons.search_off,
                    ),
                  )
                else
                  SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Column(
                      children: [
                        for (final record in filtered)
                          RecordTile(
                            record: record,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RecordEditorPage(record: record),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 18),
                const NativeAdCard(),
              ],
            ),
          ),
        ],
      ),
    ));
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(AppScope.of(context).spec, theme.brightness);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? p.primary : p.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? p.primary : p.line),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? Colors.white : p.ink,
            ),
          ),
        ),
      ),
    );
  }
}
