import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// What a thumbnail's place shows for an attachment whose data is missing
/// (restored from a backup without attachments): an icon and "Attachment not
/// available". It shrinks to fit its place, also with large text.
class AttachmentMissingTile extends StatelessWidget {
  /// Creates the tile.
  const AttachmentMissingTile({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 104,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.hide_image_outlined, size: 32),
              Text(
                texts.viewer_notAvailable,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
