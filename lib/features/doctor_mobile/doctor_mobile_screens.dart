import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../app/app_routes.dart';
import '../../core/clinical/twin_explainability.dart';
import '../../core/locale/app_locale_service.dart';
import '../../core/locale/language_setting_tile.dart';
import '../../core/navigation/ckm_nav.dart';
import '../../core/config/app_config.dart';
import '../../core/session/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ckm_patient_list_tile.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../data/ckm_repository.dart';
import '../../data/patient_data_helpers.dart';
import '../../data/patient_twin_metrics.dart';
import '../twin/medical_twin_view.dart';
import 'doctor_intake_wizard.dart';

/// Bottom tabs: order must match [MobileBottomNav] in `pro_widgets.dart`.
const _doctorTabRoutes = <String>[
  AppRoutes.doctorHome,
  AppRoutes.doctorPatients,
  AppRoutes.doctorMonitor,
  AppRoutes.doctorSettings,
];

class DoctorMobileHomeScreen extends StatelessWidget {
  const DoctorMobileHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final all = CKMRepository.patients;
    final cohortN = all.length;
    final criticalN = all.where((e) => !e.isStable).length;
    final highRiskN =
        all.where((e) => e.twin.overallRiskScore >= 60).length;
    final todayDelta = cohortN == 0 ? 0 : 2;
    final alertN = (criticalN + highRiskN + 2).clamp(1, 99);
    final pendingN = (alertN * 0.5).round().clamp(1, 9);

    return _DoctorShell(
      screenId: 'D-01',
      title: 'Dashboard'.tr(),
      showBack: false,
      onBack: () => ckmPopOrNamed(context, AppRoutes.doctorLogin),
      bottomIndex: 0,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            decoration: const BoxDecoration(
              color: CKMColors.doctorMobileHeaderBlue,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'CLINICAL DASHBOARD'.tr(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CKMColors.doctorMobileHeaderSubtitle,
                        letterSpacing: 1.7,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: const Icon(
                            LucideIcons.bell,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                        Positioned(
                          right: -2,
                          top: -4,
                          child: Container(
                            width: 20,
                            height: 20,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: CKMColors.doctorMobileNotificationRed,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '3',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    height: 1,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Dr. Sarah Ahmed',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 24,
                    height: 1.1,
                    letterSpacing: -0.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _DoctorGlassKpi(
                        icon: LucideIcons.clock3,
                        badgeText:
                            todayDelta == 0 ? '—' : '+$todayDelta TODAY',
                        badgeBackground: CKMColors.doctorMobileTeal,
                        value: '$cohortN',
                        label: 'COHORT'.tr(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DoctorGlassKpi(
                        icon: LucideIcons.alertTriangle,
                        badgeText: criticalN == 0 ? 'STABLE'.tr() : 'REVIEW'.tr(),
                        badgeBackground: criticalN == 0
                            ? const Color(0xB30D1B2A)
                            : const Color(0xCC0A4B84),
                        value: '$criticalN',
                        label: 'CRITICAL'.tr(),
                        badgeForeground: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DoctorGlassKpi(
                        icon: LucideIcons.activity,
                        badgeText: '$pendingN ${'PENDING'.tr()}',
                        badgeBackground: CKMColors.doctorMobileAlertRed,
                        value: '$alertN',
                        label: 'ALERTS'.tr(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const ColoredBox(
            color: CKMColors.doctorMobileCanvas,
            child: SizedBox(height: 8),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ActionTile(
                          title: 'New Patient'.tr(),
                          subtitle: 'Add to record'.tr(),
                          icon: LucideIcons.plus,
                          route: AppRoutes.doctorNewPatient,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionTile(
                          title: 'Search'.tr(),
                          subtitle: 'Find records'.tr(),
                          icon: LucideIcons.search,
                          route: AppRoutes.doctorPatients,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'RECENT PATIENTS'.tr(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w900,
                        fontSize: 10.5,
                        color: CKMColors.doctorMobileSectionTitle,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.doctorPatients,
                      ),
                      borderRadius: BorderRadius.circular(999),
                      child: PillBadge(
                        label: 'View All'.tr(),
                        color: CKMColors.doctorMobileViewAllFg,
                        backgroundColor: CKMColors.doctorMobileViewAllBg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Prioritized by clinical risk'.tr(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CKMColors.doctorMobileSectionSubtitle,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 12),
                for (final patient in CKMRepository.patients.take(6))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CkmPatientListTile(
                      patient: patient,
                      compact: true,
                      doctorHomeStyle: true,
                      onOpenDetail: () {
                        CKMRepository.selectPatient(patient);
                        Navigator.pushNamed(
                          context,
                          AppRoutes.doctorMonitor,
                        );
                      },
                      onEdit: () {
                        CKMRepository.selectPatient(patient);
                        Navigator.pushNamed(context, AppRoutes.doctorEditPatient);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Glass stat chips on the doctor mobile header (semi-transparent white on deep royal blue).
class _DoctorGlassKpi extends StatelessWidget {
  const _DoctorGlassKpi({
    required this.icon,
    required this.badgeText,
    required this.badgeBackground,
    this.badgeForeground = Colors.white,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String badgeText;
  final Color badgeBackground;
  final Color badgeForeground;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 124,
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 10),
      decoration: BoxDecoration(
        color: CKMColors.doctorMobileGlassCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: CKMColors.doctorMobileGlassBorder,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: Colors.white),
              const Spacer(),
              if (badgeText != '—')
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  constraints: const BoxConstraints(maxWidth: 86),
                  decoration: BoxDecoration(
                    color: badgeBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badgeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 7.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                      color: badgeForeground,
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: Color(0xE6FFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorNewPatientScreen extends StatelessWidget {
  const DoctorNewPatientScreen({super.key, this.initialPatient});

  final PatientProfile? initialPatient;

  @override
  Widget build(BuildContext context) {
    return _DoctorShell(
      screenId: 'D-03',
      title: initialPatient == null ? 'Add New Patient' : 'Edit Patient',
      child: DoctorIntakeWizard(initialPatient: initialPatient),
    );
  }
}

class DoctorPatientsScreen extends StatelessWidget {
  const DoctorPatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _DoctorShell(
      screenId: 'D-03',
      title: 'Patients'.tr(),
      bottomIndex: 1,
      child: ListView(
        children: [
          for (final patient in CKMRepository.patients)
            Padding(
              padding: const EdgeInsets.only(bottom: CKMSpacing.sm),
              child: CkmPatientListTile(
                patient: patient,
                onOpenDetail: () {
                  CKMRepository.selectPatient(patient);
                  Navigator.pushNamed(context, AppRoutes.doctorMonitor);
                },
                onEdit: () {
                  CKMRepository.selectPatient(patient);
                  Navigator.pushNamed(context, AppRoutes.doctorEditPatient);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class DoctorPatientDetailScreen extends StatelessWidget {
  const DoctorPatientDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final patient = CKMRepository.selectedPatient;
    return _DoctorShell(
      screenId: 'D-04',
      title: patient.name,
      child: ListView(
        children: [
          CkmPatientListTile(patient: patient),
          const SizedBox(height: CKMSpacing.md),
          const MiniChart(color: CKMColors.destructive),
          const SizedBox(height: CKMSpacing.md),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.doctorEditPatient),
                  child: Text('Edit'.tr()),
                ),
              ),
              const SizedBox(width: CKMSpacing.sm),
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.doctorAi),
                  child: Text('AI'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DoctorEditPatientScreen extends StatelessWidget {
  const DoctorEditPatientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DoctorNewPatientScreen(
      initialPatient: CKMRepository.selectedPatient,
    );
  }
}

class DoctorAiResultsScreen extends StatelessWidget {
  const DoctorAiResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    final t = p.twin;
    final lines = AppConfig.enableAiSimulation
        ? explainabilityLinesFor(p)
        : <String>['AI simulation is off for this build (feature flag).'];
    final nowStr = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    final riskPct = t.overallRiskScore.clamp(0, 100);
    return _DoctorShell(
      screenId: 'D-06',
      title: 'AI Analysis',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
        children: [
          _DoctorPatientContextBar(p: p),
          const SizedBox(height: 12),
          if (!AppConfig.enableAiSimulation)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProCard(
                color: CKMColors.warningSoft,
                borderColor: CKMColors.warning.withValues(alpha: .28),
                child: Text(
                  'AI features are disabled (ENABLE_AI=false). Explanations below are static / demo only.'
                      .tr(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ProCard(
            color: CKMColors.background,
            borderColor: CKMColors.border,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppConfig.modelVersion} · ${AppConfig.twinBuildId}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Why the twin flags risk (2 lines)'.tr(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CKMColors.muted,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          LucideIcons.cornerDownRight,
                          size: 16,
                          color: CKMColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            line,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 22),
                Text(
                  '${AppConfig.predictionScheduleVitals} · ${AppConfig.predictionScheduleLabs}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Last twin refresh: $nowStr (device clock · mock). '
                  'Vitals: sensor/continuous when linked; manual & lab import labelled in the chart.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ProCard(
            color: CKMColors.primarySoft,
            borderColor: CKMColors.primary.withValues(alpha: .2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(
                  title: 'AI Diagnosis',
                  icon: LucideIcons.brain,
                  color: CKMColors.primary,
                  trailing: const PillBadge(
                    label: '98% Confidence',
                    color: CKMColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'For ${p.name} — ${p.stage}. Cardiovascular–kidney–metabolic overlap '
                  '(HbA1c ${p.hba1c}%, BP ${p.bp}, eGFR ${p.egfr} mL/min). '
                  'Twin pattern stresses links between dysglycemia, BP load, and renal reserve in this profile.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 14),
                ProCard(
                  color: CKMColors.destructiveSoft,
                  borderColor: CKMColors.destructive.withValues(alpha: .22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(
                        title: 'PREDICTED COMPLICATIONS',
                        icon: LucideIcons.alertTriangle,
                        color: CKMColors.destructive,
                      ),
                      SizedBox(height: 12),
                      _ComplicationTile(
                        title: 'Heart',
                        body:
                            'High probability of heart failure within 18 months — highly interdependent with kidney function and metabolic health.',
                      ),
                      _ComplicationTile(
                        title: 'Kidneys',
                        body:
                            'CKD likely to progress to Stage 4 within 12 months — driven by cardiovascular strain and metabolic overlap.',
                      ),
                      _ComplicationTile(
                        title: 'Metabolic',
                        body:
                            'Metabolic syndrome with poor glycemic control — acting as a catalyst for rapid CKD and CVD progression.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ProCard(
            color: CKMColors.destructiveSoft,
            borderColor: CKMColors.destructive.withValues(alpha: .22),
            child: Row(
              children: [
                SizedBox(
                  width: 74,
                  height: 74,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: riskPct / 100.0,
                        strokeWidth: 6,
                        color: riskPct >= 60
                            ? CKMColors.destructive
                            : (riskPct >= 40
                                ? CKMColors.warning
                                : CKMColors.success),
                        backgroundColor: CKMColors.destructive.withValues(
                          alpha: .12,
                        ),
                      ),
                      Text(
                        '$riskPct',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: riskPct >= 60
                              ? CKMColors.destructive
                              : CKMColors.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Risk Assessment'.tr(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Composite twin score: $riskPct/100\n'
                        'CVD ${t.riskCardio}% · Kidney ${t.riskKidney}% · Metabolic ${t.riskMetabolic}%',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ProCard(
            color: CKMColors.warningSoft,
            borderColor: CKMColors.warning.withValues(alpha: .24),
            child: Column(
              children: const [
                SectionTitle(
                  title: 'AI Long-term Projections',
                  icon: LucideIcons.eye,
                  color: CKMColors.warning,
                  trailing: PillBadge(
                    label: '2 YEAR OUTLOOK',
                    color: CKMColors.warning,
                  ),
                ),
                SizedBox(height: 14),
                _ProgressLine('Glycemic Instability', .74, '+12%'),
                _ProgressLine('Cardiac Stress Index', .34, '+5%'),
                _ProgressLine('Renal Decline Risk', .42, '+8%'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ProCard(
            child: Column(
              children: const [
                SectionTitle(
                  title: 'CKM Disease Correlation',
                  icon: LucideIcons.barChart3,
                  color: CKMColors.primary,
                ),
                SizedBox(height: 14),
                _ProgressLine(
                  'Diabetes <> CKD',
                  .87,
                  '87%',
                  color: CKMColors.primary,
                ),
                _ProgressLine(
                  'Hypertension <> CVD',
                  .76,
                  '76%',
                  color: CKMColors.primary,
                ),
                _ProgressLine(
                  'Metabolic <> CKD',
                  .64,
                  '64%',
                  color: CKMColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.doctorTreatment),
            icon: const Icon(LucideIcons.pill),
            label: Text('View Treatment Plan ->'.tr()),
          ),
        ],
      ),
    );
  }
}

class DoctorTreatmentScreen extends StatelessWidget {
  const DoctorTreatmentScreen({super.key});

  int _confidencePctFor(String name, bool done) {
    final n = name.toLowerCase();
    if (n.contains('metformin')) return 95;
    if (n.contains('losartan') || n.contains('artan')) return 91;
    if (n.contains('atorvastatin') || n.contains('statin')) return 88;
    if (n.contains('empagliflozin') || n.contains('dapagliflozin')) return 93;
    return done ? 90 : 82;
  }

  String _predictingFor(String name) {
    final n = name.toLowerCase();
    if (n.contains('metformin')) return 'Glycemic control';
    if (n.contains('losartan') || n.contains('artan')) {
      return 'BP & Kidney protection';
    }
    if (n.contains('atorvastatin') || n.contains('statin')) {
      return 'Cholesterol management';
    }
    if (n.contains('empagliflozin') || n.contains('dapagliflozin')) {
      return 'Cardiorenal benefit';
    }
    return 'CKM risk reduction';
  }

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    final m = p.twin.medications;
    return _DoctorShell(
      screenId: 'D-07',
      title: 'Treatment Plan',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          ProCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: CKMColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        LucideIcons.pill,
                        size: 18,
                        color: CKMColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Suggested Medications',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (m.isEmpty)
                  _MedicationCard(
                    name: '—',
                    doseAndSchedule: 'No medications in mock twin',
                    confidencePct: 0,
                    predicting: 'Add in intake or API',
                  )
                else
                  for (final med in m)
                    _MedicationCard(
                      name: med.name,
                      doseAndSchedule: '${med.dose} ${med.schedule}',
                      confidencePct: _confidencePctFor(med.name, med.done),
                      predicting: _predictingFor(med.name),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ProCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: CKMColors.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        LucideIcons.activity,
                        size: 18,
                        color: CKMColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Lifestyle Recommendations',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (p.twin.lifestyleTips.isEmpty)
                  const _Recommendation(
                    'No lifestyle tips in mock data — align with twin follow-up in patient app.',
                  )
                else
                  for (final tip in p.twin.lifestyleTips) _Recommendation(tip),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.doctorWhatIf),
                    style: FilledButton.styleFrom(
                      backgroundColor: CKMColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(LucideIcons.flaskConical, size: 18),
                        SizedBox(width: 10),
                        Text(
                          'Test on Digital Twin →',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorWhatIfScreen extends StatefulWidget {
  const DoctorWhatIfScreen({super.key});

  @override
  State<DoctorWhatIfScreen> createState() => _DoctorWhatIfScreenState();
}

class _DoctorWhatIfScreenState extends State<DoctorWhatIfScreen> {
  final _scenarioName = TextEditingController(text: 'SGLT2 + stricter BP');
  final _treatmentInput = TextEditingController(
    text: 'Empagliflozin 25mg + Losartan 100mg',
  );
  bool _hasRun = false;

  @override
  void dispose() {
    _scenarioName.dispose();
    _treatmentInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    final t = p.twin;
    final bpAfter = _whatIfSimulatedBp(p.bp);
    final egfrAfter = (p.egfr + 6).clamp(15, 120);
    final hba1cAfter = (p.hba1c - 0.9).clamp(4.0, 20.0);
    final cvdBefore = t.riskCardio;
    final cvdAfter = (cvdBefore * 0.65).round().clamp(5, 99);

    if (!AppConfig.enableWhatIf) {
      return _DoctorShell(
        screenId: 'D-08',
        title: 'What-If',
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
          children: [
            _DoctorPatientContextBar(p: p),
            const SizedBox(height: 16),
            ProCard(
              color: CKMColors.warningSoft,
              borderColor: CKMColors.warning.withValues(alpha: .3),
              child: Text(
                'What-if simulation is off (ENABLE_WHATIF=false). Enable for demos that need treat-vs-treat comparison.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      );
    }
    return _DoctorShell(
      screenId: 'D-08',
      title: 'What-If\nSimulation',
      floatingButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _hasRun
                  ? () => Navigator.pushNamed(context, AppRoutes.doctorMonitor)
                  : null,
              icon: const Icon(LucideIcons.check),
              style: ElevatedButton.styleFrom(
                backgroundColor: CKMColors.success,
              ),
              label: const Text('Accept Treatment'),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _hasRun ? () {} : null,
                  icon: const Icon(LucideIcons.x, size: 16),
                  label: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _hasRun = false),
                  icon: const Icon(LucideIcons.refreshCcw, size: 16),
                  label: const Text('Try Again'),
                ),
              ),
            ],
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          ProCard(
            color: const Color(0xFFEFF6FF),
            borderColor: CKMColors.primary.withValues(alpha: 0.20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: CKMColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        LucideIcons.clipboardList,
                        size: 18,
                        color: CKMColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Treatment input',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter custom treatment to test on the digital twin:',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CKMColors.muted,
                      ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _treatmentInput,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Empagliflozin 25mg + Losartan 100mg',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: CKMColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: CKMColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: () => setState(() => _hasRun = true),
                    style: FilledButton.styleFrom(
                      backgroundColor: CKMColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(LucideIcons.sparkles, size: 18),
                    label: const Text(
                      'Run Simulation',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!_hasRun)
            ProCard(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CKMColors.border),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: CKMColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.clipboardList,
                        color: CKMColors.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Awaiting Simulation',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Adjust your hypothetical treatment above\nand hit Run Simulation.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: CKMColors.muted,
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            ProCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Simulation Results',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: CKMColors.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'Positive Outcome',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: CKMColors.success,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SimulationMetric(
                    label: 'Blood Pressure',
                    before: p.bp,
                    after: bpAfter,
                    delta: _signedPctDelta(_bpMean(p.bp), _bpMean(bpAfter)),
                  ),
                  _SimulationMetric(
                    label: 'eGFR',
                    before: '${p.egfr}',
                    after: '$egfrAfter mL/min',
                    delta: _signedPctDelta(p.egfr, egfrAfter),
                  ),
                  _SimulationMetric(
                    label: 'HbA1c',
                    before: '${p.hba1c.toStringAsFixed(1)}%',
                    after: '${hba1cAfter.toStringAsFixed(1)}%',
                    delta: _signedPctDelta(p.hba1c, hba1cAfter),
                  ),
                  _SimulationMetric(
                    label: 'CVD Risk',
                    before: '$cvdBefore%',
                    after: '$cvdAfter%',
                    delta: _signedPctDelta(cvdBefore, cvdAfter),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

enum PatientMonitorLayout { mobile, dashboardWide }

/// Live monitoring body shared by mobile monitor + dashboard patient records.
class PatientMonitorContent extends StatefulWidget {
  const PatientMonitorContent({
    super.key,
    required this.patient,
    this.showTwin = true,
    this.layout = PatientMonitorLayout.mobile,
    this.padding,
    this.scrollable = true,
  });

  final PatientProfile patient;
  final bool showTwin;
  final PatientMonitorLayout layout;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;

  @override
  State<PatientMonitorContent> createState() => _PatientMonitorContentState();
}

class _PatientMonitorContentState extends State<PatientMonitorContent> {
  int _metricChartIndex = 0;

  Widget _twinSection(PatientProfile p) {
    if (!widget.showTwin) return const SizedBox.shrink();
    final genderLabel = p.twin.gender.toLowerCase() == 'female'
        ? 'Female'.tr()
        : 'Male'.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DIGITAL TWIN — LIVE BODY MAP'.tr(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 1.1,
                fontWeight: FontWeight.w900,
                color: CKMColors.muted,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          '{name} · {gender} · sensor-linked 3D model'.tr(
            namedArgs: {'name': p.name, 'gender': genderLabel},
          ),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: CKMColors.muted,
              ),
        ),
        const SizedBox(height: 10),
        MedicalTwinView(
          key: ValueKey('${p.id}-${p.twin.gender}'),
          patient: p,
          compact: true,
          onExpand: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MedicalTwinScreen(patient: p),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _vitalRows(PatientTwinMetrics t) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _MonitorVitalPill(
                label: 'Weight'.tr(),
                value: t.weightKg.toStringAsFixed(1),
                unit: 'kg',
                icon: LucideIcons.scale,
                trend: t.weightTrend,
                baseColor: CKMColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MonitorVitalPill(
                label: 'Temperature'.tr(),
                value: t.temperatureC.toStringAsFixed(1),
                unit: '°C',
                icon: LucideIcons.thermometer,
                trend: t.tempTrendLabel,
                baseColor: const Color(0xFF0EA5E9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _MonitorVitalPill(
                label: 'Heart rate'.tr(),
                value: '${t.heartRateBpm}',
                unit: 'bpm',
                icon: LucideIcons.heart,
                trend: t.heartRateTrend,
                baseColor: const Color(0xFFE11D48),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MonitorVitalPill(
                label: 'Oxygen'.tr(),
                value: '${t.spo2}',
                unit: '%',
                icon: LucideIcons.activity,
                trend: t.spo2Trend,
                baseColor: const Color(0xFF10B981),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _mobileColumn(PatientProfile p, PatientTwinMetrics t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MonitorPatientInfoCard(patient: p),
        const SizedBox(height: 12),
        _twinSection(p),
        if (widget.showTwin) const SizedBox(height: 12),
        _MonitorCkmProblemsCard(p: p),
        const SizedBox(height: 12),
        _vitalRows(t),
        const SizedBox(height: 14),
        _MonitorChartCard(
          metricIndex: _metricChartIndex,
          onSelect: (i) => setState(() => _metricChartIndex = i),
          patient: p,
        ),
        const SizedBox(height: 12),
        _MonitorLabBarsCard(p: p),
        const SizedBox(height: 12),
        _MonitorAiCard(p: p),
        const SizedBox(height: 12),
        _MonitorRiskColumn(t: t),
        const SizedBox(height: 12),
        _MonitorUpcomingCard(p: p, t: t),
      ],
    );
  }

  Widget _dashboardWideLayout(PatientProfile p, PatientTwinMetrics t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  _MonitorPatientInfoCard(patient: p),
                  const SizedBox(height: 16),
                  _MonitorCkmProblemsCard(p: p),
                  const SizedBox(height: 16),
                  _MonitorLabBarsCard(p: p),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  _vitalRows(t),
                  const SizedBox(height: 16),
                  _MonitorChartCard(
                    metricIndex: _metricChartIndex,
                    onSelect: (i) => setState(() => _metricChartIndex = i),
                    patient: p,
                  ),
                  const SizedBox(height: 16),
                  _MonitorRiskColumn(t: t),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _MonitorAiCard(p: p)),
            const SizedBox(width: 20),
            Expanded(child: _MonitorUpcomingCard(p: p, t: t)),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    final t = p.twin;
    if (widget.layout == PatientMonitorLayout.dashboardWide) {
      return Padding(
        padding: widget.padding ?? EdgeInsets.zero,
        child: _dashboardWideLayout(p, t),
      );
    }
    final column = _mobileColumn(p, t);
    if (!widget.scrollable) {
      return Padding(
        padding: widget.padding ?? EdgeInsets.zero,
        child: column,
      );
    }
    return ListView(
      padding: widget.padding ?? const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [column],
    );
  }
}

class DoctorMonitorScreen extends StatefulWidget {
  const DoctorMonitorScreen({super.key});

  @override
  State<DoctorMonitorScreen> createState() => _DoctorMonitorScreenState();
}

class _DoctorMonitorScreenState extends State<DoctorMonitorScreen> {
  Widget _appBarTitle(BuildContext context, PatientProfile p) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'LIVE MONITORING'.tr(),
          style: t.labelSmall?.copyWith(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
            color: CKMColors.doctorMobileHeaderSubtitle,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Flexible(
              child: Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.titleLarge?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: PopupMenuButton<PatientProfile>(
                padding: EdgeInsets.zero,
                tooltip: 'Switch patient',
                onSelected: (q) {
                  CKMRepository.selectPatient(q);
                  setState(() {});
                },
                itemBuilder: (c) {
                  return [
                    for (final o in CKMRepository.patients)
                      PopupMenuItem<PatientProfile>(
                        value: o,
                        child: Row(
                          children: [
                            Expanded(child: Text(o.name)),
                            if (o.id == p.id)
                              const Icon(
                                LucideIcons.check,
                                size: 16,
                                color: CKMColors.doctorMobileHeaderBlue,
                              ),
                          ],
                        ),
                      ),
                  ];
                },
                child: const Padding(
                  padding: EdgeInsets.only(left: 2, right: 4),
                  child: Icon(
                    LucideIcons.chevronDown,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    return _DoctorShell(
      screenId: 'D-09',
      title: '',
      titleWidget: _appBarTitle(context, p),
      bottomIndex: 2,
      child: PatientMonitorContent(
        key: ValueKey('${p.id}-${p.twin.gender}'),
        patient: p,
        showTwin: true,
      ),
    );
  }
}

class _MonitorPatientInfoCard extends StatelessWidget {
  const _MonitorPatientInfoCard({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            patient.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${patient.twin.gender} · ${patient.age} yrs · ID ${patient.id}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: CKMColors.muted),
          ),
          const SizedBox(height: 10),
          _MonitorInfoRow(
            icon: LucideIcons.stethoscope,
            label: 'CKM stage',
            value: patient.stage,
          ),
          const SizedBox(height: 6),
          _MonitorInfoRow(
            icon: LucideIcons.phone,
            label: 'Phone',
            value: patient.phone,
          ),
          const SizedBox(height: 6),
          _MonitorInfoRow(
            icon: LucideIcons.refreshCw,
            label: 'Last sync'.tr(),
            value: patient.lastSync,
          ),
        ],
      ),
    );
  }
}

class _MonitorInfoRow extends StatelessWidget {
  const _MonitorInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: CKMColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: CKMColors.muted),
              children: [
                TextSpan(text: '$label: '),
                TextSpan(
                  text: value,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(
                    color: CKMColors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MonitorCkmProblemsCard extends StatelessWidget {
  const _MonitorCkmProblemsCard({required this.p});

  final PatientProfile p;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'CKM focus'.tr(),
            icon: LucideIcons.clipboardList,
            trailing: StabilityBadge(stable: p.isStable),
          ),
          const SizedBox(height: 10),
          _CkmFocusRow(
            title: p.stage,
            subtitle: 'CKD trajectory from twin + labs',
            icon: LucideIcons.trendingUp,
            color: CKMColors.destructive,
          ),
          const SizedBox(height: 8),
          _CkmFocusRow(
            title: 'HbA1c ${p.hba1c}%',
            subtitle: p.hba1c > 7.0
                ? 'Above typical glycemic target'
                : 'At or near target range',
            icon: LucideIcons.droplet,
            color: p.hba1c > 7.0
                ? CKMColors.warning
                : CKMColors.success,
          ),
          const SizedBox(height: 8),
          _CkmFocusRow(
            title: 'BP ${p.bp}',
            subtitle: _bpStatusLabel(p.bp) == 'NORMAL'
                ? 'Within monitoring band'
                : 'Needs follow-up in twin plan',
            icon: LucideIcons.activity,
            color: _statusColor(_bpStatusLabel(p.bp)),
          ),
          const SizedBox(height: 8),
          _CkmFocusRow(
            title: 'eGFR ${p.egfr} mL/min',
            subtitle: p.egfr < 60
                ? 'Reduced reserve — protect BP & glucose'
                : 'Renal function acceptable for now',
            icon: LucideIcons.gauge,
            color: p.egfr < 60
                ? CKMColors.warning
                : CKMColors.success,
          ),
        ],
      ),
    );
  }
}

class _CkmFocusRow extends StatelessWidget {
  const _CkmFocusRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const Icon(
          LucideIcons.chevronRight,
          size: 18,
          color: CKMColors.muted,
        ),
      ],
    );
  }
}

class _MonitorVitalPill extends StatelessWidget {
  const _MonitorVitalPill({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.trend,
    required this.baseColor,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final String trend;
  final Color baseColor;

  @override
  Widget build(BuildContext context) {
    final trendColor = _trendPillColor(trend);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CKMColors.border),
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
              Icon(icon, size: 16, color: baseColor),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: trendColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  _formatTrend(trend),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: trendColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: CKMColors.muted),
          ),
          const SizedBox(height: 2),
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: CKMColors.foreground,
              ),
              children: [
                TextSpan(text: value),
                TextSpan(
                  text: ' $unit',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CKMColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatTrend(String raw) {
  final t = raw.trim();
  if (t.isEmpty) {
    return '—';
  }
  if (t.toLowerCase() == 'stable' ||
      t.toLowerCase().contains('stable')) {
    return t.length > 8 ? t.substring(0, 8) : t;
  }
  if (t.startsWith('+') || t.startsWith('-')) {
    return t;
  }
  return t;
}

Color _trendPillColor(String raw) {
  final t = raw.trim().toLowerCase();
  if (t.isEmpty) {
    return CKMColors.muted;
  }
  if (t.contains('stable')) {
    return CKMColors.success;
  }
  if (raw.trim().startsWith('-')) {
    return CKMColors.success;
  }
  if (raw.trim().startsWith('+')) {
    return CKMColors.destructive;
  }
  return CKMColors.muted;
}

class _MonitorChartCard extends StatelessWidget {
  const _MonitorChartCard({
    required this.metricIndex,
    required this.onSelect,
    required this.patient,
  });

  final int metricIndex;
  final void Function(int) onSelect;
  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    final labels = [
      'Glucose',
      'Blood pressure',
      'Heart rate'.tr(),
      'Oxygen'.tr(),
    ];
    final t = patient.twin;
    final series = _chartSeries(patient, metricIndex);
    final unit = switch (metricIndex) {
      0 => 'mg/dL (7d)',
      1 => 'mmHg sys (7d est.)',
      2 => 'bpm (7d est.)',
      _ => '% (7d est.)',
    };
    return ProCard(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'HEALTH TREND'.tr(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.1,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Material(
                      color: metricIndex == i
                          ? CKMColors.primary
                          : CKMColors.muted.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: () => onSelect(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          child: Text(
                            labels[i],
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: metricIndex == i
                                  ? Colors.white
                                  : CKMColors.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: _MonitorLineChart(
              values: series,
              color: metricIndex == 1
                  ? const Color(0xFF7C3AED)
                  : metricIndex == 2
                  ? const Color(0xFFE11D48)
                  : metricIndex == 3
                  ? const Color(0xFF10B981)
                  : CKMColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            unit,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: CKMColors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            'Current: ${switch (metricIndex) {
              0 => '${t.glucoseMgDl} mg/dL',
              1 => patient.bp,
              2 => '${t.heartRateBpm} bpm',
              _ => '${t.spo2}%',
            }}',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

List<double> _chartSeries(PatientProfile p, int index) =>
    PatientDataHelpers.chartSeries(p, index);

class _MonitorLineChart extends StatelessWidget {
  const _MonitorLineChart({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const Center(child: Text('—'));
    }
    return LayoutBuilder(
      builder: (context, c) {
        return CustomPaint(
          painter: _MonitorLineChartPainter(values: values, lineColor: color),
          size: Size(c.maxWidth, 110),
        );
      },
    );
  }
}

class _MonitorLineChartPainter extends CustomPainter {
  _MonitorLineChartPainter({required this.values, required this.lineColor});

  final List<double> values;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }
    var minV = values.reduce(math.min);
    var maxV = values.reduce(math.max);
    if (minV == maxV) {
      minV = minV * 0.9;
      maxV = maxV * 1.1;
    } else {
      final pad = (maxV - minV) * 0.12;
      minV -= pad;
      maxV += pad;
    }
    final range = (maxV - minV).clamp(1.0, double.infinity);
    final n = values.length;
    if (n < 2) {
      return;
    }
    final path = Path();
    final fill = Path();
    for (var i = 0; i < n; i++) {
      final x = size.width * (i / (n - 1));
      final y = size.height * (1.0 - (values[i] - minV) / range);
      if (i == 0) {
        path.moveTo(x, y);
        fill.moveTo(x, size.height);
        fill.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fill.lineTo(x, y);
      }
    }
    fill
      ..lineTo(size.width, size.height)
      ..close();
    final g = lineColor.withValues(alpha: 0.12);
    canvas.drawPath(fill, Paint()..color = g);
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MonitorLineChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.lineColor != lineColor;
  }
}

class _MonitorLabBarsCard extends StatelessWidget {
  const _MonitorLabBarsCard({required this.p});

  final PatientProfile p;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'Key labs (twin + profile)',
            icon: LucideIcons.flaskConical,
            trailing: Text(
              'Adherence ${p.adherence}%',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          _CkmMetricBar(
            name: 'HbA1c',
            value: p.hba1c,
            max: 12,
            targetMax: 7,
            unit: '%',
            warnAbove: 7.5,
          ),
          const SizedBox(height: 10),
          _CkmMetricBar(
            name: 'eGFR',
            value: p.egfr.toDouble(),
            max: 120.0,
            targetMax: 60,
            unit: ' mL/min',
            warnAbove: 0,
            invertWarn: true,
          ),
        ],
      ),
    );
  }
}

class _CkmMetricBar extends StatelessWidget {
  const _CkmMetricBar({
    required this.name,
    required this.value,
    required this.max,
    required this.targetMax,
    required this.unit,
    this.warnAbove = 0,
    this.invertWarn = false,
  });

  final String name;
  final double value;
  final double max;
  final double targetMax;
  final String unit;
  final double warnAbove;
  final bool invertWarn;

  @override
  Widget build(BuildContext context) {
    final f = (value / max).clamp(0.0, 1.0);
    final inRange = invertWarn
        ? value >= targetMax
        : (warnAbove > 0 ? value <= warnAbove : value <= targetMax);
    final c = inRange ? CKMColors.success : CKMColors.warning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              name,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              '${name == 'eGFR' ? value.toInt() : _fmtOne(value)}$unit / ${name == 'eGFR' ? targetMax.toInt() : _fmtOne(targetMax)}$unit',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: CKMColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: f,
            minHeight: 8,
            backgroundColor: CKMColors.border.withValues(alpha: 0.4),
            valueColor: AlwaysStoppedAnimation<Color>(c),
          ),
        ),
      ],
    );
  }
}

String _fmtOne(double v) {
  if (v == v.roundToDouble()) {
    return v.toInt().toString();
  }
  return v.toStringAsFixed(1);
}

class _MonitorAiCard extends StatelessWidget {
  const _MonitorAiCard({required this.p});

  final PatientProfile p;

  @override
  Widget build(BuildContext context) {
    final lines = explainabilityLinesFor(p);
    return ProCard(
      color: CKMColors.primarySoft,
      borderColor: CKMColors.primary.withValues(alpha: 0.22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'AI twin summary',
            icon: LucideIcons.sparkles,
            color: CKMColors.primary,
            trailing: PillBadge(
              label: 'LIVE',
              color: CKMColors.primary,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            lines.join(' '),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _MonitorRiskColumn extends StatelessWidget {
  const _MonitorRiskColumn({required this.t});

  final PatientTwinMetrics t;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (t.riskCardio, 'Cardiovascular', 'BP + twin trajectory'),
      (t.riskDiabetes, 'Type 2 diabetes', 'Glycemia & duration'),
      (t.riskKidney, 'CKD / kidney', 'eGFR + protein load'),
    ];
    return ProCard(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RISK OUTLOOK',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.1,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _MonitorRiskRow(
              score: rows[i].$1,
              label: rows[i].$2,
              factors: rows[i].$3,
            ),
          ],
        ],
      ),
    );
  }
}

class _MonitorRiskRow extends StatelessWidget {
  const _MonitorRiskRow({
    required this.score,
    required this.label,
    required this.factors,
  });

  final int score;
  final String label;
  final String factors;

  @override
  Widget build(BuildContext context) {
    final r = _riskLabel(score);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 46,
          height: 46,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: (score / 100).clamp(0.0, 1.0),
                strokeWidth: 4,
                backgroundColor: CKMColors.border.withValues(alpha: 0.4),
                color: _riskColor(score),
              ),
              Center(
                child: Text(
                  '$score%',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                factors,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: CKMColors.muted),
              ),
            ],
          ),
        ),
        RiskBadge(risk: r),
      ],
    );
  }
}

String _riskLabel(int score) {
  if (score < 40) {
    return 'low';
  }
  if (score < 65) {
    return 'medium';
  }
  return 'high';
}

Color _riskColor(int score) {
  if (score < 40) {
    return CKMColors.success;
  }
  if (score < 65) {
    return CKMColors.warning;
  }
  return CKMColors.destructive;
}

class _MonitorUpcomingCard extends StatelessWidget {
  const _MonitorUpcomingCard({required this.p, required this.t});

  final PatientProfile p;
  final PatientTwinMetrics t;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PillBadge(
                label: 'Planned',
                color: CKMColors.success,
                backgroundColor: Color(0xFFD1FAE5),
              ),
              const Spacer(),
              Text(
                t.nextCheckup,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Follow-up',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: CKMColors.muted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            p.name,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Twin check-up · review labs & BP',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          const _TimeDot(label: '09:00', text: 'Check-in & vitals link'),
          const SizedBox(height: 6),
          const _TimeDot(
            label: '09:15',
            text: 'Consultation · CKM plan update',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _TimeDot extends StatelessWidget {
  const _TimeDot({
    required this.label,
    required this.text,
    this.isLast = false,
  });

  final String label;
  final String text;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: CKMColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 22,
                color: CKMColors.border,
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                text,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _bpStatusLabel(String bp) {
  final parts = bp.split('/');
  if (parts.length != 2) return 'WATCH';
  final sys = int.tryParse(parts[0].trim());
  if (sys == null) return 'WATCH';
  if (sys >= 140) return 'HIGH';
  if (sys >= 130) return 'ELEVATED';
  return 'NORMAL';
}

Color _statusColor(String status) {
  return switch (status) {
    'NORMAL' => CKMColors.success,
    'ELEVATED' => CKMColors.warning,
    'HIGH' => CKMColors.destructive,
    'LOW' => CKMColors.destructive,
    'WATCH' => CKMColors.destructive,
    _ => CKMColors.muted,
  };
}

String _whatIfSimulatedBp(String bp) {
  final parts = bp.split('/');
  if (parts.length != 2) return bp;
  final sys0 = int.tryParse(parts[0].trim());
  final dia0 = int.tryParse(parts[1].trim());
  if (sys0 == null || dia0 == null) return bp;
  final sys = (sys0 - 12).clamp(90, 200);
  final dia = (dia0 - 6).clamp(55, 120);
  return '$sys/$dia';
}

String _signedPctDelta(num before, num after) {
  if (before == 0) return '0%';
  final raw = ((after - before) / before * 100).round();
  return '${raw >= 0 ? '+' : ''}$raw%';
}

/// Rough mean pressure for % delta (demo).
double _bpMean(String bp) {
  final parts = bp.split('/');
  if (parts.length != 2) return 0;
  final a = int.tryParse(parts[0].trim());
  final b = int.tryParse(parts[1].trim());
  if (a == null || b == null) return 0;
  return (a + b) / 2;
}

class DoctorChatScreen extends StatelessWidget {
  const DoctorChatScreen({super.key, this.focusPatientName});

  /// Set via [Navigator.pushNamed] `arguments` (patient name).
  final String? focusPatientName;

  @override
  Widget build(BuildContext context) {
    final title = focusPatientName ?? 'Consultation';
    return _DoctorShell(
      screenId: 'D-10',
      title: title,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
              children: const [
                Center(
                  child: PillBadge(label: 'TODAY', color: CKMColors.muted),
                ),
                SizedBox(height: 20),
                _ChatBubble(
                  text:
                      'Hello Doctor, I noticed a slight spike in my blood pressure this morning after exercise.',
                  time: '09:12 AM',
                ),
                _ChatBubble(
                  text:
                      'I see that in the real-time feed. I am running a What-If simulation now to see if we need to adjust your Losartan dose.',
                  time: '09:14 AM',
                  isDoctor: true,
                ),
                _ChatBubble(
                  text:
                      'Understood. Please rest for 30 minutes and log your BP again. I have sent the updated plan to your dashboard.',
                  time: '09:15 AM',
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: CKMColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: CKMColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.chevronRight,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DoctorSettingsScreen extends StatelessWidget {
  const DoctorSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _DoctorShell(
      screenId: 'D-11',
      title: 'Settings'.tr(),
      bottomIndex: 3,
      headerExtension: const Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 20),
        child: _DoctorSettingsGlassProfile(),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
        children: [
          ProCard(
            child: Column(
              children: [
                _SettingsTitle('ACCOUNT & PROFESSIONAL'.tr()),
                _SettingsRow(
                  icon: LucideIcons.clipboardList,
                  title: 'Professional Profile'.tr(),
                  subtitle: 'Specialty, Credentials & License'.tr(),
                ),
                const _SettingsDivider(),
                _SettingsRow(
                  icon: LucideIcons.shieldCheck,
                  title: 'Privacy Policy'.tr(),
                  subtitle: 'Hospital & Patient Data Regulations'.tr(),
                ),
                const _SettingsDivider(),
                _SettingsRow(
                  icon: LucideIcons.lock,
                  title: 'Change Password'.tr(),
                  subtitle: 'Last changed 14 days ago'.tr(),
                  color: CKMColors.doctorMobileAlertRed,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ProCard(
            child: Column(
              children: [
                _SettingsTitle('SYSTEM PREFERENCES'.tr()),
                LanguageSettingTile(
                  scope: AppLocaleScope.doctorMobile,
                  iconColor: CKMColors.doctorMobileHeaderBlue,
                  activeThumbColor: CKMColors.doctorMobileHeaderBlue,
                  activeTrackColor: CKMColors.doctorMobileHeaderBlue
                      .withValues(alpha: 0.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.pushReplacementNamed(context, AppRoutes.role),
            style: OutlinedButton.styleFrom(
              foregroundColor: CKMColors.doctorMobileAlertRed,
              side: BorderSide(
                color: CKMColors.doctorMobileAlertRed.withValues(alpha: 0.4),
              ),
              backgroundColor: Colors.white,
            ),
            icon: const Icon(LucideIcons.x, size: 16),
            label: Text('Sign Out'.tr()),
          ),
        ],
      ),
    );
  }
}

class _DoctorSettingsGlassProfile extends StatelessWidget {
  const _DoctorSettingsGlassProfile();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${PatientDataHelpers.doctorName} · ${PatientDataHelpers.doctorSpecialty} · ${CKMRepository.patients.length} ${'active patients'.tr()}',
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          decoration: BoxDecoration(
            color: CKMColors.doctorMobileGlassCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: CKMColors.doctorMobileGlassBorder,
              width: 0.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white30),
                ),
                child: const Icon(
                  LucideIcons.stethoscope,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dr. Sarah Ahmed',
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Doctor ID: D-007',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: CKMColors.doctorMobileSuccessGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Cardiologist - Active',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                LucideIcons.chevronRight,
                color: Colors.white70,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Patient identity strip for doctor flows (AI, treatment, what-if).
class _DoctorPatientContextBar extends StatelessWidget {
  const _DoctorPatientContextBar({required this.p});

  final PatientProfile p;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          SoftIcon(
            icon: LucideIcons.user,
            size: 46,
            iconSize: 22,
            color: CKMColors.doctorMobileHeaderBlue,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${p.id} · ${p.twin.gender} · ${p.age} yrs · ${p.stage}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'BP ${p.bp} · HbA1c ${p.hba1c}% · eGFR ${p.egfr}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CKMColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          PillBadge(
            label: p.isStable ? 'Stable' : 'Review',
            color: p.isStable ? CKMColors.success : CKMColors.warning,
          ),
        ],
      ),
    );
  }
}

class _DoctorShell extends StatelessWidget {
  const _DoctorShell({
    required this.screenId,
    required this.title,
    required this.child,
    this.showBack = true,
    this.onBack,
    this.bottomIndex,
    this.floatingButton,
    this.titleWidget,
    this.headerExtension,
  });

  final String screenId;
  final String title;
  final Widget? titleWidget;
  final Widget? headerExtension;
  final Widget child;
  final bool showBack;
  final VoidCallback? onBack;
  final int? bottomIndex;
  final Widget? floatingButton;

  @override
  Widget build(BuildContext context) {
    const barColor = CKMColors.doctorMobileHeaderBlue;
    final header = AppScreenHeader(
      title: titleWidget != null ? '' : title,
      titleWidget: titleWidget,
      showBack: showBack,
      onBack: onBack ?? () => ckmPopOrNamed(context, AppRoutes.doctorHome),
      dark: true,
      trailing: screenId == 'D-09'
          ? const PillBadge(
              label: 'LIVE',
              color: CKMColors.doctorMobileSuccessGreen,
              icon: LucideIcons.activity,
              backgroundColor: Color(0x4DFFFFFF),
            )
          : screenId == 'D-06'
          ? const PillBadge(
              label: 'AI Powered',
              color: CKMColors.primary,
              icon: LucideIcons.sparkles,
            )
          : screenId == 'D-08'
          ? const PillBadge(
              label: 'Test Treatment',
              color: CKMColors.secondary,
              icon: LucideIcons.flaskConical,
            )
          : screenId == 'D-11'
          ? const Icon(
              LucideIcons.settings,
              color: Colors.white70,
              size: 20,
            )
          : null,
    );
    return Scaffold(
      backgroundColor: CKMColors.doctorMobileCanvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: barColor,
              child: headerExtension != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        headerExtension!,
                      ],
                    )
                  : header,
            ),
            Expanded(child: child),
            if (floatingButton != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                child: floatingButton!,
              ),
            if (bottomIndex != null)
              SafeArea(
                top: false,
                child: Builder(
                  builder: (context) {
                    final currentTab = bottomIndex!;
                    return MobileBottomNav(
                      activeIndex: currentTab,
                      onItemTap: (i) {
                        if (i == currentTab) return;
                        if (i < 0 || i >= _doctorTabRoutes.length) return;
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          _doctorTabRoutes[i],
                          (route) => false,
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(26),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: CKMColors.doctorMobileCardBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: CKMColors.foreground.withValues(alpha: 0.07),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            SoftIcon(
              icon: icon,
              color: CKMColors.doctorMobileActionIcon,
              size: 50,
              iconSize: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    style: t.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      height: 1.15,
                      color: CKMColors.doctorMobileSectionTitle,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: t.bodyMedium?.copyWith(
                      color: CKMColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  const _MedicationCard({
    required this.name,
    required this.doseAndSchedule,
    required this.confidencePct,
    required this.predicting,
  });

  final String name;
  final String doseAndSchedule;
  final int confidencePct;
  final String predicting;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CKMColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: CKMColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.pencil, color: CKMColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (confidencePct > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: CKMColors.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$confidencePct%',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: CKMColors.primary,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    doseAndSchedule,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: CKMColors.muted,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.sparkles,
                        size: 14,
                        color: CKMColors.success,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Predicting: $predicting',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: CKMColors.success,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Recommendation extends StatelessWidget {
  const _Recommendation(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: CKMColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComplicationTile extends StatelessWidget {
  const _ComplicationTile({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CKMColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              LucideIcons.sparkles,
              size: 16,
              color: CKMColors.destructive,
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 58,
              child: Text(
                title.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: Text(body.tr(), style: Theme.of(context).textTheme.bodyMedium),
            ),
            const SizedBox(width: 8),
            PillBadge(label: 'High'.tr(), color: CKMColors.destructive),
          ],
        ),
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine(
    this.label,
    this.value,
    this.caption, {
    this.color = CKMColors.warning,
  });

  final String label;
  final double value;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.tr(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                caption,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: color.withValues(alpha: .12),
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SimulationMetric extends StatelessWidget {
  const _SimulationMetric({
    required this.label,
    required this.before,
    required this.after,
    required this.delta,
  });

  final String label;
  final String before;
  final String after;
  final String delta;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CKMColors.background,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.labelLarge,
                    children: [
                      TextSpan(
                        text: before,
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: CKMColors.muted,
                        ),
                      ),
                      const TextSpan(text: '   >   '),
                      TextSpan(
                        text: after,
                        style: const TextStyle(
                          color: CKMColors.foreground,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          PillBadge(label: delta, color: CKMColors.success),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.text,
    required this.time,
    this.isDoctor = false,
  });

  final String text;
  final String time;
  final bool isDoctor;

  @override
  Widget build(BuildContext context) {
    final color = isDoctor ? CKMColors.primary : Colors.white;
    final foreground = isDoctor ? Colors.white : CKMColors.foreground;
    return Align(
      alignment: isDoctor ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: 232,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isDoctor ? 16 : 4),
            bottomRight: Radius.circular(isDoctor ? 4 : 16),
          ),
          border: isDoctor ? null : Border.all(color: CKMColors.border),
          boxShadow: [
            BoxShadow(
              color: CKMColors.foreground.withValues(alpha: .04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                time,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isDoctor ? Colors.white70 : CKMColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTitle extends StatelessWidget {
  const _SettingsTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: CKMColors.muted,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color = CKMColors.primary,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SoftIcon(icon: icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        const Icon(LucideIcons.chevronRight, size: 18, color: CKMColors.muted),
      ],
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 13),
      child: Divider(height: 1, color: CKMColors.border),
    );
  }
}

