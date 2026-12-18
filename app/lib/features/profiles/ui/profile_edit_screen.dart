import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/ui/confirm_delete_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile_rules.dart';
import '../providers.dart';
import 'profile_form_page.dart';

/// `/more/profiles/new` ([profileId] null) and `/more/profiles/:id`: creates
/// or edits a profile. Deleting happens here, after a confirmation, and moves
/// the profile to the bin (D-28).
class ProfileEditScreen extends ConsumerWidget {
  /// Creates the screen.
  const ProfileEditScreen({super.key, this.profileId});

  /// The profile to edit, or null to create a new one.
  final String? profileId;

  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/more/profiles');
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Profile profile,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await ConfirmDeleteDialog.show(context);
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(profilesRepositoryProvider).softDelete(profile.id);
    } on Object catch (error) {
      Log.e('profiles', 'E-GEN-901', error);
      messenger.showSnackBar(SnackBar(content: Text(texts.error_generic)));
      return;
    }
    if (context.mounted) _leave(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final id = profileId;
    if (id == null) {
      return ProfileFormPage(
        title: texts.profileForm_createTitle,
        submitLabel: texts.profileForm_save,
        onSaved: (_) => _leave(context),
      );
    }
    final profile = ref.watch(profileByIdProvider(id));
    return profile.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) =>
          Scaffold(body: Center(child: Text(texts.error_generic))),
      data: (value) {
        if (value == null) {
          return Scaffold(
            appBar: AppBar(title: Text(texts.profileForm_editTitle)),
            body: Center(child: Text(texts.profiles_notFound)),
          );
        }
        return ProfileFormPage(
          title: texts.profileForm_editTitle,
          submitLabel: texts.profileForm_save,
          initial: value,
          onSaved: (_) => _leave(context),
          footer: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline),
              label: Text(texts.profileForm_deleteButton),
              onPressed: () => _delete(context, ref, value),
            ),
          ),
        );
      },
    );
  }
}
