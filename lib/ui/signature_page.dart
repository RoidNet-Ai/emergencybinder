import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/binder_gaps.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/spec.dart';
import '../data/store.dart';
import '../ui/free_limit.dart';
import '../ui/profile_page.dart';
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
      if (items.isEmpty) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(icon, size: 18, color: p.ink.withValues(alpha: 0.45)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$title · ${s.t('nothingShort')}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: p.ink.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ],
          ),
        );
      }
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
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
                        Padding(
                          padding: const EdgeInsets.only(left: 8, top: 2),
                          child: Icon(
                            item['done'] == true
                                ? Icons.check_circle_outline
                                : Icons.radio_button_unchecked,
                            size: 18,
                            color: item['done'] == true ? p.primary : p.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      );
    }

    // The counts come from the tested function, not from a second reading of
    // the same records: "oldest review" used to take the earliest date even when
    // it was in the future, and a review due today was called overdue.
    final areaIds = c.spec.field('area')?.options.map((o) => o.id).toList() ??
        const <String>[];
    final gaps = binderGaps(
      c.records,
      areas: areaIds,
      now: clock.now(),
      parse: parseDate,
    );
    final notGathered = gaps.unconfirmed;
    final expiring = c.expiring(days: 60);
    final oldest = gaps.worstOverdue;
    final areaNames = {
      for (final o in c.spec.field('area')?.options ?? const <OptionSpec>[])
        o.id: o.label(arabic),
    };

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
      body: fabSafeBody(ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          PageHeader(kicker: c.spec.name(arabic), title: s.t('startHere')),
          const SizedBox(height: 6),
          Text(s.t('startHereBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          if (c.spec.profile != null) ...[
            SectionCard(
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.folder_shared_outlined, color: p.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.t('childCardTitle'),
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(s.t('childCardBody'),
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: p.inkSoft),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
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
          // The page is only trustworthy if it says what it does not have. This
          // card is the answer for the person who opens it in a hurry: what is
          // missing, what has gone stale, and what nobody has confirmed.
          SectionCard(
            title: s.t('gapsTitle'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (gaps.missingAreas.isNotEmpty)
                  Text(
                    s.t('gapsMissing', {
                      'areas': gaps.missingAreas
                          .map((a) => areaNames[a] ?? a)
                          .join(arabic ? '، ' : ', '),
                    }),
                    style: theme.textTheme.bodyMedium,
                  )
                else if (!gaps.anythingWrong)
                  Text(s.t('gapsNone'), style: theme.textTheme.bodyMedium),
                if (gaps.overdue > 0) ...[
                  const SizedBox(height: 4),
                  Text(s.tn('gapsOverdue', gaps.overdue),
                      style: theme.textTheme.bodySmall),
                ],
                if (gaps.unconfirmed > 0) ...[
                  const SizedBox(height: 4),
                  Text(s.tn('gapsUnconfirmed', gaps.unconfirmed),
                      style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: s.t('expiringTitle'),
            child: expiring.isEmpty
                ? Text(s.t('expiringNone'), style: theme.textTheme.bodyMedium)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final item in expiring.take(4))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RecordEditorPage(record: item),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  c.hasExpired(item)
                                      ? Icons.error_outline
                                      : Icons.schedule_outlined,
                                  size: 18,
                                  color: c.hasExpired(item) ? p.accent : p.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item['document'] ?? ''}',
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                      Text(
                                        c.hasExpired(item)
                                            ? '${s.t('expired')} · ${s.t('expiresOn', {'date': formatDate(parseDate(item['expires'])!, arabic)})}'
                                            : s.t('expiresOn', {
                                                'date': formatDate(
                                                    parseDate(item['expires'])!, arabic),
                                              }),
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: c.hasExpired(item) ? p.accent : p.inkSoft,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          block(s.t('areaMedical'), 'medical', Icons.medical_information_outlined),
          const SizedBox(height: 10),
          block(s.t('areaInsurance'), 'insurance', Icons.policy_outlined),
          const SizedBox(height: 10),
          block(s.t('areaIdentity'), 'identity', Icons.badge_outlined),
          const SizedBox(height: 10),
          block(s.t('areaProperty'), 'property', Icons.home_outlined),
          const SizedBox(height: 10),
          block(s.t('areaMoney'), 'money', Icons.savings_outlined),
          const SizedBox(height: 10),
          block(s.t('areaDigital'), 'digital', Icons.devices_outlined),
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
                    value: '$notGathered',
                    label: s.t('notGathered'),
                    color: notGathered > 0 ? p.accent : p.primary,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          if (oldest != null) ...[
            const SizedBox(height: 8),
            Text(
              s.t('oldestReviewLine', {
                'date': formatDate(oldest, arabic),
                'state': dueStateLabel(s, oldest, clock.now()),
              }),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    ));
  }
}
