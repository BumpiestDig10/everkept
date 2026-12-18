import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/profile_rules.dart';
import '../providers.dart';

/// Shows the active profile. Tapping it opens a bottom sheet to switch
/// profile, with a "Manage profiles" entry (`03_UI_SCREENS.md` §3). The
/// 4-tab shell (P3-T3) puts it at the left of the app bar.
class ProfileSwitcherChip extends ConsumerWidget {
  /// Creates the chip.
  const ProfileSwitcherChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final profiles = ref.watch(profilesProvider).value ?? const <Profile>[];
    final activeId = ref.watch(activeProfileIdProvider).value;
    final active = profiles.where((p) => p.id == activeId).firstOrNull;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ActionChip(
        avatar: const Icon(Icons.person_outline, size: 18),
        label: Text(
          active?.name ?? texts.profiles_noneChip,
          overflow: TextOverflow.ellipsis,
        ),
        tooltip: texts.profiles_switchTooltip,
        onPressed: () => _open(context, ref, profiles, activeId),
      ),
    );
  }

  void _open(
    BuildContext context,
    WidgetRef ref,
    List<Profile> profiles,
    String? activeId,
  ) {
    final texts = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final profile in profiles)
              ListTile(
                leading: Icon(
                  profile.id == activeId
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(profile.name),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await ref
                      .read(profilesRepositoryProvider)
                      .setActive(profile.id);
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: Text(texts.profiles_manage),
              onTap: () {
                Navigator.of(sheetContext).pop();
                router.push('/more/profiles');
              },
            ),
          ],
        ),
      ),
    );
  }
}
