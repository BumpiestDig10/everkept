import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import 'data/attachment_picker.dart';
import 'data/attachment_service.dart';
import 'data/attachments_repository.dart';
import 'data/document_scan_service.dart';
import 'data/open_pdf_gateway.dart';
import 'data/pdf_rasterizer.dart';
import 'domain/stored_attachment.dart';
import 'platform/plugin_attachment_picker.dart';

/// The system camera and pickers; tests replace it.
final attachmentPickerProvider = Provider<AttachmentPicker>(
  (ref) => PluginAttachmentPicker(),
);

/// Adds attachments from the camera and the pickers (F-11). Every camera and
/// picker call goes through the shared `ExternalActivityGuard`, so the time in
/// them does not count towards the auto-lock (D-10).
final attachmentServiceProvider = Provider<AttachmentService>(
  (ref) => AttachmentService(
    picker: ref.watch(attachmentPickerProvider),
    guard: ref.watch(externalActivityGuardProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Builds the PDF of a scanned document (F-11).
final documentScanServiceProvider = Provider<DocumentScanService>(
  (ref) => DocumentScanService(clock: ref.watch(clockProvider)),
);

/// Writes attachments with their record (`savePending`). It is rebuilt when
/// the journal locks.
final attachmentsRepositoryProvider = Provider<AttachmentsRepository>(
  (ref) => DriftAttachmentsRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
  ),
);

/// Renders PDF pages for the viewer; tests replace it.
final pdfRasterizerProvider = Provider<PdfRasterizer>(
  (ref) => const PrintingPdfRasterizer(),
);

/// Hands a password-protected PDF to the phone's own viewer (Q-63); tests
/// replace it.
final openPdfGatewayProvider = Provider<OpenPdfGateway>(
  (ref) => const ChannelOpenPdfGateway(),
);

/// The name, type and bytes of one saved attachment, for the viewer. It is
/// dropped when the viewer closes.
final attachmentContentProvider = FutureProvider.autoDispose
    .family<StoredAttachment?, String>(
      (ref, id) => ref.watch(attachmentsRepositoryProvider).load(id),
    );
