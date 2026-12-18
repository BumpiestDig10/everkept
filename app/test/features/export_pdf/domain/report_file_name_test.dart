import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/export_pdf/domain/report_file_name.dart';

String _name(String profile) => reportFileName(
  profileName: profile,
  fromDate: '2026-11-09',
  toDate: '2026-11-15',
);

void main() {
  const end = '2026-11-09_to_2026-11-15.pdf';

  test('UT-PDF-05 the file name keeps only ASCII letters, digits, - and _', () {
    expect(_name('Asha / Mom'), 'Everkept_AshaMom_$end');
    expect(_name('Anne-Marie'), 'Everkept_Anne-Marie_$end');
    expect(_name('a_b 9'), 'Everkept_a_b9_$end');
    expect(_name(r'A/:*?"<>|\.B'), 'Everkept_AB_$end');
    expect(_name('Ünal'), 'Everkept_nal_$end');
  });

  test('UT-PDF-05 a name with nothing left becomes Profile', () {
    expect(_name('आशा'), 'Everkept_Profile_$end');
    expect(_name(' . '), 'Everkept_Profile_$end');
  });
}
