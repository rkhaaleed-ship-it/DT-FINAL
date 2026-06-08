import 'package:ckm_raqib_twin_pro/core/api/ckm_drug_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CkmDrugParser', () {
    test('splits comma-separated medications into API drug array', () {
      expect(
        CkmDrugParser.parseTreatmentInput('Metformin, Losartan'),
        ['Metformin', 'Losartan'],
      );
    });

    test('strips dose tokens from drug names', () {
      expect(
        CkmDrugParser.parseTreatmentInput('25mg Metformin, 50mg Losartan'),
        ['Metformin', 'Losartan'],
      );
    });

    test('classifies acute drugs for trajectory mode', () {
      expect(CkmDrugParser.isAcuteDrug('Insulin'), isTrue);
      expect(CkmDrugParser.isAcuteDrug('Furosemide'), isTrue);
      expect(CkmDrugParser.inferDisplayMode(['Insulin']), 'trajectory');
    });

    test('classifies chronic drugs for safety card mode', () {
      expect(CkmDrugParser.isSlowDrug('Metformin'), isTrue);
      expect(CkmDrugParser.inferDisplayMode(['Metformin', 'Losartan']), 'safety');
    });
  });
}
