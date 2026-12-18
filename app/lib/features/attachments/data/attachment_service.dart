import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../core/logging/log.dart';
import '../../../core/security/external_activity_guard.dart';
import '../../../core/time/clock.dart';
import '../domain/attachment_error.dart';
import '../domain/attachment_label.dart';
import '../domain/attachment_rules.dart';
import '../domain/pending_attachment.dart';
import 'attachment_picker.dart';
import 'attachment_processor.dart';

/// Runs [task] away from the UI thread (C-10). The real one is
/// `Isolate.run`; tests may run the task in place.
typedef AttachmentTaskRunner = Future<R> Function<R>(
  FutureOr<R> Function() task,
);

Future<R> _runInIsolate<R>(FutureOr<R> Function() task) => Isolate.run(task);

/// Adds attachments from the camera, the photo picker or the file picker
/// (F-11). Each method does the same steps: guard (C-16) → pick → check the
/// size and type (PD-10) → convert, hash and thumbnail in an isolate → delete
/// the picker's cache copy → return a [PendingAttachment] whose bytes are in
/// memory. Nothing is written to the database here: the form saves the
/// attachment together with its record.
///
/// A picker that the user closes gives `null` and no error. A file that is
/// not accepted throws an [AttachmentError].
class AttachmentService {
  /// Creates the service. [runner] defaults to `Isolate.run`.
  AttachmentService({
    required this._picker,
    required this._guard,
    required this._clock,
    Uuid? uuid,
    AttachmentTaskRunner? runner,
  }) : _uuid = uuid ?? const Uuid(),
       _runner = runner ?? _runInIsolate;

  final AttachmentPicker _picker;
  final ExternalActivityGuard _guard;
  final Clock _clock;
  final Uuid _uuid;
  final AttachmentTaskRunner _runner;

  /// Takes a photo with the system camera. The photo is made upright, scaled
  /// to at most 2560 px and stored as JPEG quality 85 (PD-10).
  /// "Scan medicine" calls this with [AttachmentLabel.medicineStrip].
  Future<PendingAttachment?> addFromCamera(AttachmentLabel label) =>
      _add(pick: _picker.takePhoto, label: label, fromCamera: true);

  /// Picks an image with the system photo picker. JPEG and WebP are stored
  /// like a camera photo (upright, at most 2560 px, JPEG quality 85, no
  /// metadata); a PNG as PNG with the same pixels and no metadata (PD-10,
  /// Q-34).
  Future<PendingAttachment?> addImageFromGallery({
    AttachmentLabel label = AttachmentLabel.other,
  }) => _add(pick: _picker.pickImage, label: label, fromCamera: false);

  /// Picks a PDF (or an image) with the system file picker. Any other kind of
  /// file is refused (E-ATT-402). An image is cleaned as above; a PDF is
  /// stored byte for byte.
  Future<PendingAttachment?> addPdfFromFiles({
    AttachmentLabel label = AttachmentLabel.other,
  }) => _add(pick: _picker.pickFile, label: label, fromCamera: false);

  /// Recovers the photo that the camera took while the system killed the app
  /// (EC-ATT-07). A form calls it once when it opens. The photo is cleaned
  /// like any camera photo. It returns `null` when there is nothing to
  /// recover, and also when the photo cannot be used: then nothing is attached
  /// and the failure is only logged by its code (EC-ENTRY-03).
  Future<PendingAttachment?> recoverLostPhoto({
    AttachmentLabel label = AttachmentLabel.other,
  }) async {
    try {
      return await _add(
        pick: _picker.retrieveLost,
        label: label,
        fromCamera: true,
        guarded: false,
      );
    } on AttachmentError {
      return null;
    }
  }

  Future<PendingAttachment?> _add({
    required Future<PickedSource?> Function() pick,
    required AttachmentLabel label,
    required bool fromCamera,
    bool guarded = true,
  }) async {
    final PickedSource? picked = guarded
        ? await _guard.run(pick)
        : await pick();
    if (picked == null) return null;
    try {
      final bytes = await _read(picked);
      final type = AttachmentRules.detectType(bytes);
      // A camera never gives a PDF, so that is refused like any other type.
      if (type == null || (fromCamera && !type.isImage)) {
        throw const AttachmentError(AttachmentErrorKind.unsupportedType);
      }
      final outcome = await _process(
        ProcessRequest(bytes: bytes, type: type, fromCamera: fromCamera),
        _runner,
      );
      final failure = outcome.error;
      final result = outcome.result;
      if (failure != null || result == null) {
        throw AttachmentError(failure ?? AttachmentErrorKind.readFailed);
      }
      return PendingAttachment(
        id: _uuid.v4(),
        label: label,
        fileName: _fileName(picked.name, type, fromCamera),
        mimeType: result.mimeType,
        bytes: result.bytes,
        sha256Hex: result.sha256Hex,
        thumbnailJpeg: result.thumbnailJpeg,
        widthPx: result.widthPx,
        heightPx: result.heightPx,
      );
    } on AttachmentError catch (error) {
      Log.e('attachments', error.code ?? error.kind.name);
      rethrow;
    } finally {
      // The picker's cache copy is not needed any more, whatever happened
      // (`06_SECURITY.md` §7).
      await _discard(picked);
    }
  }

  /// Reads the file after checking its size (PD-10: 50 MB), so a file that is
  /// too big is never loaded.
  Future<Uint8List> _read(PickedSource picked) async {
    final int length;
    final Uint8List bytes;
    try {
      length = await picked.length();
      if (length > AttachmentRules.maxFileBytes) {
        throw const AttachmentError(AttachmentErrorKind.tooLarge);
      }
      bytes = await picked.readAsBytes();
    } on AttachmentError {
      rethrow;
    } on Object catch (error) {
      // A cloud file that could not be downloaded, a revoked file, ...
      Log.e('attachments', 'E-ATT-403', error);
      throw const AttachmentError(AttachmentErrorKind.readFailed);
    }
    if (bytes.length > AttachmentRules.maxFileBytes) {
      throw const AttachmentError(AttachmentErrorKind.tooLarge);
    }
    return bytes;
  }

  Future<void> _discard(PickedSource picked) async {
    try {
      await picked.discard();
    } on Object catch (error) {
      Log.e('attachments', 'E-ATT-403', error);
    }
  }

  /// The name shown for the attachment: the picker's name, or a name made
  /// from the time for a camera photo.
  String _fileName(
    String pickerName,
    AttachmentFileType type,
    bool fromCamera,
  ) {
    final ext = type.storedExtension;
    final fallback = fromCamera ? _cameraName() : 'Attachment.$ext';
    var name = AttachmentRules.cleanFileName(
      // The camera app's own names are random; ours tell the date.
      fromCamera ? '' : pickerName,
      fallback: fallback,
    );
    // A WebP image is stored as JPEG, so its name says so.
    if (type == AttachmentFileType.webp) {
      name = AttachmentRules.withExtension(name, ext);
    }
    return AttachmentRules.cleanFileName(name, fallback: fallback);
  }

  String _cameraName() {
    final now = _clock.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'Photo_${now.year}${two(now.month)}${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}.jpg';
  }
}

// A top-level function so the closure sent to the isolate holds only the
// request, never the service or its picker.
Future<ProcessOutcome> _process(
  ProcessRequest request,
  AttachmentTaskRunner runner,
) => runner(() => processAttachment(request));
