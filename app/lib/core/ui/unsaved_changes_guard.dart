import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Wraps a form. While [hasChanges] is true, leaving it (back button, back
/// gesture or the app bar arrow) first asks "Discard changes?" with
/// [Discard] and [Keep editing].
class UnsavedChangesGuard extends StatelessWidget {
  /// Creates the guard around [child].
  const UnsavedChangesGuard({
    super.key,
    required this.hasChanges,
    required this.child,
  });

  /// True when the form holds input that was not saved.
  final bool hasChanges;

  /// The form.
  final Widget child;

  Future<void> _ask(BuildContext context) async {
    final navigator = Navigator.of(context);
    final texts = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.unsaved_title),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(texts.unsaved_keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(texts.unsaved_discard),
          ),
        ],
      ),
    );
    if (discard ?? false) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !hasChanges,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _ask(context);
      },
      child: child,
    );
  }
}
