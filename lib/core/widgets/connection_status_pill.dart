import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../data/models/sensor_connection_state.dart';

/// Honest connectivity pill for patient/doctor monitoring UI.
class ConnectionStatusPill extends StatelessWidget {
  const ConnectionStatusPill({
    super.key,
    required this.state,
    this.liveLabel = 'LIVE',
    this.connectedLabel = 'Connected',
  });

  final SensorConnectionState state;
  final String liveLabel;
  final String connectedLabel;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border, label) = switch (state) {
      SensorConnectionState.connected => (
          const Color(0xFFDCFCE7),
          const Color(0xFF15803D),
          const Color(0xFFBBF7D0),
          liveLabel.tr(),
        ),
      SensorConnectionState.connecting => (
          const Color(0xFFFEF9C3),
          const Color(0xFFA16207),
          const Color(0xFFFDE68A),
          'CONNECTING'.tr(),
        ),
      SensorConnectionState.stale => (
          const Color(0xFFFFEDD5),
          const Color(0xFFC2410C),
          const Color(0xFFFED7AA),
          'STALE'.tr(),
        ),
      SensorConnectionState.offline => (
          const Color(0xFFF3F4F6),
          const Color(0xFF6B7280),
          const Color(0xFFE5E7EB),
          'OFFLINE'.tr(),
        ),
      SensorConnectionState.demo => (
          const Color(0xFFEFF6FF),
          const Color(0xFF2563EB),
          const Color(0xFFDBEAFE),
          'DEMO'.tr(),
        ),
      SensorConnectionState.unknown => (
          const Color(0xFFF3F4F6),
          const Color(0xFF6B7280),
          const Color(0xFFE5E7EB),
          '—',
        ),
    };

    final showDot = state == SensorConnectionState.connected ||
        state == SensorConnectionState.connecting;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot)
            Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
          Text(
            state.showsConnectedLabel ? connectedLabel.tr() : label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact LIVE strip pill.
class LiveStatusPill extends StatelessWidget {
  const LiveStatusPill({super.key, required this.state});

  final SensorConnectionState state;

  @override
  Widget build(BuildContext context) {
    return ConnectionStatusPill(state: state);
  }
}
