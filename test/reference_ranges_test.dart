import 'package:flutter_test/flutter_test.dart';
import 'package:ckm_raqib_twin_pro/core/clinical/reference_ranges.dart';

void main() {
  test('_hba1cIssue rejects implausible values', () {
    expect(hba1cIssue(hba1c: 2.0, age: 40), isNotNull);
    expect(hba1cIssue(hba1c: 7.2, age: 50), isNull);
  });

  test('_egfrIssue rejects out of range', () {
    expect(egfrIssue(egfr: -1, age: 50), isNotNull);
    expect(egfrIssue(egfr: 45, age: 60), isNull);
  });
}
