import 'package:flutter/material.dart';

import '../../../core/api/models/simulation_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pro_widgets.dart';

/// T0 → T+1h → T+2h line chart with ±PI uncertainty band (acute drugs).
class DrugTrajectoryChart extends StatelessWidget {
  const DrugTrajectoryChart({
    super.key,
    required this.drug,
    required this.series,
    this.modulationNotes,
  });

  final String drug;
  final List<TrajectoryVitalSeries> series;
  final String? modulationNotes;

  @override
  Widget build(BuildContext context) {
    if (series.isEmpty) return const SizedBox.shrink();

    return ProCard(
      color: const Color(0xFFF8FAFC),
      borderColor: CKMColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            drug,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Acute trajectory — T0 → T+1h → T+2h with model uncertainty (±PI95).',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: CKMColors.muted,
                ),
          ),
          if (modulationNotes != null && modulationNotes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              modulationNotes!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CKMColors.warning,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ],
          const SizedBox(height: 12),
          ...series.map((s) => _SeriesBlock(series: s)),
        ],
      ),
    );
  }
}

class _SeriesBlock extends StatelessWidget {
  const _SeriesBlock({required this.series});

  final TrajectoryVitalSeries series;

  @override
  Widget build(BuildContext context) {
    final points = <_TimePoint>[
      _TimePoint(label: 'T0', value: series.t0),
      if (series.hasT1) _TimePoint(label: 'T+1h', value: series.t1!),
      _TimePoint(label: 'T+2h', value: series.t2),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${series.label} (${series.unit})',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 110,
            child: CustomPaint(
              painter: _LineTrajectoryPainter(
                points: points,
                pi95: series.pi95,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: points
                .map(
                  (p) => _VitalChip(
                    label: p.label,
                    value: p.value,
                    unit: series.unit,
                    pi95: series.pi95,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _TimePoint {
  const _TimePoint({required this.label, required this.value});

  final String label;
  final double value;
}

class _VitalChip extends StatelessWidget {
  const _VitalChip({
    required this.label,
    required this.value,
    required this.unit,
    required this.pi95,
  });

  final String label;
  final double value;
  final String unit;
  final double pi95;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CKMColors.border),
      ),
      child: Text(
        '$label ${value.toStringAsFixed(0)} $unit (±${pi95.toStringAsFixed(0)})',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _LineTrajectoryPainter extends CustomPainter {
  _LineTrajectoryPainter({required this.points, required this.pi95});

  final List<_TimePoint> points;
  final double pi95;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final values = points.map((p) => p.value).toList();
    final minV = values.reduce((a, b) => a < b ? a : b) - pi95 - 8;
    final maxV = values.reduce((a, b) => a > b ? a : b) + pi95 + 8;
    final range = (maxV - minV).clamp(1.0, double.infinity);
    final bottom = size.height - 20;

    double yFor(double v) => bottom - ((v - minV) / range) * (size.height - 36);

    final axis = Paint()
      ..color = CKMColors.border
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, bottom), Offset(size.width, bottom), axis);

    final step = size.width / (points.length - 1).clamp(1, 99);
    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      coords.add(Offset(step * i, yFor(points[i].value)));
    }

    if (coords.length >= 2) {
      final band = Path();
      for (var i = 0; i < coords.length; i++) {
        final top = yFor(points[i].value + pi95);
        if (i == 0) {
          band.moveTo(coords[i].dx, top);
        } else {
          band.lineTo(coords[i].dx, top);
        }
      }
      for (var i = coords.length - 1; i >= 0; i--) {
        band.lineTo(coords[i].dx, yFor(points[i].value - pi95));
      }
      band.close();
      canvas.drawPath(
        band,
        Paint()
          ..color = CKMColors.primary.withValues(alpha: 0.12)
          ..style = PaintingStyle.fill,
      );

      final line = Paint()
        ..color = CKMColors.primary
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final path = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (var i = 1; i < coords.length; i++) {
        path.lineTo(coords[i].dx, coords[i].dy);
      }
      canvas.drawPath(path, line);

      final dot = Paint()..color = CKMColors.primary;
      for (final c in coords) {
        canvas.drawCircle(c, 5, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineTrajectoryPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.pi95 != pi95;
}

/// Legacy hourly blocks (dev mock fallback).
class TrajectoryVitalsChart extends StatelessWidget {
  const TrajectoryVitalsChart({
    super.key,
    required this.trajectory,
  });

  final List<TrajectoryHour> trajectory;

  @override
  Widget build(BuildContext context) {
    if (trajectory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Acute trajectory (T+1h / T+2h)',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 12),
        ...trajectory.map((hour) => _HourBlock(hour: hour)),
      ],
    );
  }
}

class _HourBlock extends StatelessWidget {
  const _HourBlock({required this.hour});

  final TrajectoryHour hour;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ProCard(
        color: const Color(0xFFF8FAFC),
        borderColor: CKMColors.border,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: CKMColors.primarySoft,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'T+${hour.offsetHours}h',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CKMColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: hour.vitals
                  .map(
                    (v) => _VitalChip(
                      label: v.label,
                      value: v.value,
                      unit: v.unit,
                      pi95: v.errorHigh,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
