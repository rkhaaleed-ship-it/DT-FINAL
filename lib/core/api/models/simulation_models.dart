/// POST body for CKM What-If simulation.
/// Backend loads `vitals_12h` from Cosmos using [patientId] — Flutter does not send it.
class SimulationRequest {
  const SimulationRequest({
    required this.patientId,
    required this.drugs,
    this.scenarioName,
  });

  final String patientId;
  final List<String> drugs;
  final String? scenarioName;

  Map<String, dynamic> toJson() => {
        'patient_id': patientId,
        'cafemed_drugs': drugs,
        'drugs': drugs,
        if (scenarioName != null && scenarioName!.isNotEmpty)
          'scenario_name': scenarioName,
      };
}

class TrajectoryVitalPoint {
  const TrajectoryVitalPoint({
    required this.label,
    required this.value,
    required this.unit,
    required this.errorLow,
    required this.errorHigh,
  });

  factory TrajectoryVitalPoint.fromJson(Map<String, dynamic> json) {
    return TrajectoryVitalPoint(
      label: json['label'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? '',
      errorLow: (json['error_low'] as num?)?.toDouble() ?? 0,
      errorHigh: (json['error_high'] as num?)?.toDouble() ?? 0,
    );
  }

  final String label;
  final double value;
  final String unit;
  final double errorLow;
  final double errorHigh;
}

class TrajectoryHour {
  const TrajectoryHour({
    required this.offsetHours,
    required this.vitals,
  });

  factory TrajectoryHour.fromJson(Map<String, dynamic> json) {
    final raw = json['vitals'];
    final list = raw is List
        ? raw
            .whereType<Map>()
            .map((e) => TrajectoryVitalPoint.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <TrajectoryVitalPoint>[];
    return TrajectoryHour(
      offsetHours: (json['offset_hours'] as num?)?.toInt() ?? 0,
      vitals: list,
    );
  }

  final int offsetHours;
  final List<TrajectoryVitalPoint> vitals;
}

/// One vital traced from T0 → T+1h → T+2h (acute / trajectory drugs).
class TrajectoryVitalSeries {
  const TrajectoryVitalSeries({
    required this.label,
    required this.unit,
    required this.t0,
    this.t1,
    required this.t2,
    required this.pi95,
  });

  final String label;
  final String unit;
  final double t0;
  final double? t1;
  final double t2;
  final double pi95;

  bool get hasT1 => t1 != null;
}

class SafetyCardPayload {
  const SafetyCardPayload({
    required this.title,
    required this.summary,
    required this.bullets,
    this.riskLevel,
    this.drugName,
    this.confidence,
    this.modulationNotes,
  });

  factory SafetyCardPayload.fromJson(Map<String, dynamic> json) {
    final bullets = json['bullets'];
    return SafetyCardPayload(
      title: json['title'] as String? ?? 'Treatment safety',
      summary: json['summary'] as String? ?? '',
      bullets: bullets is List
          ? bullets.map((e) => e.toString()).toList()
          : const [],
      riskLevel: json['risk_level'] as String?,
      drugName: json['drug'] as String?,
      confidence: json['confidence'] as String?,
      modulationNotes: json['modulation_notes'] as String?,
    );
  }

  final String title;
  final String summary;
  final List<String> bullets;
  final String? riskLevel;
  final String? drugName;
  final String? confidence;
  final String? modulationNotes;
}

class CafeMedResult {
  const CafeMedResult({
    required this.recommendedDrugs,
    this.ddiSafe = true,
    this.ddiPairs = 0,
    this.nVisits = 0,
    this.singleVisitWarning = false,
    this.top5,
  });

  factory CafeMedResult.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const CafeMedResult(recommendedDrugs: []);
    }
    final raw = json['recommended_drugs'];
    return CafeMedResult(
      recommendedDrugs: raw is List
          ? raw.map((e) => e.toString()).toList()
          : const [],
      ddiSafe: json['ddi_safe'] as bool? ?? true,
      ddiPairs: (json['ddi_pairs'] as num?)?.toInt() ?? 0,
      nVisits: (json['n_visits'] as num?)?.toInt() ?? 0,
      singleVisitWarning: json['single_visit_warning'] as bool? ?? false,
      top5: json['top5'] as String?,
    );
  }

  final List<String> recommendedDrugs;
  final bool ddiSafe;
  final int ddiPairs;
  final int nVisits;
  final bool singleVisitWarning;
  final String? top5;
}

/// Per-drug simulation item from Azure `simulation[]` array.
class DrugSimulationResult {
  const DrugSimulationResult({
    required this.drug,
    required this.displayMode,
    this.drugClass,
    this.confidence,
    this.acuteEffect = false,
    this.safetyNote = '',
    this.modulationNotes = '',
    this.trajectorySeries = const [],
    this.sbpT2h,
    this.heartRateT2h,
    this.glucoseT2h,
  });

  factory DrugSimulationResult.fromJson(Map<String, dynamic> json) {
    final mode = json['display_mode'] as String? ?? 'safety_card';
    final pi95Sbp = _dbl(json['pi95_sbp']);
    final pi95Hr = _dbl(json['pi95_heart_rate']);
    final pi95Glucose = _dbl(json['pi95_glucose']);

    final series = <TrajectoryVitalSeries>[];
    final t0Sbp = _dbl(json['t0_sbp']);
    final t1Sbp = _dbl(json['sim_sbp_t1h']);
    final t2Sbp = _dbl(json['sim_sbp_t2h']);
    if (t0Sbp != null && t2Sbp != null) {
      series.add(
        TrajectoryVitalSeries(
          label: 'SBP',
          unit: 'mmHg',
          t0: t0Sbp,
          t1: t1Sbp,
          t2: t2Sbp,
          pi95: pi95Sbp ?? 0,
        ),
      );
    }

    final t0Hr = _dbl(json['t0_heart_rate']);
    final t1Hr = _dbl(json['sim_heart_rate_t1h']);
    final t2Hr = _dbl(json['sim_heart_rate_t2h']);
    if (t0Hr != null && t2Hr != null) {
      series.add(
        TrajectoryVitalSeries(
          label: 'HR',
          unit: 'bpm',
          t0: t0Hr,
          t1: t1Hr,
          t2: t2Hr,
          pi95: pi95Hr ?? 0,
        ),
      );
    }

    final t0Glucose = _dbl(json['t0_glucose']);
    final t1Glucose = _dbl(json['sim_glucose_t1h']);
    final t2Glucose = _dbl(json['sim_glucose_t2h']);
    if (t0Glucose != null && t2Glucose != null) {
      series.add(
        TrajectoryVitalSeries(
          label: 'Glucose',
          unit: 'mg/dL',
          t0: t0Glucose,
          t1: t1Glucose,
          t2: t2Glucose,
          pi95: pi95Glucose ?? 0,
        ),
      );
    }

    return DrugSimulationResult(
      drug: json['drug'] as String? ?? 'Unknown',
      drugClass: json['drug_class'] as String?,
      confidence: json['confidence'] as String?,
      acuteEffect: json['acute_effect'] as bool? ?? false,
      displayMode: mode,
      safetyNote: json['safety_note'] as String? ?? '',
      modulationNotes: json['modulation_notes'] as String? ?? '',
      trajectorySeries: series,
      sbpT2h: t2Sbp,
      heartRateT2h: t2Hr,
      glucoseT2h: t2Glucose,
    );
  }

  final String drug;
  final String? drugClass;
  final String? confidence;
  final bool acuteEffect;
  final String displayMode;
  final String safetyNote;
  final String modulationNotes;
  final List<TrajectoryVitalSeries> trajectorySeries;
  final double? sbpT2h;
  final double? heartRateT2h;
  final double? glucoseT2h;

  bool get isTrajectory =>
      displayMode == 'trajectory' && trajectorySeries.isNotEmpty;

  bool get isSafetyCard =>
      displayMode == 'safety_card' || displayMode == 'safety';

  SafetyCardPayload toSafetyPayload() {
    final bullets = <String>[
      if (modulationNotes.isNotEmpty) modulationNotes,
      if (sbpT2h != null) 'Projected SBP at T+2h: ${sbpT2h!.toStringAsFixed(0)} mmHg',
      if (heartRateT2h != null)
        'Projected HR at T+2h: ${heartRateT2h!.toStringAsFixed(0)} bpm',
      if (glucoseT2h != null)
        'Projected glucose at T+2h: ${glucoseT2h!.toStringAsFixed(0)} mg/dL',
    ];
    return SafetyCardPayload(
      title: drug,
      summary: safetyNote.isNotEmpty
          ? safetyNote
          : 'No acute vital effect expected for this regimen.',
      bullets: bullets,
      riskLevel: confidence?.toLowerCase() == 'low' ? 'moderate' : null,
      drugName: drug,
      confidence: confidence,
      modulationNotes: modulationNotes,
    );
  }

  static double? _dbl(dynamic v) => (v as num?)?.toDouble();
}

class SimulationResponse {
  const SimulationResponse({
    this.cafemedSource,
    this.cafemed,
    this.drugResults = const [],
    this.displayMode = 'mixed',
    this.trajectory,
    this.safety,
    this.metrics,
    this.drugs,
    this.usedMockFallback = false,
  });

  factory SimulationResponse.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('simulation')) {
      final simRaw = json['simulation'];
      final items = simRaw is List
          ? simRaw
              .whereType<Map>()
              .map((e) => DrugSimulationResult.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <DrugSimulationResult>[];

      final drugsRaw = json['requested_drugs'] ?? json['drugs'];
      List<String>? drugs;
      if (drugsRaw is List) {
        drugs = drugsRaw.map((e) => e.toString()).toList();
      }

      return SimulationResponse(
        cafemedSource: json['cafemed_source'] as String?,
        cafemed: CafeMedResult.fromJson(
          json['cafemed'] is Map
              ? Map<String, dynamic>.from(json['cafemed'] as Map)
              : null,
        ),
        drugResults: items,
        drugs: drugs ?? items.map((e) => e.drug).toList(),
        usedMockFallback: json['_mock'] == true,
      );
    }

    final mode = json['display_mode'] as String? ?? 'safety';
    final trajRaw = json['trajectory'];
    List<TrajectoryHour>? trajectory;
    if (trajRaw is List) {
      trajectory = trajRaw
          .whereType<Map>()
          .map((e) => TrajectoryHour.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    SafetyCardPayload? safety;
    final safetyRaw = json['safety'];
    if (safetyRaw is Map) {
      safety = SafetyCardPayload.fromJson(Map<String, dynamic>.from(safetyRaw));
    }

    final metricsRaw = json['metrics'];
    Map<String, dynamic>? metrics;
    if (metricsRaw is Map) {
      metrics = Map<String, dynamic>.from(metricsRaw);
    }

    final drugsRaw = json['drugs'];
    List<String>? drugs;
    if (drugsRaw is List) {
      drugs = drugsRaw.map((e) => e.toString()).toList();
    }

    return SimulationResponse(
      displayMode: mode,
      trajectory: trajectory,
      safety: safety,
      metrics: metrics,
      drugs: drugs,
      usedMockFallback: json['_mock'] == true,
    );
  }

  final String? cafemedSource;
  final CafeMedResult? cafemed;
  final List<DrugSimulationResult> drugResults;
  final String displayMode;
  final List<TrajectoryHour>? trajectory;
  final SafetyCardPayload? safety;
  final Map<String, dynamic>? metrics;
  final List<String>? drugs;
  final bool usedMockFallback;

  bool get isProductionFormat => drugResults.isNotEmpty;

  bool get isTrajectory =>
      isProductionFormat
          ? drugResults.any((d) => d.isTrajectory)
          : displayMode == 'trajectory';

  bool get isSafety =>
      isProductionFormat
          ? drugResults.any((d) => d.isSafetyCard)
          : displayMode == 'safety' || safety != null;

  bool get hasDisplayPayload =>
      drugResults.isNotEmpty ||
      (trajectory != null && trajectory!.isNotEmpty) ||
      safety != null;
}
