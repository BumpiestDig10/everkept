import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/export_pdf/domain/report_plan.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';

import '../../timeline/domain/timeline_test_data.dart';

import 'report_planner_test_data.dart';

void main() {
  _withoutTimelineTests();
  _captionTests();
}

void _withoutTimelineTests() {
  group('ReportPlanner without the timeline (Q-55)', () {
    test('UT-PDF-13 the sections come in order, each on a new page', () {
      final plan = planReport(
        records: mixedRecords(),
        medicines: [
          medicineRecord('m1', const MedicineInput(name: 'Medicine A')),
        ],
        includeTimeline: false,
        length: 2,
      );
      expect(plan.sections, [
        ReportSection.header,
        ReportSection.doctorVisits,
        ReportSection.medicines,
        ReportSection.doses,
        ReportSection.food,
        ReportSection.activities,
        ReportSection.symptoms,
      ]);
      for (var i = 0; i < plan.elements.length; i++) {
        final e = plan.elements[i];
        if (e is ReportHeading && e.level == 1) {
          expect(plan.elements[i - 1], isA<ReportPageBreak>());
        }
      }
      expect(
        unitTexts(plan).where((t) => t.startsWith('Sun, ')),
        isEmpty,
        reason: 'no day-by-day timeline',
      );
    });

    test('UT-PDF-13 each record of the window is listed once, with its '
        'fields, oldest first', () {
      final plan = planReport(
        records: mixedRecords(),
        medicines: [
          medicineRecord('m1', const MedicineInput(name: 'Medicine A')),
        ],
        includeTimeline: false,
        length: 2,
        attachments: {
          'f2': [reportAttachment('x1', 'lunch.jpg')],
          'a1': [reportAttachment('x2', 'bed.jpg')],
          'd1': [reportAttachment('x3', 'strip.jpg')],
        },
      );
      expect(sectionHeadings(plan, ReportSection.doses), hasLength(1));
      expect(
        sectionHeadings(plan, ReportSection.doses).single,
        contains('Medicine A'),
      );
      // The top block (no time) first, then the timed lunch.
      final food = sectionHeadings(plan, ReportSection.food);
      expect(food, hasLength(2));
      expect(food[0], contains('Biscuits'));
      expect(food[0], startsWith('Recorded at'));
      expect(food[1], '~1:00 PM IST · Food/drink: Lunch');
      expect(sectionHeadings(plan, ReportSection.activities), hasLength(1));
      final texts = unitTexts(plan);
      expect(texts, contains('Notes: Chemist had no Medicine A'));
      expect(texts, contains('Notes: Plain'));
      expect(texts, contains('Notes: Slept well'));
      expect(texts, contains('Attachments: lunch.jpg'));
      expect(texts, contains('Attachments: bed.jpg'));
      expect(texts, contains('Attachments: strip.jpg'));
    });

    test('UT-PDF-13 only the ticked categories get a section', () {
      final plan = planReport(
        records: mixedRecords(),
        categories: {TimelineCategory.food},
        includeTimeline: false,
      );
      expect(plan.sections, [ReportSection.header, ReportSection.food]);
    });

    test('UT-PDF-13 with the timeline the three sections are not added', () {
      final sections = planReport(records: mixedRecords()).sections;
      expect(sections, contains(ReportSection.timeline));
      expect(sections, isNot(contains(ReportSection.doses)));
      expect(sections, isNot(contains(ReportSection.food)));
      expect(sections, isNot(contains(ReportSection.activities)));
    });

    test('UT-PDF-13 each section and the appendix follow a page-break '
        'hint', () {
      final plan = planReport(
        records: mixedRecords(),
        medicines: [
          medicineRecord('m1', const MedicineInput(name: 'Medicine A')),
        ],
        includeAttachments: true,
        attachments: {
          'f2': [reportAttachment('x1', 'lunch.jpg')],
        },
      );
      for (var i = 0; i < plan.elements.length; i++) {
        final e = plan.elements[i];
        if (e is ReportHeading &&
            e.level == 1 &&
            e.section != ReportSection.timeline) {
          expect(plan.elements[i - 1], isA<ReportPageBreak>(), reason: '$i');
        }
      }
      expect(plan.sections.last, ReportSection.appendix);
    });
  });
}

void _captionTests() {
  group('ReportPlanner appendix captions (Q-55)', () {
    test('UT-PDF-14 a medicine caption uses the course start date, else '
        '"Recorded at"; a food caption uses its own date', () {
      final plan = planReport(
        records: TimelineRecords(
          food: [
            foodRecord(
              'f1',
              FoodEntryInput(description: 'Lunch', start: at(reportDay, 13, 0)),
            ),
          ],
        ),
        medicines: [
          medicineRecord(
            'm1',
            const MedicineInput(
              name: 'Medicine A',
              courseStartDate: '2026-11-10',
            ),
          ),
          medicineRecord('m2', const MedicineInput(name: 'Medicine B')),
        ],
        includeAttachments: true,
        attachments: {
          'f1': [reportAttachment('x1', 'lunch.jpg')],
          'm1': [reportAttachment('x2', 'a.jpg')],
          'm2': [reportAttachment('x3', 'b.jpg')],
        },
      );
      final captions = {
        for (final s in plan.slots) s.attachmentId: s.caption.text,
      };
      expect(
        captions['x1'],
        'lunch.jpg · Other · Food/drink: Lunch · 15 Nov 2026',
      );
      expect(
        captions['x2'],
        'a.jpg · Other · Medicine: Medicine A · 10 Nov 2026',
      );
      expect(
        captions['x3'],
        'b.jpg · Other · Medicine: Medicine B · Recorded at 15 Nov 2026',
      );
    });

    test('UT-PDF-14 with the appendix no record lists names; without it the '
        'timeline line stays and a names line follows it', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'f1',
            FoodEntryInput(description: 'Lunch', start: at(reportDay, 13, 0)),
          ),
        ],
      );
      final attachments = {
        'f1': [reportAttachment('x1', 'lunch.jpg')],
      };
      final withAppendix = unitTexts(
        planReport(
          records: records,
          includeAttachments: true,
          attachments: attachments,
        ),
      );
      expect(withAppendix.where((t) => t.startsWith('Attachments:')), isEmpty);
      final without = planReport(records: records, attachments: attachments);
      final texts = unitTexts(without);
      final i = texts.indexOf('~1:00 PM IST · Food/drink: Lunch');
      expect(i, greaterThan(-1));
      expect(texts[i + 1], 'Attachments: lunch.jpg');
      final names = without.elements.whereType<ReportText>().firstWhere(
        (e) => e.unit.text == 'Attachments: lunch.jpg',
      );
      expect(names.indentPt, 24);
      expect(without.sections, isNot(contains(ReportSection.appendix)));
    });

    test('UT-PDF-14 no attachment in the report: no appendix heading', () {
      final plan = planReport(includeAttachments: true);
      expect(plan.sections, isNot(contains(ReportSection.appendix)));
    });
  });
}
