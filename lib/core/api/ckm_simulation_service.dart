import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../data/ckm_repository.dart';
import '../config/api_config.dart';
import '../config/app_config.dart';
import '../logging/safe_log.dart' show safeLogDeveloper;
import 'ckm_drug_parser.dart';
import 'models/simulation_models.dart';

/// Calls Azure CKM simulation API. Vitals history is resolved server-side from Cosmos.
class CkmSimulationService {
  CkmSimulationService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<SimulationResponse> runSimulation({
    required String patientId,
    required String treatmentText,
    String? scenarioName,
  }) async {
    final drugs = CkmDrugParser.parseTreatmentInput(treatmentText);
    if (drugs.isEmpty) {
      throw SimulationException('Enter at least one medication name.');
    }

    final request = SimulationRequest(
      patientId: patientId,
      drugs: drugs,
      scenarioName: scenarioName,
    );

    if (AppConfig.offlineReviewMode || ApiConfig.useMockSimulationFallback) {
      return _mockResponse(patientId: patientId, drugs: drugs);
    }

    if (!ApiConfig.isConfigured) {
      return _mockResponse(patientId: patientId, drugs: drugs);
    }

    try {
      final response = await _client
          .post(
            ApiConfig.simulateUri(),
            headers: ApiConfig.jsonHeaders,
            body: jsonEncode(request.toJson()),
          )
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final parsed = SimulationResponse.fromJson(decoded);
          if (!parsed.hasDisplayPayload) {
            throw SimulationException(
              'Simulation API returned no trajectory or safety payload.',
            );
          }
          return parsed;
        }
        throw SimulationException('Invalid simulation response format.');
      }

      final bodySnippet = response.body.length > 120
          ? '${response.body.substring(0, 120)}…'
          : response.body;
      safeLogDeveloper('sim_http', response.statusCode);
      throw SimulationException(
        'Simulation failed (HTTP ${response.statusCode}). $bodySnippet',
      );
    } on SimulationException {
      rethrow;
    } catch (e, st) {
      safeLogDeveloper('sim_error', e);
      if (kDebugMode) {
        debugPrintStack(stackTrace: st);
      }
      if (ApiConfig.useMockSimulationFallback) {
        return _mockResponse(patientId: patientId, drugs: drugs);
      }
      throw SimulationException(
        'Unable to reach CKM simulation service. Check network and API URL.',
      );
    }
  }

  SimulationResponse _mockResponse({
    required String patientId,
    required List<String> drugs,
  }) {
    var p = CKMRepository.selectedPatient;
    for (final candidate in CKMRepository.patients) {
      if (candidate.id == patientId) {
        p = candidate;
        break;
      }
    }

    final sbp = _parseSbp(p.bp);
    final hr = p.twin.heartRateBpm.toDouble();
    final glucose = p.twin.glucoseMgDl.toDouble();

    final simulation = drugs.map((drug) {
      if (CkmDrugParser.isAcuteDrug(drug)) {
        return DrugSimulationResult(
          drug: drug,
          drugClass: 'Acute agent',
          confidence: 'HIGH',
          acuteEffect: true,
          displayMode: 'trajectory',
          modulationNotes: 'Mock renal modulation for demo (eGFR ${p.egfr}).',
          trajectorySeries: [
            TrajectoryVitalSeries(
              label: 'SBP',
              unit: 'mmHg',
              t0: sbp,
              t1: sbp - 4,
              t2: sbp - 10,
              pi95: 8,
            ),
            TrajectoryVitalSeries(
              label: 'HR',
              unit: 'bpm',
              t0: hr,
              t1: hr - 2,
              t2: hr - 5,
              pi95: 4,
            ),
            TrajectoryVitalSeries(
              label: 'Glucose',
              unit: 'mg/dL',
              t0: glucose,
              t1: glucose - 8,
              t2: glucose - 18,
              pi95: 12,
            ),
          ],
          sbpT2h: sbp - 10,
          heartRateT2h: hr - 5,
          glucoseT2h: glucose - 18,
        );
      }

      return DrugSimulationResult(
        drug: drug,
        drugClass: 'Chronic therapy',
        confidence: 'MEDIUM',
        displayMode: 'safety_card',
        safetyNote:
            'No acute vital effect expected. Full metabolic/BP effect in weeks.',
        modulationNotes:
            'Monitor eGFR and potassium; align targets with CKM stage ${p.stage}.',
        sbpT2h: sbp - 2,
      );
    }).toList();

    return SimulationResponse(
      cafemedSource: 'caller_override',
      cafemed: CafeMedResult(
        recommendedDrugs: drugs,
        ddiSafe: drugs.length <= 3,
        ddiPairs: drugs.length > 3 ? 1 : 0,
        nVisits: 2,
        top5: drugs.take(5).join(';'),
      ),
      drugResults: simulation,
      drugs: drugs,
      usedMockFallback: true,
    );
  }

  static double _parseSbp(String bp) {
    final parts = bp.split('/');
    return double.tryParse(parts.first.trim()) ?? 120;
  }
}

class SimulationException implements Exception {
  SimulationException(this.message);
  final String message;

  @override
  String toString() => message;
}
