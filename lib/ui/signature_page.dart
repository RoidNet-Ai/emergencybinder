import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/store.dart';
import '../ui/record_editor.dart';
import '../ui/widgets.dart';

/// The one page someone else opens: the four things a person needs when they
/// are standing in your kitchen and do not know where anything is.
class SignaturePage extends StatelessWidget {
  const SignaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    List<Map<String, dynamic>> inArea(String area) => c.records
        .where((r) => '${r['area'] ?? ''}' == area)
        .toList();

    Widget block(String title, String area, IconData icon) {
      final items = inArea(area);
      return SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: p.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                Text('${items.length}', style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              Text(s.t('nothingHere'), style: theme.textTheme.bodyMedium)
            else
              for (final item in items.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RecordEditorPage(record: item),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item['document'] ?? ''}',
                          style: theme.textTheme.bodyLarge,
                        ),
                        Text(
                          '${item['location'] ?? ''}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      );
    }

    final reviewed = c.records.where((r) {
      final d = parseDate(r['reviewed']);
      if (d == null) return false;
      return d.isBefore(DateTime.now());
    }).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 160),
        children: [
          PageHeader(kicker: c.spec.name(arabic), title: s.t('startHere')),
          const SizedBox(height: 6),
          Text(s.t('startHereBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.health_and_safety_outlined, color: p.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.t('startHereNote'),
                    style: theme.textTheme.bodyMedium?.copyWith(color: p.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          block(s.t('areaContacts'), 'contacts', Icons.call_outlined),
          const SizedBox(height: 10),
          block(s.t('areaMedical'), 'medical', Icons.medical_information_outlined),
          const SizedBox(height: 10),
          block(s.t('areaInsurance'), 'insurance', Icons.policy_outlined),
          const SizedBox(height: 10),
          block(s.t('areaIdentity'), 'identity', Icons.badge_outlined),
          const SizedBox(height: 14),
          SectionCard(
            child: Row(
              children: [
                Expanded(
                  child: Figure(
                    value: '${c.records.length}',
                    label: s.t('documentsCount'),
                    size: 24,
                  ),
                ),
                Expanded(
                  child: Figure(
                    value: '$reviewed',
                    label: s.t('needReview'),
                    color: reviewed > 0 ? p.accent : p.primary,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
