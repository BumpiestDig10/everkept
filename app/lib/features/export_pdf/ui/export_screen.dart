import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/security/security_providers.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_format.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/time/zone_ref.dart';
import '../../../core/ui/arb_time_label_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/attachment_label.dart';
import '../../profiles/providers.dart';
import '../../timeline/domain/timeline_category.dart';
import '../../timeline/domain/timeline_length.dart';
import '../data/export_failure.dart';
import '../data/export_request.dart';
import '../data/export_session.dart';
import '../data/pdf_export_service.dart';
import '../domain/pdf_export_error.dart';
import '../providers.dart';
import 'arb_report_texts.dart';
import 'export_dialogs.dart';
import 'export_result_view.dart';
import 'export_texts.dart';
import 'export_wording.dart';

/// `/more/export` (F-20): the window, what goes in, [Create PDF], the four
/// progress stages, then a preview of page 1 with [Save] and [Share].
class ExportScreen extends ConsumerStatefulWidget {
  /// Creates the screen, filled in as the timeline passed it (or with one day
  /// ending today and every category).
  const ExportScreen({
    super.key,
    required this.wording,
    this.initialStart,
    this.initialLength,
    this.initialCategories,
  });

  /// The controls and words of other features' screens.
  final ExportWording wording;

  /// The start date, `YYYY-MM-DD`.
  final String? initialStart;

  /// The window length.
  final TimelineLength? initialLength;

  /// The ticked categories.
  final Set<TimelineCategory>? initialCategories;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  late TimelineLength _length = widget.initialLength ?? TimelineLength.day;
  late Set<TimelineCategory> _categories =
      widget.initialCategories ?? TimelineCategory.all;

  /// The start the user picked, or `null` for the latest allowed start.
  late String? _picked = widget.initialStart;

  bool _timeline = true;
  bool _attachments = false;

  /// The stage of a running export, or `null`.
  ExportStage? _stage;
  ExportSession? _session;
  PdfExportErrorKind? _failure;

  /// True while a warning, a dialog or a sheet is open.
  bool _handingOver = false;

  @override
  void dispose() {
    // No temp file stays after the screen is left (Q-61).
    final session = _session;
    if (session != null) unawaited(session.close());
    super.dispose();
  }

  String _today(ZoneRef? zone) {
    final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    if (zone != null) return zone.localAt(nowMs).localDate;
    return LocalDate.fromUtc(
      DateTime.fromMillisecondsSinceEpoch(nowMs, isUtc: true),
    );
  }

  /// The start-date rule of the timeline (D-24, Q-6).
  String _start(ZoneRef? zone) {
    final today = _today(zone);
    final picked = _picked;
    return picked == null
        ? latestAllowedStart(today, _length.days)
        : clampStart(picked, today, _length.days);
  }

  Future<void> _pickDate() async {
    final zone = ref.read(displayZoneProvider).value;
    final latest = DateTime.parse(
      latestAllowedStart(_today(zone), _length.days),
    );
    final chosen = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_start(zone)),
      firstDate: DateTime(2000),
      lastDate: latest,
    );
    if (chosen == null || !mounted) return;
    setState(
      () => _picked = LocalDate.format(chosen.year, chosen.month, chosen.day),
    );
  }

  void _setLength(TimelineLength length) => setState(() {
    _length = length;
    final picked = _picked;
    if (picked != null) {
      final zone = ref.read(displayZoneProvider).value;
      _picked = clampStart(picked, _today(zone), length.days);
    }
  });

  Future<void> _create(String profileId, ZoneRef zone) async {
    if (_stage != null) return;
    final texts = AppLocalizations.of(context);
    final request = ExportRequest(
      profileId: profileId,
      startDate: _start(zone),
      lengthDays: _length.days,
      categories: _categories,
      includeTimeline: _timeline,
      includeAttachments: _attachments,
      zone: zone,
      generatedAtUtcMs: ref
          .read(clockProvider)
          .now()
          .toUtc()
          .millisecondsSinceEpoch,
      texts: ArbReportTexts(
        texts,
        base: widget.wording.timelineTexts(texts),
        labelNames: {
          for (final label in AttachmentLabel.values)
            label: widget.wording.attachmentLabel(texts, label),
        },
      ),
      visitLabel: (visit) => widget.wording.visitText(texts, visit),
      use24Hour: ref.read(use24HourProvider).value ?? false,
    );
    final service = ref.read(pdfExportServiceProvider);
    setState(() {
      _stage = ExportStage.planning;
      _failure = null;
    });
    try {
      final session = await service.create(
        request,
        onStage: (stage) {
          if (mounted) setState(() => _stage = stage);
        },
        confirmLarge: (megabytes) async =>
            mounted && await confirmLargeExport(context, megabytes),
        confirmWithoutAttachments: () async {
          if (!mounted) return false;
          final goOn = await confirmWithoutAttachments(context);
          if (goOn && mounted) setState(() => _attachments = false);
          return goOn;
        },
        isCancelled: () => !mounted,
      );
      if (!mounted) {
        await session?.close();
        return;
      }
      setState(() {
        _stage = null;
        _session = session;
      });
    } on PdfExportError catch (error) {
      if (!mounted) return;
      setState(() {
        _stage = null;
        _failure = error.kind;
      });
    }
  }

  /// [Save] or [Share]: the warning every time, then the dialog or sheet.
  Future<void> _handOver({required bool save}) async {
    final session = _session;
    if (session == null || _handingOver) return;
    _handingOver = true;
    final output = ref.read(pdfOutputProvider);
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failedText = save
        ? texts.export_saveFailed
        : texts.export_shareFailed;
    try {
      if (!await confirmUnencrypted(context) || !mounted) return;
      var saved = false;
      final result = await session.deliver(
        save
            ? (path, name) async => saved = await output.save(path, name)
            : output.share,
      );
      if (!mounted) return;
      if (result == DeliverResult.failed) {
        messenger.showSnackBar(SnackBar(content: Text(failedText)));
      } else if (saved) {
        await showSaved(context);
      }
    } on Object catch (error) {
      // A new temp file could not be written; the PDF stays offered.
      if (!mounted) return;
      final full =
          pdfExportErrorFor(error).kind == PdfExportErrorKind.storageFull;
      messenger.showSnackBar(
        SnackBar(content: Text(full ? texts.export_errorStorage : failedText)),
      );
    } finally {
      _handingOver = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final session = _session;
    final stage = _stage;
    return Scaffold(
      appBar: AppBar(title: Text(texts.more_export)),
      body: session != null
          ? ExportResultView(
              pdf: session.bytes,
              rasterizer: ref.watch(exportRasterizerProvider),
              onSave: () => unawaited(_handOver(save: true)),
              onShare: () => unawaited(_handOver(save: false)),
            )
          : stage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Text(exportStageText(texts, stage)),
                  ),
                ],
              ),
            )
          : _options(context, texts),
    );
  }

  Widget _options(BuildContext context, AppLocalizations texts) {
    final profileId = ref.watch(activeProfileIdProvider).value;
    final zone = ref.watch(displayZoneProvider).value;
    ref.watch(use24HourProvider);
    final nowMs = ref.watch(clockProvider).now().toUtc().millisecondsSinceEpoch;
    final failure = _failure;
    final nothing = _categories.isEmpty;
    return ListView(
      children: [
        if (failure != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              exportErrorText(texts, failure),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        widget.wording.controls(
          startDate: _start(zone),
          length: _length,
          categories: _categories,
          zoneText: zone == null
              ? ''
              : texts.timeline_timesShownIn(
                  TimeFormat(texts: ArbTimeLabelTexts(texts))
                      .zoneLabel(zone, nowMs),
                ),
          onPickDate: _pickDate,
          onLength: _setLength,
          onCategory: (category, on) => setState(
            () => _categories = {
              ..._categories.where((c) => c != category),
              if (on) category,
            },
          ),
        ),
        CheckboxListTile(
          title: Text(texts.export_timeline),
          value: _timeline,
          onChanged: (on) => setState(() => _timeline = on ?? false),
        ),
        CheckboxListTile(
          title: Text(texts.export_includeAttachments),
          value: _attachments,
          onChanged: (on) => setState(() => _attachments = on ?? false),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (nothing)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(texts.export_chooseSomething),
                ),
              FilledButton(
                onPressed: nothing || profileId == null || zone == null
                    ? null
                    : () => unawaited(_create(profileId, zone)),
                child: Text(texts.export_create),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
