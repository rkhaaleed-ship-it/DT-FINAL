import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/ckm_patient_snapshot.dart';

const _smokingOptions = ['Never', 'Former', 'Current'];
const kGenderOptions = ['Male', 'Female'];

/// Gender picker — Male / Female only (no free text).
class CkmGenderField extends StatelessWidget {
  const CkmGenderField({
    super.key,
    required this.controller,
    this.label = 'GENDER',
    this.dense = false,
  });

  final TextEditingController controller;
  final String label;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final selected = controller.text.trim();
    final value = kGenderOptions.contains(selected) ? selected : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CKMColors.muted,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
                fontSize: dense ? 10 : null,
              ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey(value ?? 'gender-empty'),
          initialValue: value,
          decoration: InputDecoration(
            hintText: 'Choose gender',
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: dense ? 10 : 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(dense ? 10 : 12),
              borderSide: const BorderSide(color: CKMColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(dense ? 10 : 12),
              borderSide: const BorderSide(color: CKMColors.border),
            ),
          ),
          items: kGenderOptions
              .map(
                (o) => DropdownMenuItem(
                  value: o,
                  child: Text(o.tr()),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) controller.text = v;
          },
        ),
      ],
    );
  }
}

/// Reusable doctor clinical profile fields for intake and dashboard.
class CkmSnapshotFormSection extends StatelessWidget {
  const CkmSnapshotFormSection({
    super.key,
    required this.controllers,
    this.showHeader = true,
  });

  final Map<String, TextEditingController> controllers;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Text(
            'Clinical profile',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: CKMColors.foreground,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Identifiers, contact details, and care context for the digital twin.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: CKMColors.muted,
                ),
          ),
          const SizedBox(height: 12),
        ],
        ...ckmSnapshotExtraFields.map((f) {
          final c = controllers['snap_${f.key}'];
          if (c == null) return const SizedBox.shrink();
          if (f.key == 'smoking_status') {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SmokingStatusField(controller: c),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SnapshotField(
              label: f.label.tr(),
              unit: f.unit,
              hint: f.hint,
              controller: c,
            ),
          );
        }),
      ],
    );
  }
}

class _SmokingStatusField extends StatelessWidget {
  const _SmokingStatusField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final selected = controller.text.trim();
    final value = _smokingOptions.contains(selected) ? selected : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SMOKING STATUS',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CKMColors.muted,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey(value ?? 'smoking-empty'),
          initialValue: value,
          decoration: InputDecoration(
            hintText: 'Choose smoking status',
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: CKMColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: CKMColors.border),
            ),
          ),
          items: _smokingOptions
              .map(
                (o) => DropdownMenuItem(
                  value: o,
                  child: Text(o.tr()),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) controller.text = v;
          },
        ),
      ],
    );
  }
}

class _SnapshotField extends StatelessWidget {
  const _SnapshotField({
    required this.label,
    required this.controller,
    this.unit,
    this.hint,
  });

  final String label;
  final String? unit;
  final String? hint;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CKMColors.muted,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            suffixText: unit,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: CKMColors.border),
            ),
          ),
        ),
      ],
    );
  }
}

/// Registers snapshot controllers in [map] if missing.
void ensureSnapshotControllers(Map<String, TextEditingController> map) {
  for (final f in ckmSnapshotExtraFields) {
    final key = 'snap_${f.key}';
    map.putIfAbsent(
      key,
      () => TextEditingController(
        text: f.key == 'smoking_status' ? '' : (f.hint ?? ''),
      ),
    );
  }
}
