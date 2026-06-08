import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../app/app_routes.dart';
import '../../core/session/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../data/ckm_clinical_schema.dart';
import '../../data/ckm_patient_snapshot.dart';
import '../../data/ckm_repository.dart';
import '../../data/patient_twin_metrics.dart';
/// Full clinical record for one patient — intake data + live twin metrics.
class DoctorPatientRecordScreen extends StatelessWidget {
  const DoctorPatientRecordScreen({
    super.key,
    this.patientId,
    this.embeddedInDashboard = false,
  });

  final String? patientId;
  final bool embeddedInDashboard;

  @override
  Widget build(BuildContext context) {
    final id = patientId ?? CKMRepository.selectedPatient.id;
    final patient = CKMRepository.patientById(id) ?? CKMRepository.selectedPatient;
    final snapshot = CKMRepository.clinicalSnapshotFor(id);
    CKMRepository.selectPatient(patient);

    final content = DoctorPatientRecordBody(
      patient: patient,
      snapshot: snapshot,
      onEdit: () {
        if (embeddedInDashboard) {
          Navigator.pushNamed(context, AppRoutes.doctorDashboardEditPatient);
        } else {
          Navigator.pushNamed(context, AppRoutes.doctorEditPatient);
        }
      },
      onAi: () {
        if (embeddedInDashboard) {
          Navigator.pushNamed(context, AppRoutes.doctorDashboardAi);
        } else {
          Navigator.pushNamed(context, AppRoutes.doctorAi);
        }
      },
      onTreatment: () {
        if (embeddedInDashboard) {
          context.read<AppState>().focusDoctorDashboardPatient(
                patientId: patient.id,
                tab: 3,
              );
          Navigator.popUntil(
            context,
            (r) => r.settings.name == AppRoutes.doctorDashboard,
          );
        } else {
          Navigator.pushNamed(context, AppRoutes.doctorTreatment);
        }
      },
      onMonitor: () {
        if (embeddedInDashboard) {
          context.read<AppState>().focusDoctorDashboardPatient(
                patientId: patient.id,
                tab: 4,
              );
          Navigator.popUntil(
            context,
            (r) => r.settings.name == AppRoutes.doctorDashboard,
          );
        } else {
          Navigator.pushNamed(context, AppRoutes.doctorMonitor);
        }
      },
    );

    return Scaffold(
      backgroundColor: CKMColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: CKMColors.foreground,
        elevation: 0,
        title: Text(
          patient.name,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(child: content),
    );
  }
}

class DoctorPatientRecordBody extends StatelessWidget {
  const DoctorPatientRecordBody({
    super.key,
    required this.patient,
    this.snapshot,
    this.onEdit,
    this.onAi,
    this.onTreatment,
    this.onMonitor,
    this.showBack = true,
  });

  final PatientProfile patient;
  final CkmPatientSnapshot? snapshot;
  final VoidCallback? onEdit;
  final VoidCallback? onAi;
  final VoidCallback? onTreatment;
  final VoidCallback? onMonitor;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = patient.twin;
    final timeline = CKMRepository.timelineFor(patient);
    final vitals = PatientUiDerived.vitalsGrid(t, patient.bp);
    final risks = PatientUiDerived.riskBreakdown(t);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        if (showBack)
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(LucideIcons.arrowLeft),
            ),
          ),
        ProCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: CKMColors.primarySoft,
                child: Text(
                  patient.avatar,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: CKMColors.primary,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${patient.id} · ${patient.age} yrs · ${t.gender}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: CKMColors.muted,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        PillBadge(
                          label: patient.stage,
                          color: CKMColors.primary,
                        ),
                        PillBadge(
                          label: patient.isStable ? 'Stable' : 'Needs review',
                          color: patient.isStable
                              ? CKMColors.success
                              : CKMColors.warning,
                        ),
                        PillBadge(
                          label: 'Risk ${t.overallRiskScore}/100',
                          color: CKMColors.destructive,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _sectionTitle(context, 'Key metrics'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _metricTile(
                context,
                'eGFR',
                '${patient.egfr}',
                'mL/min/1.73m²',
                patient.egfr < 45 ? CKMColors.destructive : CKMColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricTile(
                context,
                'HbA1c',
                '${patient.hba1c}%',
                patient.hba1c <= 7 ? 'at target' : 'above target',
                patient.hba1c <= 7 ? CKMColors.success : CKMColors.warning,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricTile(
                context,
                'Blood pressure',
                patient.bp,
                'mmHg',
                CKMColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _sectionTitle(context, 'Live vitals'),
        const SizedBox(height: 8),
        ProCard(
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: vitals
                .map(
                  (v) => _vitalChip(
                    context,
                    v.label,
                    '${v.value} ${v.unit}'.trim(),
                    v.trend,
                  ),
                )
                .toList(),
          ),
        ),
        if (snapshot != null) ...[
          const SizedBox(height: 14),
          _sectionTitle(context, 'Clinical snapshot'),
          const SizedBox(height: 8),
          ProCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoRow('MRN', snapshot!.mrn),
                _infoRow('Phone', snapshot!.contactPhone),
                _infoRow('Smoking', snapshot!.smokingStatus),
                _infoRow('Allergies', snapshot!.allergies),
                const Divider(height: 20),
                Text(
                  'Past medical history',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _historyChip('Hypertension', snapshot!.history['htn']),
                    _historyChip('Diabetes', snapshot!.history['dm']),
                    _historyChip('CKD', snapshot!.history['ckd']),
                    _historyChip('Dialysis', snapshot!.history['dialysis']),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Medication flags',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (snapshot!.onInsulin)
                      const PillBadge(label: 'On insulin', color: CKMColors.warning),
                    if (snapshot!.onOralHypoglycemic)
                      const PillBadge(
                        label: 'Oral hypoglycemic',
                        color: CKMColors.secondary,
                      ),
                    if (snapshot!.onAceArb)
                      const PillBadge(label: 'ACE/ARB', color: CKMColors.primary),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _sectionTitle(context, 'Laboratory results'),
          const SizedBox(height: 8),
          ProCard(
            child: Column(
              children: [
                for (final f in ckmLaboratoryFields)
                  if ((snapshot!.labs[f.key] ?? '').isNotEmpty)
                    _labRow(f.label, f.unit, snapshot!.labs[f.key]!),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        _sectionTitle(context, 'CKM risk breakdown'),
        const SizedBox(height: 8),
        ProCard(
          child: Column(
            children: risks
                .map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.label,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '${r.score}%',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: r.color,
                              ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        _sectionTitle(context, 'Care timeline'),
        const SizedBox(height: 8),
        ProCard(
          child: Column(
            children: [
              for (final item in timeline)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        LucideIcons.clock,
                        size: 16,
                        color: CKMColors.muted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              item.description,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              item.time,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: CKMColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(LucideIcons.pencil, size: 16),
                label: Text('Edit'.tr()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: onMonitor,
                style: FilledButton.styleFrom(backgroundColor: CKMColors.primary),
                icon: const Icon(LucideIcons.activity, size: 16),
                label: Text('Live monitor'.tr()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: onAi,
                icon: const Icon(LucideIcons.brain, size: 16),
                label: Text('AI analysis'.tr()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onTreatment,
                icon: const Icon(LucideIcons.flaskConical, size: 16),
                label: Text('Treatment'.tr()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
          ),
    );
  }

  Widget _metricTile(
    BuildContext context,
    String label,
    String value,
    String caption,
    Color color,
  ) {
    return ProCard(
      color: color.withValues(alpha: 0.06),
      borderColor: color.withValues(alpha: 0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CKMColors.muted,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
          ),
          Text(
            caption,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: CKMColors.muted,
                ),
          ),
        ],
      ),
    );
  }

  Widget _vitalChip(
    BuildContext context,
    String label,
    String value,
    String trend,
  ) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: CKMColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CKMColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CKMColors.muted,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          Text(
            trend,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CKMColors.success,
                ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: CKMColors.muted,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _labRow(String label, String unit, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text('$value $unit'),
        ],
      ),
    );
  }

  Widget _historyChip(String label, String? value) {
    final v = value ?? 'noInfo';
    final color = switch (v) {
      'yes' => CKMColors.destructive,
      'no' => CKMColors.success,
      _ => CKMColors.muted,
    };
    return PillBadge(label: '$label: $v', color: color);
  }
}
