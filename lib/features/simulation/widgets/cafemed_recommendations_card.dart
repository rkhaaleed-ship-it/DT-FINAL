import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/api/models/simulation_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pro_widgets.dart';

class CafeMedRecommendationsCard extends StatelessWidget {
  const CafeMedRecommendationsCard({
    super.key,
    required this.cafemed,
    this.cafemedSource,
  });

  final CafeMedResult cafemed;
  final String? cafemedSource;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      color: const Color(0xFFEFF6FF),
      borderColor: CKMColors.primary.withValues(alpha: 0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SoftIcon(icon: LucideIcons.sparkles, color: CKMColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'CafeMed recommendations',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              if (cafemedSource != null)
                PillBadge(label: cafemedSource!, color: CKMColors.secondary),
            ],
          ),
          const SizedBox(height: 10),
          if (!cafemed.ddiSafe)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: CKMColors.destructiveSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: CKMColors.destructive.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.alertTriangle,
                    size: 18,
                    color: CKMColors.destructive,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'DDI warning: ${cafemed.ddiPairs} interacting pair(s) detected.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: CKMColors.destructive,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                const Icon(LucideIcons.shieldCheck, size: 16, color: CKMColors.success),
                const SizedBox(width: 6),
                Text(
                  'DDI check passed',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CKMColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          if (cafemed.singleVisitWarning) ...[
            const SizedBox(height: 8),
            Text(
              'Limited visit history — recommendations use condition shortlist.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CKMColors.warning,
                  ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: cafemed.recommendedDrugs
                .map((d) => PillBadge(label: d, color: CKMColors.primary))
                .toList(),
          ),
          if (cafemed.top5 != null && cafemed.top5!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Top scores: ${cafemed.top5}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CKMColors.muted,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class ConfidenceBadge extends StatelessWidget {
  const ConfidenceBadge({super.key, required this.confidence});

  final String confidence;

  @override
  Widget build(BuildContext context) {
    final level = confidence.toUpperCase();
    final color = switch (level) {
      'HIGH' => CKMColors.success,
      'MEDIUM' => CKMColors.warning,
      'LOW' => CKMColors.destructive,
      _ => CKMColors.muted,
    };
    return PillBadge(label: level, color: color);
  }
}
