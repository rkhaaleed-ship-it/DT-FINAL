import 'package:ckm_raqib_twin_pro/core/api/models/simulation_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SimulationResponse', () {
    test('parses production simulation array with trajectory drug', () {
      final response = SimulationResponse.fromJson({
        'simulation': [
          {
            'drug': 'Insulin',
            'display_mode': 'trajectory',
            't0_sbp': 140,
            'sim_sbp_t1h': 136,
            'sim_sbp_t2h': 130,
            'pi95_sbp': 8,
            't0_heart_rate': 78,
            'sim_heart_rate_t1h': 76,
            'sim_heart_rate_t2h': 74,
            'pi95_heart_rate': 4,
          },
        ],
      });

      expect(response.isProductionFormat, isTrue);
      expect(response.drugResults.single.isTrajectory, isTrue);
      expect(response.drugResults.single.trajectorySeries, isNotEmpty);
    });

    test('parses safety card drug payload', () {
      final response = SimulationResponse.fromJson({
        'simulation': [
          {
            'drug': 'Metformin',
            'display_mode': 'safety_card',
            'safety_note': 'No acute effect expected.',
            'modulation_notes': 'Monitor eGFR.',
          },
        ],
      });

      expect(response.drugResults.single.isSafetyCard, isTrue);
      expect(
        response.drugResults.single.toSafetyPayload().summary,
        contains('No acute effect'),
      );
    });
  });
}
