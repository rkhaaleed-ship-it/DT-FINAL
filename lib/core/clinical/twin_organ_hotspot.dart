import '../../data/patient_twin_metrics.dart';

/// Anatomical overlay anchor on the body twin (viewport-normalized 0–1).
enum TwinOrgan {
  heart,
  lungs,
  diabetes,
  kidneys,
}

class TwinOrganHotspot {
  const TwinOrganHotspot({
    required this.organ,
    required this.vx,
    required this.vy,
  });

  final TwinOrgan organ;

  /// Horizontal position across the twin viewport (0 = left edge, 1 = right).
  final double vx;

  /// Vertical position across the twin viewport (0 = top, 1 = bottom).
  final double vy;

  int riskScore(PatientTwinMetrics metrics) {
    return switch (organ) {
      TwinOrgan.heart => metrics.riskCardio,
      TwinOrgan.lungs => respiratoryStress(metrics),
      TwinOrgan.diabetes => metrics.riskDiabetes,
      TwinOrgan.kidneys => metrics.riskKidney,
    };
  }

  /// Respiratory stress proxy: SpO₂ + cardio load (twin-derived, mock-ready for API).
  static int respiratoryStress(PatientTwinMetrics m) {
    final spo2Gap = (100 - m.spo2).clamp(0, 25);
    final composite = (spo2Gap * 2.4 + m.riskCardio * 0.35).round();
    return composite.clamp(0, 100);
  }

  /// Standing male body — front view, male_body.gltf (static full-body camera).
  ///
  /// Screen right = patient anatomical left (heart).
  static const defaultLayout = <TwinOrganHotspot>[
    TwinOrganHotspot(organ: TwinOrgan.heart, vx: 0.525, vy: 0.345),
    TwinOrganHotspot(organ: TwinOrgan.lungs, vx: 0.500, vy: 0.325),
    TwinOrganHotspot(organ: TwinOrgan.diabetes, vx: 0.500, vy: 0.405),
    TwinOrganHotspot(organ: TwinOrgan.kidneys, vx: 0.475, vy: 0.440),
  ];
}
