import 'package:ckm_raqib_twin_pro/core/api/ckm_drug_parser.dart';
import 'package:flutter_test/flutter_test.dart';

/// Smoke test — full app boot requires Firebase + EasyLocalization (see README).
void main() {
  test('treatment input normalizes to drug list for simulation API', () {
    final drugs = CkmDrugParser.parseTreatmentInput('Insulin, Metformin');
    expect(drugs, ['Insulin', 'Metformin']);
    expect(CkmDrugParser.inferDisplayMode(drugs), 'trajectory');
  });
}
