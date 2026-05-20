import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../app/app_routes.dart';
import '../../core/session/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../data/ckm_repository.dart';
import '../doctor_mobile/doctor_mobile_screens.dart';

/// In-dashboard patient live monitor (same content as mobile, no 3D twin).
class DashboardPatientMonitorPanel extends StatelessWidget {
  const DashboardPatientMonitorPanel({
    super.key,
    required this.patient,
    this.onBack,
    this.onPatientSelected,
    this.wideLayout = true,
  });

  final PatientProfile patient;
  final VoidCallback? onBack;
  final ValueChanged<PatientProfile>? onPatientSelected;
  final bool wideLayout;

  @override
  Widget build(BuildContext context) {
    final p = patient;
    final t = p.twin;
    final risk = t.overallRiskScore.clamp(0, 100);
    final unstable = !p.isStable;

    void selectPatient(PatientProfile next) {
      CKMRepository.selectPatient(next);
      context.read<AppState>().focusDoctorDashboardPatient(patientId: next.id);
      onPatientSelected?.call(next);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onBack != null) ...[
                IconButton(
                  tooltip: 'Back'.tr(),
                  onPressed: onBack,
                  icon: const Icon(LucideIcons.arrowLeft, size: 20),
                  style: IconButton.styleFrom(
                    backgroundColor: CKMColors.primarySoft,
                    foregroundColor: CKMColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              CircleAvatar(
                radius: 26,
                backgroundColor: CKMColors.primarySoft,
                child: Text(
                  p.avatar,
                  style: const TextStyle(
                    color: CKMColors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIVE MONITORING'.tr(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w900,
                            color: CKMColors.muted,
                          ),
                    ),
                    const SizedBox(height: 6),
                    PopupMenuButton<PatientProfile>(
                      tooltip: 'Switch patient'.tr(),
                      offset: const Offset(0, 40),
                      onSelected: selectPatient,
                      itemBuilder: (ctx) => [
                        for (final o in CKMRepository.patients)
                          PopupMenuItem(
                            value: o,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    o.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: o.id == p.id
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (o.id == p.id)
                                  const Icon(
                                    LucideIcons.check,
                                    size: 16,
                                    color: CKMColors.primary,
                                  ),
                              ],
                            ),
                          ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: CKMColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: CKMColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              LucideIcons.chevronDown,
                              size: 18,
                              color: CKMColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${p.id} · ${p.stage} · ${'Last sync'.tr()}: ${p.lastSync}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: CKMColors.muted,
                          ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.end,
                    children: [
                      PillBadge(
                        label: unstable ? 'UNSTABLE'.tr() : 'STABLE'.tr(),
                        color: unstable ? CKMColors.destructive : CKMColors.success,
                        backgroundColor: unstable
                            ? CKMColors.destructiveSoft
                            : CKMColors.secondarySoft,
                      ),
                      PillBadge(
                        label: '${'Risk'.tr()} $risk/100',
                        color: CKMColors.primary,
                        backgroundColor: CKMColors.primarySoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      CKMRepository.selectPatient(p);
                      Navigator.pushNamed(
                        context,
                        AppRoutes.doctorDashboardEditPatient,
                      );
                    },
                    icon: const Icon(LucideIcons.pencil, size: 16),
                    label: Text('Edit patient'.tr()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CKMColors.primary,
                      side: const BorderSide(color: CKMColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: PatientMonitorContent(
              key: ValueKey('${p.id}-${p.twin.gender}'),
              patient: p,
              showTwin: false,
              layout: wideLayout
                  ? PatientMonitorLayout.dashboardWide
                  : PatientMonitorLayout.mobile,
              padding: EdgeInsets.zero,
              scrollable: false,
            ),
          ),
        ),
      ],
    );
  }
}

class DashboardPatientRecordsPlaceholder extends StatelessWidget {
  const DashboardPatientRecordsPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: CKMColors.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              LucideIcons.users,
              color: CKMColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Select a patient'.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose a patient from the list to open live monitoring in the dashboard.'
                .tr(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: CKMColors.muted,
                ),
          ),
        ],
      ),
    );
  }
}
