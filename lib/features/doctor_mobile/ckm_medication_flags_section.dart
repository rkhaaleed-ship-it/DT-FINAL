import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/ckm_patient_snapshot.dart';

/// on_insulin / on_oral_hypoglycemic / on_ace_arb toggles for clinical intake.
class CkmMedicationFlagsSection extends StatelessWidget {
  const CkmMedicationFlagsSection({
    super.key,
    required this.flags,
    required this.onChanged,
  });

  final CkmMedicationFlags flags;
  final ValueChanged<CkmMedicationFlags> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Medication flags',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Mark therapies the patient is currently taking.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: CKMColors.muted,
              ),
        ),
        const SizedBox(height: 10),
        _toggle(
          context,
          label: 'On insulin',
          value: flags.onInsulin,
          onChanged: (v) => onChanged(flags.copyWith(onInsulin: v)),
        ),
        _toggle(
          context,
          label: 'On oral hypoglycemic',
          value: flags.onOralHypoglycemic,
          onChanged: (v) => onChanged(flags.copyWith(onOralHypoglycemic: v)),
        ),
        _toggle(
          context,
          label: 'On ACE inhibitor / ARB',
          value: flags.onAceArb,
          onChanged: (v) => onChanged(flags.copyWith(onAceArb: v)),
        ),
      ],
    );
  }

  Widget _toggle(
    BuildContext context, {
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
      value: value,
      activeThumbColor: CKMColors.primary,
      onChanged: onChanged,
    );
  }
}
