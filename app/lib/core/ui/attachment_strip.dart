import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'attachment_strip_tile.dart';

/// Where a new attachment comes from: the entries of the add menu
/// (`02_FEATURES.md` §10, `03_UI_SCREENS.md` §3).
enum AttachmentSource {
  /// The system camera app.
  takePhoto,

  /// The system photo picker.
  chooseImage,

  /// The system file picker.
  choosePdf,

  /// Several camera photos made into one PDF.
  scanDocument,

  /// A camera photo of a medicine strip (D-22); only on medicine forms.
  scanMedicine,
}

/// One attachment as the strip shows it. It holds no bytes except the small
/// thumbnail, so `core/ui` needs no feature code: the form builds these from
/// its saved and its pending attachments.
class AttachmentStripItem {
  /// Creates an item. A PDF has no [thumbnail] and shows an icon.
  const AttachmentStripItem({
    required this.id,
    required this.fileName,
    this.isPdf = false,
    this.thumbnail,
    this.caption,
    this.labelId,
    this.dataMissing = false,
  });

  /// True when the attachment's data is missing (restored without it).
  final bool dataMissing;

  /// The id of the attachment's current [AttachmentLabelChoice].
  final String? labelId;

  /// Identifies the attachment (saved or pending) to the form.
  final String id;

  /// The name under the thumbnail, and the screen-reader label.
  final String fileName;

  /// True for a PDF.
  final bool isPdf;

  /// A JPEG thumbnail of at most 320 px.
  final Uint8List? thumbnail;

  /// A short extra line, for example the label ("Report").
  final String? caption;
}

/// One entry of the label menu of a thumbnail (`02_FEATURES.md` §10, owner
/// Q-35). Plain values, so `core/ui` needs no feature code: the form passes
/// the ids and the texts.
class AttachmentLabelChoice {
  /// Creates a choice with the identifier [id] and the shown [text].
  const AttachmentLabelChoice({required this.id, required this.text});

  /// What [AttachmentStripItem.labelId] and the callback use.
  final String id;

  /// The text of the menu entry and of the button.
  final String text;
}

/// The attachments of a record: a title, an [Add] button that opens the
/// source menu, and a row of thumbnails that can be opened and removed. The
/// form owns the list; this widget only shows it and reports taps. At
/// [maxItems] the button is disabled and a hint says why (EC-ATT-09, PD-10).
class AttachmentStrip extends StatelessWidget {
  /// Creates the strip.
  const AttachmentStrip({
    super.key,
    required this.items,
    required this.onAdd,
    this.onOpen,
    this.onRemove,
    this.includeScanMedicine = false,
    this.maxItems = 20,
    this.enabled = true,
    this.labelChoices = const [],
    this.onLabelChanged,
  });

  /// The labels the record type offers, in menu order. With more than one
  /// choice (and an [onLabelChanged]) every thumbnail shows its label as a
  /// button that opens this menu; with one or none there is no label button.
  final List<AttachmentLabelChoice> labelChoices;

  /// Called with the item and the id of the choice the user picked. The form
  /// keeps the label in its pending attachment and saves it with the record.
  final void Function(AttachmentStripItem item, String choiceId)?
  onLabelChanged;

  /// The attachments to show, in order.
  final List<AttachmentStripItem> items;

  /// Called with the source the user picked in the add menu.
  final ValueChanged<AttachmentSource> onAdd;

  /// Called when a thumbnail is tapped.
  final ValueChanged<AttachmentStripItem>? onOpen;

  /// Called when the remove button of a thumbnail is tapped. The form asks
  /// for confirmation (`02` §10).
  final ValueChanged<AttachmentStripItem>? onRemove;

  /// True on medicine forms: the menu also offers "Scan medicine" (D-22).
  final bool includeScanMedicine;

  /// The most attachments one record may have (PD-10).
  final int maxItems;

  /// False while the form is busy (for example saving).
  final bool enabled;

  Future<void> _openMenu(BuildContext context) async {
    final texts = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<AttachmentSource>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _menuTile(
                context,
                Icons.photo_camera_outlined,
                texts.attachStrip_takePhoto,
                AttachmentSource.takePhoto,
              ),
              _menuTile(
                context,
                Icons.image_outlined,
                texts.attachStrip_chooseImage,
                AttachmentSource.chooseImage,
              ),
              _menuTile(
                context,
                Icons.picture_as_pdf_outlined,
                texts.attachStrip_choosePdf,
                AttachmentSource.choosePdf,
              ),
              _menuTile(
                context,
                Icons.document_scanner_outlined,
                texts.attachStrip_scanDocument,
                AttachmentSource.scanDocument,
              ),
              if (includeScanMedicine)
                _menuTile(
                  context,
                  Icons.medication_outlined,
                  texts.attachStrip_scanMedicine,
                  AttachmentSource.scanMedicine,
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) onAdd(picked);
  }

  Widget _menuTile(
    BuildContext context,
    IconData icon,
    String text,
    AttachmentSource source,
  ) => ListTile(
    leading: Icon(icon),
    title: Text(text),
    onTap: () => Navigator.of(context).pop(source),
  );

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final full = items.length >= maxItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                texts.attachStrip_title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton.icon(
              onPressed: enabled && !full ? () => _openMenu(context) : null,
              icon: const Icon(Icons.add),
              label: Text(texts.attachStrip_add),
            ),
          ],
        ),
        if (full)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              texts.attachStrip_limit(maxItems),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        if (items.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in items)
                  AttachmentStripTile(
                    item: item,
                    enabled: enabled,
                    onOpen: onOpen,
                    onRemove: onRemove,
                    labelChoices: labelChoices,
                    onLabelChanged: onLabelChanged,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
