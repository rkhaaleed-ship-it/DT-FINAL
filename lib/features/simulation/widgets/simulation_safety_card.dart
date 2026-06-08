import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/api/models/simulation_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pro_widgets.dart';

/// Text safety outlook for slow-acting drugs (Metformin, Atorvastatin, Losartan, …).
class SimulationSafetyCard extends StatelessWidget {
  const SimulationSafetyCard({
    super.key,
    required this.safety,
    this.metrics,
  });

  final SafetyCardPayload safety;
  final Map<String, dynamic>? metrics;

  @override
  Widget build(BuildContext context) {
    final risk = safety.riskLevel?.toLowerCase();
    final riskColor = switch (risk) {
      'elevated' || 'high' || 'critical' => CKMColors.destructive,
      'moderate' || 'medium' => CKMColors.warning,
      _ => CKMColors.success,
    };

    return ProCard(
      color: const Color(0xFFF0FDF4),
      borderColor: CKMColors.success.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SoftIcon(icon: LucideIcons.shieldCheck, color: CKMColors.success),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  safety.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              if (safety.riskLevel != null)
                PillBadge(label: safety.riskLevel!, color: riskColor),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            safety.summary,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.35,
                ),
          ),
          if (safety.bullets.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final b in safety.bullets)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      LucideIcons.check,
                      size: 16,
                      color: CKMColors.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        b,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (metrics != null && metrics!.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Text(
              'Projected deltas',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 6),
            for (final e in metrics!.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${e.key.replaceAll('_', ' ')}: ${e.value}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CKMColors.muted,
                      ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
