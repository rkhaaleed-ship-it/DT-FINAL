/// Sensor / RTDB connectivity for honest LIVE indicators.
enum SensorConnectionState {
  unknown,
  connecting,
  connected,
  stale,
  offline,
  demo;

  bool get showsLiveLabel => this == SensorConnectionState.connected;

  bool get showsConnectedLabel =>
      this == SensorConnectionState.connected ||
      this == SensorConnectionState.stale;

  String get uiLabel => switch (this) {
        SensorConnectionState.connected => 'LIVE',
        SensorConnectionState.connecting => 'CONNECTING',
        SensorConnectionState.stale => 'STALE',
        SensorConnectionState.offline => 'OFFLINE',
        SensorConnectionState.demo => 'DEMO',
        SensorConnectionState.unknown => '—',
      };

  static SensorConnectionState fromJson(Object? v) {
    final s = v?.toString().toLowerCase();
    return SensorConnectionState.values.firstWhere(
      (e) => e.name == s,
      orElse: () => SensorConnectionState.unknown,
    );
  }
}

class SensorChannelStatus {
  const SensorChannelStatus({
    this.heartRate = false,
    this.bloodPressure = false,
    this.glucose = false,
    this.updatedAt,
  });

  final bool heartRate;
  final bool bloodPressure;
  final bool glucose;
  final DateTime? updatedAt;

  bool get anyOnline => heartRate || bloodPressure || glucose;

  SensorConnectionState deriveConnection({required bool hasRecentData}) {
    if (!anyOnline) return SensorConnectionState.offline;
    if (!hasRecentData) return SensorConnectionState.stale;
    return SensorConnectionState.connected;
  }

  Map<String, dynamic> toJson() => {
        'heart_rate': heartRate,
        'blood_pressure': bloodPressure,
        'glucose': glucose,
        if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
      };

  factory SensorChannelStatus.fromRtdbChannels(Map<String, dynamic>? channels) {
    if (channels == null) {
      return const SensorChannelStatus();
    }
    bool on(String key) {
      final v = channels[key];
      if (v is bool) return v;
      if (v is String) {
        return v.toLowerCase() == 'online' || v == '1';
      }
      if (v is num) return v != 0;
      return false;
    }

    return SensorChannelStatus(
      heartRate: on('heart_rate'),
      bloodPressure: on('blood_pressure'),
      glucose: on('glucose'),
    );
  }
}
