import 'package:flutter/material.dart';

import '../../../core/feedback/clinical_warnings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pro_widgets.dart';

class ClinicalWarningsBanner extends StatelessWidget {
  const ClinicalWarningsBanner({super.key, required this.warnings});

  final List<ClinicalWarning> warnings;

  @override
  Widget build(BuildContext context) {
    if (warnings.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in warnings) ...[
          ProCard(
            color: w.severity == ClinicalWarningSeverity.critical
                ? CKMColors.destructiveSoft
                : CKMColors.warningSoft,
            borderColor: (w.severity == ClinicalWarningSeverity.critical
                    ? CKMColors.destructive
                    : CKMColors.warning)
                .withValues(alpha: 0.35),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  w.severity == ClinicalWarningSeverity.critical
                      ? Icons.error_outline
                      : Icons.warning_amber_outlined,
                  color: w.severity == ClinicalWarningSeverity.critical
                      ? CKMColors.destructive
                      : CKMColors.warning,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    w.message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
