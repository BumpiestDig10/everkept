import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The shared stand-in for screens that a later phase builds (accepted by the
/// owner, Q-29). With [showAppBar] false it is only the centred text, for use
/// inside a tab.
class ComingSoonScreen extends StatelessWidget {
  /// Creates the screen; [title] is the app bar title.
  const ComingSoonScreen({super.key, this.title, this.showAppBar = true});

  /// The app bar title.
  final String? title;

  /// False when the screen sits inside a tab that has its own app bar.
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final body = Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          AppLocalizations.of(context).comingSoon_text,
          textAlign: TextAlign.center,
        ),
      ),
    );
    if (!showAppBar) return body;
    return Scaffold(
      appBar: AppBar(title: Text(title ?? '')),
      body: body,
    );
  }
}
