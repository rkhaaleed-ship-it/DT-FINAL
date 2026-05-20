import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../data/ckm_repository.dart';
import '../../data/patient_twin_metrics.dart';
import '../../data/patient_data_helpers.dart';
import 'patient_brand.dart';

/// Compact horizontal vitals strip — sits above the 3D twin on Body screen.
class PatientVitalsCompactStrip extends StatelessWidget {
  const PatientVitalsCompactStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    final grid = PatientUiDerived.vitalsGrid(p.twin, p.bp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'My Vitals'.tr(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                color: PatientBrand.textMuted,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFD1FAE5),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.activity,
                    size: 12,
                    color: Color(0xFF047857),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'SENSORS ON'.tr(),
                    style: const TextStyle(
                      color: Color(0xFF047857),
                      fontWeight: FontWeight.w900,
                      fontSize: 9,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: grid.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, i) =>
                PatientVitalCompactChip(data: grid[i]),
          ),
        ),
      ],
    );
  }
}

class PatientVitalCompactChip extends StatelessWidget {
  const PatientVitalCompactChip({super.key, required this.data});

  final ({String label, String value, String unit, String trend, IconData icon})
      data;

  @override
  Widget build(BuildContext context) {
    final isStable = data.trend == 'Stable';
    final trendColor =
        isStable ? const Color(0xFF10B981) : const Color(0xFF0D9488);

    return Container(
      width: 88,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PatientBrand.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(data.icon, size: 13, color: PatientBrand.blueAccent),
              const Spacer(),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: trendColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            data.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: PatientBrand.textPrimary,
              height: 1.1,
            ),
          ),
          if (data.unit.isNotEmpty)
            Text(
              data.unit,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: PatientBrand.textMuted,
              ),
            ),
          const SizedBox(height: 2),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: PatientBrand.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Glucose chart block — stays below body regions on Body screen.
class PatientGlucoseChartSection extends StatelessWidget {
  const PatientGlucoseChartSection({super.key});

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'BLOOD GLUCOSE (7 DAYS)'.tr(),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: PatientBrand.textMuted,
          ),
        ),
        const SizedBox(height: 10),
        PatientGlucoseBarChart(
          values: p.twin.glucoseWeek7,
          days: PatientDataHelpers.glucoseDays,
        ),
      ],
    );
  }
}

class PatientGlucoseBarChart extends StatelessWidget {
  const PatientGlucoseBarChart({
    super.key,
    required this.values,
    required this.days,
  });

  final List<int> values;
  final List<String> days;

  @override
  Widget build(BuildContext context) {
    final maxV = values.reduce((a, b) => a > b ? a : b) + 20;
    return Container(
      height: 168,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PatientBrand.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${values[i]}',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: PatientBrand.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 52 * (values[i] / maxV) + 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      days[i].tr(),
                      style: const TextStyle(
                        fontSize: 9,
                        color: PatientBrand.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
