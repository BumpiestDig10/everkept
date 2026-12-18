import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// `/more/profiles`: the profiles, the active one marked, and [+ Add profile].
/// Tapping a profile opens its edit screen, where it can also be deleted.
class ProfilesScreen extends ConsumerWidget {
  /// Creates the screen.
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final activeId = ref.watch(activeProfileIdProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(texts.profiles_title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/more/profiles/new'),
        icon: const Icon(Icons.add),
        label: Text(texts.profiles_addButton),
      ),
      body: profiles.isEmpty
          ? Center(child: Text(texts.profiles_empty))
          : ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                for (final profile in profiles)
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(profile.name),
                    trailing: profile.id == activeId
                        ? Chip(label: Text(texts.profiles_activeLabel))
                        : null,
                    onTap: () => context.push('/more/profiles/${profile.id}'),
                  ),
              ],
            ),
    );
  }
}
