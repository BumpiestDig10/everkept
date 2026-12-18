import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'attachment_missing_tile.dart';
import 'attachment_strip.dart';

/// One attachment of an [AttachmentStrip]: its thumbnail or icon, the remove
/// button, the name and, where there is a choice, the label button.
class AttachmentStripTile extends StatelessWidget {
  /// Creates the tile.
  const AttachmentStripTile({
    super.key,
    required this.item,
    required this.enabled,
    required this.onOpen,
    required this.onRemove,
    required this.labelChoices,
    required this.onLabelChanged,
  });

  final AttachmentStripItem item;
  final bool enabled;
  final ValueChanged<AttachmentStripItem>? onOpen;
  final ValueChanged<AttachmentStripItem>? onRemove;
  final List<AttachmentLabelChoice> labelChoices;
  final void Function(AttachmentStripItem item, String choiceId)?
  onLabelChanged;

  static const double _width = 128;
  static const double _height = 96;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final thumb = item.thumbnail;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: _width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Semantics(
                  label: texts.attachStrip_open(item.fileName),
                  button: true,
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: enabled && onOpen != null
                        ? () => onOpen!(item)
                        : null,
                    child: Container(
                      width: _width,
                      height: _height,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: item.dataMissing
                          ? const AttachmentMissingTile()
                          : thumb == null
                          ? Icon(
                              item.isPdf
                                  ? Icons.picture_as_pdf_outlined
                                  : Icons.image_outlined,
                              size: 36,
                            )
                          : Image.memory(
                              thumb,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              excludeFromSemantics: true,
                            ),
                    ),
                  ),
                ),
                if (onRemove != null)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton.filledTonal(
                      tooltip: texts.attachStrip_remove(item.fileName),
                      iconSize: 18,
                      icon: const Icon(Icons.close),
                      onPressed: enabled ? () => onRemove!(item) : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              item.fileName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (item.caption != null)
              Text(
                item.caption!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            if (labelChoices.length > 1 && onLabelChanged != null)
              _LabelButton(
                item: item,
                choices: labelChoices,
                enabled: enabled,
                onChanged: onLabelChanged!,
              ),
          ],
        ),
      ),
    );
  }
}

/// The label of one thumbnail as a small button. Tapping it opens a menu of
/// the label choices with the current one marked (owner, Q-35).
class _LabelButton extends StatelessWidget {
  const _LabelButton({
    required this.item,
    required this.choices,
    required this.enabled,
    required this.onChanged,
  });

  final AttachmentStripItem item;
  final List<AttachmentLabelChoice> choices;
  final bool enabled;
  final void Function(AttachmentStripItem item, String choiceId) onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    String? current;
    for (final choice in choices) {
      if (choice.id == item.labelId) current = choice.text;
    }
    final shown = current ?? choices.first.text;
    return PopupMenuButton<String>(
      enabled: enabled,
      tooltip: texts.attachStrip_label(shown),
      onSelected: (id) => onChanged(item, id),
      itemBuilder: (context) => [
        for (final choice in choices)
          CheckedPopupMenuItem<String>(
            value: choice.id,
            checked: choice.id == item.labelId,
            child: Text(choice.text),
          ),
      ],
      child: Semantics(
        label: texts.attachStrip_label(shown),
        button: true,
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  shown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              const Icon(Icons.arrow_drop_down, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
