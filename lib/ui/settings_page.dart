import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../core/app_config.dart';
import '../core/billing.dart';
import '../core/theme.dart';
import '../data/store.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        PageHeader(kicker: s.t('tabSettings'), title: s.t('tabSettings')),
        const SizedBox(height: 16),
        SectionCard(
          title: s.t('language'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in [
                ('system', s.t('languageSystem')),
                ('en', 'English'),
                ('ar', 'العربية'),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: c.language == entry.$1,
                  onSelected: (_) => c.setLanguage(entry.$1),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('currency'),
          child: DropdownButtonFormField<String>(
            initialValue: c.currency,
            // A currency code is short, but the field has to hold the widest
            // one at a raised text scale without pushing the chevron off the
            // row, so it expands instead of sizing to its longest item.
            isExpanded: true,
            items: [
              for (final code in currencyList)
                DropdownMenuItem(value: code, child: Text(code)),
            ],
            onChanged: (value) => c.setCurrency(value ?? 'USD'),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('dataTitle'),
          child: Column(
            children: [
              // A backup is text the person keeps themselves, copied out by
              // hand. Nothing is uploaded and nothing is shared: the promise
              // on the first screen is that the file never leaves the phone.
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: c.backupJson()));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('copied'))),
                  );
                },
                icon: const Icon(Icons.copy_all, size: 20),
                label: Text(s.t('backup')),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => _restore(context, c),
                icon: const Icon(Icons.restore, size: 20),
                label: Text(s.t('restore')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('privacyTitle'),
          child: Text(
            s.t('privacyBody'),
            style: theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: s.t('aboutTitle'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The app first, the developer second: RoidNet is the name on
              // the store page, not the name of the app.
              Text(c.spec.name(arabic), style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${s.t('developer')}: ${AppConfig.developerName}',
                style: theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft),
              ),
              const SizedBox(height: 12),
              // The Arabic market reaches for WhatsApp; the English one writes
              // an email first. Neither shows the number as text.
              if (arabic)
                FilledButton.icon(
                  onPressed: () => _open(AppConfig.getWhatsappUrl('ar')),
                  icon: const Icon(Icons.chat_outlined, size: 20),
                  label: Text(s.t('contactWhatsapp')),
                )
              else ...[
                FilledButton.icon(
                  onPressed: () => _open(AppConfig.supportMailUrl),
                  icon: const Icon(Icons.mail_outline, size: 20),
                  label: Text(s.t('contactEmail')),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _open(AppConfig.getWhatsappUrl('en')),
                  icon: const Icon(Icons.chat_outlined, size: 20),
                  label: Text(s.t('contactWhatsapp')),
                ),
              ],
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => _open(AppConfig.website),
                icon: const Icon(Icons.public, size: 20),
                label: Text(s.t('website')),
              ),
              TextButton.icon(
                onPressed: () => _open(AppConfig.privacyPolicyUrl),
                icon: const Icon(Icons.privacy_tip_outlined, size: 20),
                label: Text(s.t('privacyPolicy')),
              ),
              TextButton.icon(
                onPressed: () => _open(AppConfig.termsOfUseUrl),
                icon: const Icon(Icons.description_outlined, size: 20),
                label: Text(s.t('termsOfUse')),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await Billing.restore();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? (arabic ? 'تمت استعادة المشتريات' : 'Purchases restored')
                            : (arabic
                                ? 'لا توجد مشتريات لاستعادتها'
                                : 'No purchases to restore'),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.restore, size: 20),
                label: Text(s.t('restorePurchases')),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _rate(context),
                icon: const Icon(Icons.star_outline, size: 20),
                label: Text(arabic ? 'قيّم التطبيق' : 'Rate the app'),
              ),
              const SizedBox(height: 10),
              FactRow(label: s.t('version'), value: '1.0.2'),
              FactRow(label: 'Package', value: c.spec.package),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _rate(BuildContext context) async {
    final review = InAppReview.instance;
    try {
      if (await review.isAvailable().timeout(const Duration(seconds: 3))) {
        await review.requestReview().timeout(const Duration(seconds: 3));
        return;
      }
    } catch (_) {}
    await review.openStoreListing(appStoreId: '6854757972');
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _restore(BuildContext context, AppController c) async {
    final s = c.strings;
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.t('restore')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.t('restoreHint'), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 10),
            TextField(controller: controller, maxLines: 4),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(s.t('restore')),
          ),
        ],
      ),
    );
    if (raw == null || raw.trim().isEmpty) return;
    final ok = await c.restoreJson(raw);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? s.t('restoreDone') : s.t('restoreFailed'))),
    );
  }
}
