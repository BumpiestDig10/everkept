import 'package:material_ui/material_ui.dart';

import '../../../core/app_info.dart';
import '../../../l10n/app_localizations.dart';

/// `/about`: the version, the disclaimer (PD-27), the open-source licences and
/// the privacy limitations of `06_SECURITY.md` §12.
class AboutScreen extends StatelessWidget {
  /// Creates the screen.
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final parts = appVersionParts;
    final version = parts == null
        ? texts.about_versionUnknown
        : texts.about_version(parts.name, parts.number);
    final limits = [
      texts.about_limitFingerprint,
      texts.about_limitLockOff,
      texts.about_limitExports,
      texts.about_limitNotifications,
      texts.about_limitAccessibility,
      texts.about_limitCamera,
      texts.about_limitBinClock,
      texts.about_limitUninstall,
    ];
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: theme.textTheme.titleMedium),
    );
    return Scaffold(
      appBar: AppBar(title: Text(texts.about_title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(texts.appTitle, style: theme.textTheme.headlineSmall),
          Text(texts.about_tagline),
          const SizedBox(height: 4),
          Text(version),
          heading(texts.about_disclaimerHeading),
          Text(texts.onboarding_disclaimerText),
          heading(texts.about_privacyHeading),
          for (final limit in limits)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(limit)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: texts.appTitle,
              applicationVersion: parts == null ? null : appVersion,
            ),
            child: Text(texts.about_licences),
          ),
        ],
      ),
    );
  }
}
