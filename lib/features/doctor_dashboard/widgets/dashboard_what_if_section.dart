import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/feedback/ckm_feedback.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/clinical_data.dart';
import '../../../data/models/clinical_models.dart';
import '../../../data/patient_profile.dart';
import '../../simulation/widgets/what_if_simulation_panel.dart';

/// Dashboard Treatment Lab — unified Azure simulation panel + decision hooks.
class DashboardWhatIfSection extends StatelessWidget {
  const DashboardWhatIfSection({
    super.key,
    required this.patient,
    required this.treatmentController,
    this.compact = false,
  });

  final PatientProfile patient;
  final TextEditingController treatmentController;
  final bool compact;

  Future<void> _saveDecision(
    BuildContext context,
    WhatIfDecisionType type,
  ) async {
    final drugs = treatmentController.text
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    await ClinicalData.repo.saveDecision(
      WhatIfDecision(
        patientId: patient.id,
        drugs: drugs,
        decision: type,
        decidedAt: DateTime.now(),
      ),
    );
    if (!context.mounted) return;
    if (type == WhatIfDecisionType.accepted) {
      CkmFeedback.showSuccess(
        context,
        'Treatment plan accepted for ${patient.name}.',
      );
    } else {
      CkmFeedback.showInfo(
        context,
        'Treatment simulation rejected. Adjust the plan and run again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WhatIfSimulationPanel(
          patient: patient,
          treatmentController: treatmentController,
          compact: compact,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _saveDecision(
                  context,
                  WhatIfDecisionType.rejected,
                ),
                icon: const Icon(LucideIcons.x, size: 18),
                label: Text('Reject'.tr()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _saveDecision(
                  context,
                  WhatIfDecisionType.accepted,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: CKMColors.success,
                ),
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text('Accept plan'.tr()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
