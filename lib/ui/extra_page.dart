import 'package:material_ui/material_ui.dart';

import '../app.dart';
import 'library_page.dart';

/// Everything the sheet does not need.
///
/// The cards that will live here are being built one at a time; until the first
/// of them exists, this screen holds the one route into the binder that already
/// shipped, so no content is stranded behind a tab that was removed. A card
/// appears here only when it has something in it.
class ExtraPage extends StatelessWidget {
  const ExtraPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('tabExtra'))),
      body: ListView(
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(s.t('tabLibrary')),
            subtitle: Text(s.t('binderEntryHint')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LibraryPage()),
            ),
          ),
        ],
      ),
    );
  }
}
