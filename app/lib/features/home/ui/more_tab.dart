import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// The More tab: the list of `03_UI_SCREENS.md` §1. Entries for features of
/// later phases lead to their final routes, which show the "coming soon"
/// screen until the phase replaces them.
class MoreTab extends StatelessWidget {
  /// Creates the tab.
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    Widget entry(IconData icon, String title, String path) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(path),
    );
    return ListView(
      children: [
        entry(Icons.picture_as_pdf_outlined, texts.more_export, '/more/export'),
        entry(Icons.backup_outlined, texts.more_backup, '/more/backup'),
        entry(
          Icons.notifications_outlined,
          texts.more_reminders,
          '/more/reminders',
        ),
        entry(Icons.people_outline, texts.more_profiles, '/more/profiles'),
        entry(Icons.delete_outline, texts.more_bin, '/more/bin'),
        entry(Icons.settings_outlined, texts.more_settings, '/settings'),
        entry(Icons.info_outline, texts.more_about, '/about'),
      ],
    );
  }
}
