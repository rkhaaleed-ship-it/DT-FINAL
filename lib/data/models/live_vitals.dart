import 'sensor_connection_state.dart';

/// Overlay for manual + sensor vitals (RTDB / API).
class LiveVitals {
  const LiveVitals({
    this.glucoseMgDl,
    this.weightKg,
    this.bloodPressure,
    this.heartRateBpm,
    this.spo2,
    this.temperatureC,
    this.updatedAt,
    this.connection = SensorConnectionState.unknown,
    this.source = LiveVitalsSource.unknown,
  });

  final int? glucoseMgDl;
  final double? weightKg;
  final String? bloodPressure;
  final int? heartRateBpm;
  final int? spo2;
  final double? temperatureC;
  final DateTime? updatedAt;
  final SensorConnectionState connection;
  final LiveVitalsSource source;

  bool get isStale {
    if (updatedAt == null) return true;
    return DateTime.now().difference(updatedAt!) > const Duration(minutes: 5);
  }

  bool get isLive =>
      connection == SensorConnectionState.connected && !isStale;

  LiveVitals copyWith({
    int? glucoseMgDl,
    double? weightKg,
    String? bloodPressure,
    int? heartRateBpm,
    int? spo2,
    double? temperatureC,
    DateTime? updatedAt,
    SensorConnectionState? connection,
    LiveVitalsSource? source,
  }) {
    return LiveVitals(
      glucoseMgDl: glucoseMgDl ?? this.glucoseMgDl,
      weightKg: weightKg ?? this.weightKg,
      bloodPressure: bloodPressure ?? this.bloodPressure,
      heartRateBpm: heartRateBpm ?? this.heartRateBpm,
      spo2: spo2 ?? this.spo2,
      temperatureC: temperatureC ?? this.temperatureC,
      updatedAt: updatedAt ?? this.updatedAt,
      connection: connection ?? this.connection,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toJson() => {
        if (glucoseMgDl != null) 'glucose_mg_dl': glucoseMgDl,
        if (weightKg != null) 'weight_kg': weightKg,
        if (bloodPressure != null) 'blood_pressure': bloodPressure,
        if (heartRateBpm != null) 'heart_rate_bpm': heartRateBpm,
        if (spo2 != null) 'spo2': spo2,
        if (temperatureC != null) 'temperature_c': temperatureC,
        if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
        'connection': connection.name,
        'source': source.name,
      };

  factory LiveVitals.fromJson(Map<String, dynamic> json) {
    return LiveVitals(
      glucoseMgDl: _int(json['glucose_mg_dl'] ?? json['glucose']),
      weightKg: _double(json['weight_kg'] ?? json['weight']),
      bloodPressure: json['blood_pressure']?.toString() ?? json['pressure']?.toString(),
      heartRateBpm: _int(json['heart_rate_bpm'] ?? json['heart_rate']),
      spo2: _int(json['spo2']),
      temperatureC: _double(json['temperature_c'] ?? json['temperature']),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
      connection: SensorConnectionState.fromJson(json['connection']),
      source: LiveVitalsSource.fromJson(json['source']),
    );
  }

  static int? _int(Object? v) {
    if (v == null) return null;
    if (v is num) return v.round();
    return int.tryParse(v.toString());
  }

  static double? _double(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}

enum LiveVitalsSource {
  unknown,
  manual,
  sensor,
  merged;

  static LiveVitalsSource fromJson(Object? v) {
    final s = v?.toString().toLowerCase();
    return LiveVitalsSource.values.firstWhere(
      (e) => e.name == s,
      orElse: () => LiveVitalsSource.unknown,
    );
  }
}
