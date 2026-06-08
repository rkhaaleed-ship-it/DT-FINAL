import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../app/app_routes.dart';
import '../../core/locale/app_locale_service.dart';
import '../../core/locale/language_setting_tile.dart';
import '../../core/config/app_config.dart';
import '../../core/feedback/ckm_feedback.dart';
import '../../core/clinical/twin_explainability.dart';
import '../../core/auth/auth_navigation.dart';
import '../../core/navigation/doctor_workspace_navigation.dart';
import '../../core/session/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ckm_patient_list_tile.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../core/ui/ckm_loading.dart';
import '../../data/ckm_repository.dart';
import '../../data/patient_data_helpers.dart';
import 'widgets/dashboard_what_if_section.dart';
import 'widgets/overview_clinical_layout.dart';
import '../twin/dashboard_twin_rail.dart';
import '../../core/validation/ckm_validation.dart';
import '../../data/ckm_clinical_schema.dart';
import '../../data/ckm_patient_snapshot.dart';
import '../../data/ckm_snapshot_repository.dart';
import '../../data/patient_twin_metrics.dart';
import '../doctor_mobile/ckm_medication_flags_section.dart';
import '../doctor_mobile/ckm_snapshot_form_section.dart';
import '../doctor_shared/patient_context_hero.dart';
// (intentionally no mobile imports here; dashboard has its own treatment layout)

/// Web dashboard: staff identity card (navy + clinic accent) — see product reference.
abstract final class _DocDashProfile {
  static const cardNavy = Color(0xFF0D1B2A);
  static const signOutNavy = Color(0xFF1B263B);
  static const accent = Color(0xFF00A8E8);
  static const labelMuted = Color(0xFF9DA3A9);
}

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  static const _tabs = [
    ('Overview', LucideIcons.layoutDashboard),
    ('Patient Records', LucideIcons.users),
    ('AI & CKM Insights', LucideIcons.brain),
    ('Treatment Lab', LucideIcons.flaskConical),
    ('Live Monitoring', LucideIcons.activity),
    ('Consultation', LucideIcons.messagesSquare),
    ('Settings', LucideIcons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final tab = app.doctorDashboardTab.clamp(0, _tabs.length - 1);
        return Scaffold(
          backgroundColor: CKMColors.background,
          body: LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Sidebar(
                    tab: tab,
                    tabs: _tabs,
                    onChanged: (i) {
                      if (i == 1 && tab != 1) {
                        app.focusDoctorDashboardPatient(patientId: null);
                      }
                      app.setDoctorDashboardTab(i);
                    },
                  ),
                  Expanded(
                    child: GradientCanvas(
                      meshAccent: CKMColors.primary,
                      meshAccent2: CKMColors.secondary,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DashboardHeader(
                              title: _tabs[tab].$1.tr(),
                              tabIndex: tab,
                            ),
                            const SizedBox(height: 24),
                            Expanded(child: _DashboardTab(index: tab)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.tab,
    required this.tabs,
    required this.onChanged,
  });

  final int tab;
  final List<(String, IconData)> tabs;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 304,
      decoration: BoxDecoration(
        gradient: CKMVisual.sidebarGradient,
        boxShadow: [
          BoxShadow(
            color: CKMColors.primary.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(4, 0),
            spreadRadius: -2,
          ),
          const BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(4, 0),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(size: 52),
              const SizedBox(width: CKMSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CLINIC PRO'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'CKM Digital Twin'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white60,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: CKMSpacing.lg),
          Expanded(
            child: ListView.builder(
              itemCount: tabs.length,
              padding: EdgeInsets.zero,
              itemBuilder: (context, i) {
                final active = tab == i;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onChanged(i),
                      borderRadius: BorderRadius.circular(12),
                      hoverColor: Colors.white.withValues(alpha: 0.06),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: active
                              ? CKMVisual.sidebarActiveGradient
                              : null,
                          color: active ? null : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: active
                              ? Border.all(
                                  color: CKMColors.clinicAccentBlue
                                      .withValues(alpha: 0.4),
                                )
                              : null,
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: CKMColors.primary
                                        .withValues(alpha: 0.18),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              tabs[i].$2,
                              color: active ? Colors.white : Colors.white54,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                tabs[i].$1.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: active ? Colors.white : Colors.white60,
                                  fontSize: 14,
                                  fontWeight:
                                      active ? FontWeight.w600 : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: CKMSpacing.md),
          _DoctorStaffProfileBar(
            onReturnToMobile: () {
              Navigator.pushNamed(context, AppRoutes.doctorHome);
            },
            onSignOut: () => AuthNavigation.signOutAndGoToRole(context),
          ),
        ],
      ),
    );
  }
}

class _DoctorStaffProfileBar extends StatelessWidget {
  const _DoctorStaffProfileBar({
    required this.onReturnToMobile,
    required this.onSignOut,
  });

  final VoidCallback onReturnToMobile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        decoration: BoxDecoration(
          color: _DocDashProfile.cardNavy,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _DocDashProfile.accent,
                      width: 1.5,
                    ),
                    color: _DocDashProfile.cardNavy,
                  ),
                  child: const Icon(
                    LucideIcons.stethoscope,
                    color: _DocDashProfile.accent,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'VERIFIED STAFF'.tr(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: _DocDashProfile.labelMuted,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              fontSize: 9,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dr. Sarah Ahmed'.tr(),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              height: 1.1,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onReturnToMobile,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.10),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Return to mobile app'.tr(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: onSignOut,
              style: FilledButton.styleFrom(
                backgroundColor: _DocDashProfile.signOutNavy,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Sign out account'.tr(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.title, required this.tabIndex});

  final String title;
  final int tabIndex;

  @override
  Widget build(BuildContext context) {
    final isOverview = tabIndex == 0;
    final sub = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: CKMColors.muted,
      fontSize: 15,
      height: 1.35,
    );
    return LayoutBuilder(
      builder: (context, c) {
        Widget pill(String label, {Widget? leading, Color? color, Color? bgColor}) {
          return Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: bgColor ?? Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CKMColors.border),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading, const SizedBox(width: 10)],
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: color ?? CKMColors.foreground,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                ),
              ],
            ),
          );
        }

        const toolbarH = 40.0;
        const toolbarRadius = 12.0;

        Widget searchField({double? width, bool compact = false}) {
          final h = compact ? toolbarH : 54.0;
          final r = compact ? toolbarRadius : 18.0;
          final field = Container(
            height: h,
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(r),
              border: Border.all(color: CKMColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.search,
                  size: compact ? 16 : 20,
                  color: CKMColors.muted,
                ),
                SizedBox(width: compact ? 8 : 12),
                Expanded(
                  child: TextField(
                    style: TextStyle(fontSize: compact ? 13 : 15),
                    decoration: InputDecoration(
                      hintText: 'Search patient...'.tr(),
                      hintStyle: TextStyle(
                        color: CKMColors.muted.withValues(alpha: 0.7),
                        fontSize: compact ? 13 : 15,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: compact,
                    ),
                  ),
                ),
              ],
            ),
          );
          if (width != null) {
            return SizedBox(width: width, child: field);
          }
          return field;
        }

        Widget registerButton({required bool compact}) {
          return SizedBox(
            height: toolbarH,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A1121),
                    Color(0xFF0F2744),
                    Color(0xFF0066CC),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
                borderRadius: BorderRadius.circular(toolbarRadius),
                boxShadow: CKMVisual.glowShadow(
                  CKMColors.primary,
                  intensity: 0.14,
                ),
              ),
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.doctorDashboardNewPatient,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(toolbarRadius),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 16,
                  ),
                  textStyle: TextStyle(
                    fontSize: compact ? 12 : 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                icon: Icon(LucideIcons.plus, size: compact ? 15 : 18),
                label: Text(
                  compact ? 'Register'.tr() : 'Register patient'.tr(),
                ),
              ),
            ),
          );
        }

        final narrow = c.maxWidth < 1100;
        final veryNarrow = c.maxWidth < 720;

        Widget mobileAppButton({bool compact = false}) => _headerIconButton(
              context,
              size: compact ? toolbarH : 48,
              radius: compact ? toolbarRadius : 16,
              tooltip: 'Mobile App'.tr(),
              icon: Icon(
                LucideIcons.smartphone,
                size: compact ? 17 : 20,
                color: CKMColors.primary,
              ),
              onPressed: () => DoctorWorkspaceNavigation.openMobile(context),
            );

        Widget chatButton({bool compact = false}) => _headerIconButton(
              context,
              size: compact ? toolbarH : 48,
              radius: compact ? toolbarRadius : 16,
              tooltip: 'Consultation'.tr(),
              icon: Icon(
                LucideIcons.messageSquare,
                size: compact ? 17 : 20,
                color: CKMColors.foreground,
              ),
              onPressed: () {
                Provider.of<AppState>(context, listen: false)
                    .setDoctorDashboardTab(5);
              },
            );

        final isArabic = context.locale.languageCode == 'ar';
        Widget languageButton({bool compact = false}) {
          if (compact && veryNarrow) {
            return _headerIconButton(
              context,
              size: toolbarH,
              radius: toolbarRadius,
              tooltip: isArabic ? 'العربية' : 'English',
              icon: const Icon(
                LucideIcons.languages,
                size: 17,
                color: CKMColors.primary,
              ),
              onPressed: () => AppLocaleService.setLanguage(
                context,
                scope: AppLocaleScope.doctorDashboard,
                arabic: !isArabic,
              ),
            );
          }
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => AppLocaleService.setLanguage(
                context,
                scope: AppLocaleScope.doctorDashboard,
                arabic: !isArabic,
              ),
              borderRadius: BorderRadius.circular(compact ? toolbarRadius : 16),
              child: compact
                  ? Container(
                      height: toolbarH,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(toolbarRadius),
                        border: Border.all(color: CKMColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.languages,
                            size: 15,
                            color: CKMColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isArabic ? 'AR' : 'EN',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    )
                  : pill(
                      isArabic ? 'العربية' : 'English'.tr(),
                      leading: const Icon(
                        LucideIcons.languages,
                        size: 18,
                        color: CKMColors.primary,
                      ),
                      bgColor: Colors.white,
                    ),
            ),
          );
        }

        Widget profileButton({bool compact = false}) => _headerIconButton(
              context,
              size: compact ? toolbarH : 48,
              radius: compact ? toolbarRadius : 16,
              tooltip: 'Doctor profile'.tr(),
              onPressed: () {
                Provider.of<AppState>(context, listen: false)
                    .setDoctorDashboardTab(6);
              },
              icon: CircleAvatar(
                radius: compact ? 11 : 17,
                backgroundColor: CKMColors.primarySoft,
                child: Text(
                  _doctorInitials(),
                  style: TextStyle(
                    color: CKMColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 11 : 13,
                  ),
                ),
              ),
            );

        Widget standardToolbar({required bool compact}) {
          return Row(
            children: [
              mobileAppButton(compact: compact),
              const SizedBox(width: 8),
              Expanded(child: searchField(compact: compact)),
              const SizedBox(width: 8),
              chatButton(compact: compact),
              const SizedBox(width: 8),
              languageButton(compact: compact),
              const SizedBox(width: 8),
              profileButton(compact: compact),
              const SizedBox(width: 8),
              registerButton(compact: compact),
            ],
          );
        }

        final overviewBar = Row(
          children: [
            mobileAppButton(),
            const SizedBox(width: 12),
            if (narrow)
              Expanded(child: searchField())
            else
              searchField(width: 320),
            const SizedBox(width: 16),
            pill(
              'Alerts & messages'.tr(),
              leading: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              bgColor: Colors.white,
            ),
            const SizedBox(width: 12),
            chatButton(),
            const SizedBox(width: 12),
            pill(
              "Today's date".tr(),
              leading: const Icon(
                LucideIcons.calendar,
                size: 18,
                color: CKMColors.muted,
              ),
            ),
            const SizedBox(width: 12),
            languageButton(),
            const SizedBox(width: 12),
            profileButton(),
            const Spacer(),
            registerButton(compact: false),
          ],
        );

        if (isOverview) {
          return overviewBar;
        }

        final titleWidget = Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: narrow ? 24 : 34,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
        );

        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              titleWidget,
              const SizedBox(height: 10),
              standardToolbar(compact: true),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            titleWidget,
            const SizedBox(height: 10),
            Row(
              children: [
                searchField(width: 280, compact: true),
                const SizedBox(width: 8),
                chatButton(compact: true),
                const SizedBox(width: 8),
                languageButton(compact: true),
                const SizedBox(width: 8),
                profileButton(compact: true),
                const Spacer(),
                registerButton(compact: true),
              ],
            ),
          ],
        );
      },
    );
  }

  static String _doctorInitials() {
    final parts = PatientDataHelpers.doctorName
        .replaceAll('Dr.', '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'DR';
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

Widget _headerIconButton(
  BuildContext context, {
  required Widget icon,
  required VoidCallback onPressed,
  String? tooltip,
  double size = 48,
  double radius = 16,
}) {
  return SizedBox(
    width: size,
    height: size,
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: const BorderSide(color: CKMColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: tooltip == null
            ? Center(child: icon)
            : Tooltip(
                message: tooltip,
                preferBelow: true,
                child: Center(child: icon),
              ),
      ),
    ),
  );
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return switch (index) {
      0 => const _OverviewTab(),
      1 => const _PatientsTab(),
      2 => const _AiInsightsTab(),
      3 => const _TreatmentLabTab(),
      4 => const _MonitoringTab(),
      5 => const _ConsultationTab(),
      _ => const _SettingsTab(),
    };
  }
}

class _OverviewTab extends StatefulWidget {
  const _OverviewTab();

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 420), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return ListView(
        children: const [
          _OverviewMetricsSkeleton(),
          SizedBox(height: CKMSpacing.lg),
          CkmPatientRowSkeleton(),
          CkmPatientRowSkeleton(),
          CkmPatientRowSkeleton(),
        ],
      );
    }
    return const OverviewClinicalLayout();
  }

  // Legacy overview sections (kept for reference / other tabs may reuse patterns).
  Widget _lifecycleSectionLegacy(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Patient lifecycle — CKM stages'.tr(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
          ),
          Text(
            '247 total registered'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: CKMColors.muted),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _CkmStageCard(
                title: 'STAGE 0 — AT RISK'.tr(),
                value: '63',
                subtitle: 'Metabolic risk factors only'.tr(),
                color: const Color(0xFFE8F5E9),
                fgColor: const Color(0xFF2E7D32),
              )),
              const SizedBox(width: 16),
              Expanded(child: _CkmStageCard(
                title: 'STAGE 1 — EARLY CKM'.tr(),
                value: '89',
                subtitle: 'Obesity / early metabolic'.tr(),
                color: const Color(0xFFFFF3E0),
                fgColor: const Color(0xFFE65100),
              )),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _CkmStageCard(
                title: 'STAGE 2 — MODERATE'.tr(),
                value: '61',
                subtitle: 'CKD / T2D / HTN present'.tr(),
                color: const Color(0xFFFBE9E7),
                fgColor: const Color(0xFFD84315),
              )),
              const SizedBox(width: 16),
              Expanded(child: _CkmStageCard(
                title: 'STAGE 3-4 — SEVERE'.tr(),
                value: '34',
                subtitle: 'High CV event risk'.tr(),
                color: const Color(0xFFFFEBEE),
                fgColor: const Color(0xFFC62828),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _patientListSection(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Patient records'.tr(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                    ),
                    Text(
                      'Showing all active patients'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: CKMColors.muted),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  final unstable =
                      CKMRepository.patients.where((p) => !p.isStable).length;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${CKMRepository.patients.length} ${'patients'.tr()} · $unstable ${'need review'.tr()}',
                      ),
                    ),
                  );
                },
                icon: const Icon(LucideIcons.filter, size: 16),
                label: Text('Filter results'.tr()),
              ),
            ],
          ),
          const SizedBox(height: 24),
          for (final p in CKMRepository.patients)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CkmPatientListTile(
                patient: p,
                onOpenDetail: () {
                  CKMRepository.selectPatient(p);
                  context.read<AppState>().focusDoctorDashboardPatient(
                        patientId: p.id,
                      );
                  context.read<AppState>().setDoctorDashboardTab(1);
                },
                onEdit: () {
                  CKMRepository.selectPatient(p);
                  context.read<AppState>().focusDoctorDashboardPatient(
                        patientId: p.id,
                      );
                  Navigator.pushNamed(context, AppRoutes.doctorDashboardEditPatient);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _populationRiskSection(BuildContext context) {
    return _PopulationRiskCard(patients: CKMRepository.patients);
  }

  Widget _appointmentsAgendaSection(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appointments Agenda'.tr(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                    ),
                    Text(
                      'Scheduled visits for today'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: CKMColors.muted),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  context.read<AppState>().setDoctorDashboardTab(5);
                  CkmFeedback.showInfo(context, 'Opening full appointments agenda.');
                },
                icon: const Icon(LucideIcons.calendar, size: 16),
                label: Text('View All'.tr()),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: const BorderSide(color: CKMColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Table Header
          Row(
            children: [
              Expanded(flex: 2, child: Text('Time'.tr(), style: const TextStyle(color: CKMColors.muted, fontWeight: FontWeight.bold, fontSize: 13))),
              Expanded(flex: 4, child: Text('Patient'.tr(), style: const TextStyle(color: CKMColors.muted, fontWeight: FontWeight.bold, fontSize: 13))),
              Expanded(flex: 3, child: Text('Service'.tr(), style: const TextStyle(color: CKMColors.muted, fontWeight: FontWeight.bold, fontSize: 13))),
              Expanded(flex: 3, child: Text('Status'.tr(), style: const TextStyle(color: CKMColors.muted, fontWeight: FontWeight.bold, fontSize: 13))),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: CKMColors.border),
          ),
          // Table Rows
          _agendaRow('09:00 AM'.tr(), 'Hany Abdel-Rahman'.tr(), 'Follow-up'.tr(), 'Checked In'.tr(), Colors.green),
          _agendaRow('10:30 AM'.tr(), 'Ahmed Hassan'.tr(), 'Renal Assess'.tr(), 'Pending'.tr(), Colors.orange),
          _agendaRow('11:45 AM'.tr(), 'Sara Mohamed'.tr(), 'Nutrition'.tr(), 'Pending'.tr(), Colors.orange),
          _agendaRow('02:00 PM'.tr(), 'Karim Ali'.tr(), 'Screening'.tr(), 'Confirmed'.tr(), Colors.blue),
        ],
      ),
    );
  }

  Widget _agendaRow(String time, String patient, String service, String status, Color statusColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(time, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
          Expanded(flex: 4, child: Text(patient, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14))),
          Expanded(flex: 3, child: Text(service, style: const TextStyle(color: CKMColors.muted, fontWeight: FontWeight.w700, fontSize: 13))),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.w800, fontSize: 11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priorityListSection(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'High-risk priority list'.tr(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                    ),
                    Text(
                      'Sorted by risk score'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: CKMColors.muted),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () {
                  context.read<AppState>().setDoctorDashboardTab(1);
                  CkmFeedback.showInfo(
                    context,
                    'High-risk patient ledger opened.',
                  );
                },
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: const BorderSide(color: CKMColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: Row(
                  children: [
                    Text('Open ledger'.tr(), style: const TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(width: 8),
                    const Icon(LucideIcons.arrowUpRight, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _HighRiskPatientRow(initials: 'HA', name: 'Hany Abdel-Rahman', stage: 'Stage 4', risk: 92, color: Color(0xFFC62828)),
          const _HighRiskPatientRow(initials: 'AH', name: 'Ahmed Hassan', stage: 'Stage 3', risk: 78, color: Color(0xFFC62828)),
          const _HighRiskPatientRow(initials: 'KA', name: 'Karim Ali', stage: 'Stage 2', risk: 65, color: Color(0xFFD84315)),
          const _HighRiskPatientRow(initials: 'SM', name: 'Sara Mohamed', stage: 'Stage 1', risk: 47, color: Color(0xFFE65100)),
          const _HighRiskPatientRow(initials: 'OT', name: 'Omar Tarek', stage: 'Stage 1', risk: 41, color: Color(0xFFE65100)),
        ],
      ),
    );
  }
}

class _OverviewModernDashboard extends StatefulWidget {
  const _OverviewModernDashboard({
    required this.patients,
    required this.onOpenPatient,
    required this.onEditPatient,
  });

  final List<PatientProfile> patients;
  final void Function(PatientProfile) onOpenPatient;
  final void Function(PatientProfile) onEditPatient;

  @override
  State<_OverviewModernDashboard> createState() => _OverviewModernDashboardState();
}

class _OverviewModernDashboardState extends State<_OverviewModernDashboard> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final all = widget.patients;
    final filtered = _search.trim().isEmpty
        ? all
        : all
            .where(
              (p) =>
                  p.name.toLowerCase().contains(_search.toLowerCase()) ||
                  p.id.toLowerCase().contains(_search.toLowerCase()),
            )
            .toList();
    final priority = all.where((p) => !p.isStable).toList();
    final priorityList =
        priority.isEmpty ? all.take(6).toList() : priority.take(6).toList();

    return SizedBox.expand(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _OverviewIconRail(),
          const SizedBox(width: 18),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _OverviewTopBar(
                  onSearch: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 14),
                const _OverviewSectionTitle(title: 'Months report'),
                const SizedBox(height: 10),
                _OverviewKpiRow(patients: all),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _PriorityPatientListCard(
                        patients: priorityList,
                        onOpenLedger: () {
                          context.read<AppState>().setDoctorDashboardTab(1);
                          CkmFeedback.showInfo(
                            context,
                            'High-risk patient ledger opened.',
                          );
                        },
                        onOpen: widget.onOpenPatient,
                        onEdit: widget.onEditPatient,
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 360,
                      child: Column(
                        children: [
                          _PopulationRiskCard(patients: all),
                          const SizedBox(height: 16),
                          _DoctorAgendaCard(patients: all),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _OverviewTotalPatientsChart(patients: all)),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 320,
                      child: _OverviewAgeRangeCard(patients: all),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _OverviewPatientsTable(
                  patients: filtered,
                  onOpen: widget.onOpenPatient,
                  onEdit: widget.onEditPatient,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          const SizedBox(width: 18),
          SizedBox(
            width: 332,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _OverviewRightSidebar(patients: all),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewIconRail extends StatelessWidget {
  const _OverviewIconRail();

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<AppState>().doctorDashboardTab;

    Widget icon(
      IconData i, {
      required int tabIndex,
      String? tooltip,
    }) {
      final active = tab == tabIndex;
      final fg = active ? CKMColors.primary : CKMColors.muted;
      final bg = active ? CKMColors.primarySoft : Colors.transparent;
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? CKMColors.primary.withValues(alpha: 0.22) : CKMColors.border,
          ),
        ),
        child: IconButton(
          onPressed: () => context.read<AppState>().setDoctorDashboardTab(tabIndex),
          icon: Icon(i, color: fg, size: 18),
          tooltip: tooltip ?? '',
        ),
      );
    }

    return Container(
      width: 64,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: CKMColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CKMColors.border),
            ),
            child: const Icon(LucideIcons.asterisk, color: CKMColors.primary, size: 18),
          ),
          const SizedBox(height: 18),
          icon(LucideIcons.layoutGrid, tabIndex: 0, tooltip: 'Overview'),
          icon(LucideIcons.calendarDays, tabIndex: 5, tooltip: 'Consultation'),
          icon(LucideIcons.messagesSquare, tabIndex: 5, tooltip: 'Messages'),
          icon(LucideIcons.settings, tabIndex: 6, tooltip: 'Settings'),
          const Spacer(),
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CKMColors.border),
            ),
            child: IconButton(
              onPressed: () => AuthNavigation.signOutAndGoToRole(context),
              icon: const Icon(LucideIcons.logOut, color: CKMColors.muted, size: 18),
              tooltip: 'Sign out',
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewTopBar extends StatelessWidget {
  const _OverviewTopBar({required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Good morning, Dr. Sarah!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
        SizedBox(
          width: 260,
          height: 40,
          child: TextField(
            onChanged: onSearch,
            decoration: InputDecoration(
              hintText: 'Search',
              prefixIcon: const Icon(LucideIcons.search, size: 18),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
        ),
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: CKMColors.border),
              ),
              child: const Icon(LucideIcons.bell, size: 18, color: CKMColors.muted),
            ),
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: CKMColors.destructive,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '2',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        CircleAvatar(
          radius: 20,
          backgroundColor: CKMColors.primarySoft,
          child: const Icon(LucideIcons.user, color: CKMColors.primary, size: 18),
        ),
      ],
    );
  }
}

class _OverviewSectionTitle extends StatelessWidget {
  const _OverviewSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: CKMColors.muted,
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

class _OverviewKpiRow extends StatelessWidget {
  const _OverviewKpiRow({required this.patients});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    final items = CKMRepository.dashboardMetrics;
    return LayoutBuilder(
      builder: (context, c) {
        // Keep them in a single row on typical dashboard widths by making cards compact.
        final crossAxisCount = c.maxWidth >= 960 ? 4 : 2;
        final ratio = crossAxisCount == 4 ? 3.35 : 2.8;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: ratio,
          children: [
            for (final it in items)
              ProCard(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: it.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(it.icon, size: 18, color: it.color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            it.label.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: CKMColors.muted,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            it.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OverviewTotalPatientsChart extends StatelessWidget {
  const _OverviewTotalPatientsChart({required this.patients});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    // Demo series derived from current cohort (keeps it deterministic in mock).
    final base = patients.length.clamp(1, 99) * 10;
    final seriesA = List<int>.generate(12, (i) => base + (i - 5) * 9 + (i % 3) * 7);
    final seriesB = List<int>.generate(12, (i) => base - (i - 5) * 7 + (i % 4) * 6);
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Total patients',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: CKMColors.border),
                ),
                child: Text(
                  '2026',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {
                  CkmFeedback.showSuccess(
                    context,
                    'Patient population report exported (demo).',
                  );
                },
                icon: const Icon(LucideIcons.download, size: 16),
                label: const Text('Export'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: _OverviewLineChart(
              a: seriesA.map((e) => e.toDouble()).toList(),
              b: seriesB.map((e) => e.toDouble()).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewLineChart extends StatelessWidget {
  const _OverviewLineChart({required this.a, required this.b});

  final List<double> a;
  final List<double> b;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OverviewLineChartPainter(a: a, b: b),
      child: const SizedBox.expand(),
    );
  }
}

class _OverviewLineChartPainter extends CustomPainter {
  _OverviewLineChartPainter({required this.a, required this.b});

  final List<double> a;
  final List<double> b;

  @override
  void paint(Canvas canvas, Size size) {
    if (a.length < 2 || b.length < 2) return;
    final all = [...a, ...b];
    var minV = all.reduce(math.min);
    var maxV = all.reduce(math.max);
    if (minV == maxV) {
      minV -= 1;
      maxV += 1;
    }
    final pad = (maxV - minV) * 0.12;
    minV -= pad;
    maxV += pad;
    final range = (maxV - minV).clamp(1.0, double.infinity);

    void drawSeries(List<double> s, Color c) {
      final path = Path();
      for (var i = 0; i < s.length; i++) {
        final x = size.width * (i / (s.length - 1));
        final y = size.height * (1.0 - (s[i] - minV) / range);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // light grid
    final gridPaint = Paint()
      ..color = CKMColors.border.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    drawSeries(a, CKMColors.primary);
    drawSeries(b, const Color(0xFFE11D48));
  }

  @override
  bool shouldRepaint(covariant _OverviewLineChartPainter oldDelegate) {
    return oldDelegate.a != a || oldDelegate.b != b;
  }
}

class _OverviewAgeRangeCard extends StatelessWidget {
  const _OverviewAgeRangeCard({required this.patients});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    int bin(int age) {
      if (age < 19) return 0;
      if (age < 33) return 1;
      if (age < 49) return 2;
      return 3;
    }

    final counts = [0, 0, 0, 0];
    for (final p in patients) {
      counts[bin(p.age)]++;
    }
    final total = patients.isEmpty ? 1 : patients.length;
    final seg = [
      _DashboardDonutSeg(fraction: counts[0] / total, c: const Color(0xFF93C5FD)),
      _DashboardDonutSeg(fraction: counts[1] / total, c: const Color(0xFF6EE7B7)),
      _DashboardDonutSeg(fraction: counts[2] / total, c: const Color(0xFFFCD34D)),
      _DashboardDonutSeg(fraction: counts[3] / total, c: const Color(0xFFFCA5A5)),
    ];
    final labels = const ['0–18', '19–32', '33–48', '49+'];

    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Age range',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const Spacer(),
              const Icon(LucideIcons.moreHorizontal, size: 18, color: CKMColors.muted),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  painter: _DashboardDonutRingPainter(segments: seg),
                  child: const SizedBox.expand(),
                ),
                Text(
                  '${patients.length}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              for (var i = 0; i < 4; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: seg[i].c,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      labels[i],
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: CKMColors.muted,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewPatientsTable extends StatelessWidget {
  const _OverviewPatientsTable({
    required this.patients,
    required this.onOpen,
    required this.onEdit,
  });

  final List<PatientProfile> patients;
  final void Function(PatientProfile) onOpen;
  final void Function(PatientProfile) onEdit;

  @override
  Widget build(BuildContext context) {
    final rows = [...patients]..sort((a, b) => b.twin.overallRiskScore.compareTo(a.twin.overallRiskScore));
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Patients',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const Spacer(),
              const Icon(LucideIcons.moreHorizontal, size: 18, color: CKMColors.muted),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 40,
              dataRowMinHeight: 46,
              dataRowMaxHeight: 54,
              columns: const [
                DataColumn(label: Text('#')),
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Age')),
                DataColumn(label: Text('ID')),
                DataColumn(label: Text('Stage')),
                DataColumn(label: Text('Priority')),
                DataColumn(label: Text('')),
              ],
              rows: [
                for (var i = 0; i < rows.length; i++)
                  DataRow(
                    cells: [
                      DataCell(Text('${i + 1}'.padLeft(2, '0'))),
                      DataCell(
                        InkWell(
                          onTap: () => onOpen(rows[i]),
                          child: Text(
                            rows[i].name,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      DataCell(Text('${rows[i].age}')),
                      DataCell(Text(rows[i].id)),
                      DataCell(Text(rows[i].stage)),
                      DataCell(_PriorityPill(score: rows[i].twin.overallRiskScore)),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => onEdit(rows[i]),
                              icon: const Icon(LucideIcons.pencil, size: 18),
                              tooltip: 'Edit',
                            ),
                            IconButton(
                              onPressed: () => onOpen(rows[i]),
                              icon: const Icon(LucideIcons.arrowRight, size: 18),
                              tooltip: 'Open',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final label = score >= 70 ? 'High' : (score >= 45 ? 'Medium' : 'Low');
    final color =
        score >= 70 ? CKMColors.destructive : (score >= 45 ? CKMColors.warning : CKMColors.success);
    final bg = color.withValues(alpha: 0.12);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
      ),
    );
  }
}

class _OverviewRightSidebar extends StatelessWidget {
  const _OverviewRightSidebar({required this.patients});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _OverviewCalendarCard(),
        const SizedBox(height: 14),
        _OverviewUpcomingAppointments(patients: patients),
        const SizedBox(height: 14),
        ProCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Food as Medicine',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Conference · CKM prevention',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: CKMColors.muted,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OverviewCalendarCard extends StatefulWidget {
  @override
  State<_OverviewCalendarCard> createState() => _OverviewCalendarCardState();
}

class _OverviewCalendarCardState extends State<_OverviewCalendarCard> {
  late DateTime _displayMonth = DateTime(DateTime.now().year, DateTime.now().month);

  void _shiftMonth(int delta) {
    setState(() {
      _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel =
        '${_OverviewCalendarCardState._monthName(_displayMonth.month)} ${_displayMonth.year}';
    final selectedDay = DateTime.now().month == _displayMonth.month &&
            DateTime.now().year == _displayMonth.year
        ? DateTime.now().day
        : 1;

    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                monthLabel,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(LucideIcons.chevronLeft, size: 18),
              ),
              IconButton(
                onPressed: () => _shiftMonth(1),
                icon: const Icon(LucideIcons.chevronRight, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _MiniCalendarGrid(
            month: _displayMonth.month,
            year: _displayMonth.year,
            selectedDay: selectedDay,
          ),
        ],
      ),
    );
  }

  static String _monthName(int m) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[(m - 1).clamp(0, 11)];
  }
}

class _MiniCalendarGrid extends StatelessWidget {
  const _MiniCalendarGrid({
    required this.selectedDay,
    required this.month,
    required this.year,
  });

  final int selectedDay;
  final int month;
  final int year;

  @override
  Widget build(BuildContext context) {
    final dayCount = DateTime(year, month + 1, 0).day;
    final days = List<int>.generate(dayCount, (i) => i + 1);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 7,
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      children: [
        for (final d in days)
          Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: d == selectedDay ? CKMColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: CKMColors.border),
            ),
            child: Text(
              '$d',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: d == selectedDay ? Colors.white : CKMColors.muted,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
      ],
    );
  }
}

class _OverviewUpcomingAppointments extends StatelessWidget {
  const _OverviewUpcomingAppointments({required this.patients});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    final top = [...patients]
      ..sort((a, b) => b.twin.overallRiskScore.compareTo(a.twin.overallRiskScore));
    final shown = top.take(3).toList();

    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upcoming appointments',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 10),
          for (final p in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CKMColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CKMColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: CKMColors.primarySoft,
                      child: Text(
                        p.avatar,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: CKMColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          Text(
                            '${p.stage} · ${p.twin.nextCheckup}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: CKMColors.muted),
                          ),
                        ],
                      ),
                    ),
                    _PriorityPill(score: p.twin.overallRiskScore),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DoctorAgendaCard extends StatelessWidget {
  const _DoctorAgendaCard({required this.patients});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Date agenda',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              PillBadge(
                label: 'Upcoming',
                icon: LucideIcons.calendarDays,
                color: CKMColors.primary,
                backgroundColor: CKMColors.primarySoft,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Mini calendar + upcoming list (reuse existing widgets/styles).
          _MiniCalendarGrid(
            selectedDay: DateTime.now().day,
            month: DateTime.now().month,
            year: DateTime.now().year,
          ),
          const SizedBox(height: 12),
          _OverviewUpcomingAppointments(patients: patients),
        ],
      ),
    );
  }
}

class _OverviewMetricsSkeleton extends StatelessWidget {
  const _OverviewMetricsSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.sizeOf(context).width > 1180 ? 4 : 2,
      crossAxisSpacing: CKMSpacing.md,
      mainAxisSpacing: CKMSpacing.md,
      childAspectRatio: 1.45,
      children: const [
        _MetricCardSkeleton(),
        _MetricCardSkeleton(),
        _MetricCardSkeleton(),
        _MetricCardSkeleton(),
      ],
    );
  }
}

class _MetricCardSkeleton extends StatelessWidget {
  const _MetricCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          CkmSkeletonBox(width: 32, height: 32, radius: 10),
          SizedBox(height: 18),
          CkmSkeletonBox(width: 64, height: 28, radius: 8),
          SizedBox(height: 6),
          CkmSkeletonBox(width: 100, height: 12, radius: 6),
        ],
      ),
    );
  }
}

class _PriorityPatientListCard extends StatelessWidget {
  const _PriorityPatientListCard({
    required this.patients,
    required this.onOpenLedger,
    required this.onOpen,
    required this.onEdit,
  });

  final List<PatientProfile> patients;
  final VoidCallback onOpenLedger;
  final void Function(PatientProfile) onOpen;
  final void Function(PatientProfile) onEdit;

  @override
  Widget build(BuildContext context) {
    final sorted = [...patients]
      ..sort((a, b) => b.twin.overallRiskScore.compareTo(a.twin.overallRiskScore));
    Widget body;
    if (sorted.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'No patients available.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    } else {
      body = Column(
        children: [
          for (final p in sorted)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CkmPatientListTile(
                patient: p,
                onOpenDetail: () => onOpen(p),
                onEdit: () => onEdit(p),
              ),
            ),
        ],
      );
    }

    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Priority patient list',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Sorted by risk. Tap a row for full record.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onOpenLedger,
                child: const Text('Open ledger'),
              ),
            ],
          ),
          const SizedBox(height: CKMSpacing.md),
          body,
        ],
      ),
    );
  }
}

class _ClinicalCommandCenterHeader extends StatelessWidget {
  const _ClinicalCommandCenterHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Clinical Command Center',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'One-team view: cohort vitals, AI risk triage, and next actions.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 1.3,
                    ),
              ),
            ],
          ),
        ),
        PillBadge(
          label: 'CLOUD SYNC ACTIVE',
          icon: LucideIcons.cloud,
          color: CKMColors.doctorMobileSuccessGreen,
          backgroundColor: CKMColors.success.withValues(alpha: 0.10),
        ),
      ],
    );
  }
}

class _DashboardKpiRow extends StatelessWidget {
  const _DashboardKpiRow({required this.patients});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    final n = patients.length;
    final highFlags =
        patients.where((e) => !e.isStable || e.twin.overallRiskScore >= 60).length;
    final aiVal = n > 0 ? n * 10 + 18 : 0;
    final labVal = (patients.where((e) => !e.isStable).length * 2 + 2).clamp(1, 99);

    final items = [
      (
        title: 'ACTIVE COHORT',
        value: '$n',
        sub: '+12 this week',
        icon: LucideIcons.users,
        iconBg: const Color(0xFFDBEAFE),
        iconFg: const Color(0xFF1E6FD9),
      ),
      (
        title: 'HIGH-RISK FLAGS',
        value: highFlags.toString().padLeft(2, '0'),
        sub: 'Needs follow-up',
        icon: LucideIcons.flag,
        iconBg: const Color(0xFFFFEDD5),
        iconFg: const Color(0xFFEA580C),
      ),
      (
        title: 'AI ANALYSES',
        value: '$aiVal',
        sub: '99% model uptime',
        icon: LucideIcons.brain,
        iconBg: const Color(0xFFF3E8FF),
        iconFg: const Color(0xFF7C3AED),
      ),
      (
        title: 'TREATMENT LABS',
        value: '$labVal',
        sub: 'Simulations active',
        icon: LucideIcons.flaskConical,
        iconBg: const Color(0xFFDBEAFE),
        iconFg: const Color(0xFF0288D1),
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final canRow = c.maxWidth >= 1020;
        if (canRow) {
          return SizedBox(
            height: 108,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  Expanded(
                    child: _KpiCard(
                      title: items[i].title,
                      value: items[i].value,
                      subtitle: items[i].sub,
                      icon: items[i].icon,
                      iconBg: items[i].iconBg,
                      iconFg: items[i].iconFg,
                    ),
                  ),
                  if (i != items.length - 1) const SizedBox(width: 18),
                ],
              ],
            ),
          );
        }
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 2.85,
          children: [
            for (final it in items)
              _KpiCard(
                title: it.title,
                value: it.value,
                subtitle: it.sub,
                icon: it.icon,
                iconBg: it.iconBg,
                iconFg: it.iconFg,
              ),
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconFg,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconFg;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconFg, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CKMColors.muted,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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

class _PopulationRiskCard extends StatelessWidget {
  const _PopulationRiskCard({required this.patients});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    // Demo values to match image precisely as it's a dashboard overview mockup
    const unstablePct = 75;
    const cardiacVal = 84;
    const renalVal = 62;
    const metabolicVal = 45;

    return ProCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.activity, size: 20, color: CKMColors.destructive),
              const SizedBox(width: 10),
              Text(
                'Population risk',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              // Left: Donut
              SizedBox(
                width: 140,
                height: 140,
                child: CustomPaint(
                  painter: _DashboardDonutRingPainter(
                    segments: [
                      _DashboardDonutSeg(fraction: 0.75, c: CKMColors.destructive),
                      _DashboardDonutSeg(fraction: 0.15, c: CKMColors.warning),
                      _DashboardDonutSeg(fraction: 0.10, c: CKMColors.success),
                    ],
                    thickness: 30,
                  ),
                ),
              ),
              const SizedBox(width: 40),
              // Right: Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$unstablePct%',
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: CKMColors.destructive,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'UNSTABLE',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _RiskBar(label: 'Cardiac', value: cardiacVal, color: CKMColors.destructive),
                    const SizedBox(height: 12),
                    _RiskBar(label: 'Renal', value: renalVal, color: CKMColors.warning),
                    const SizedBox(height: 12),
                    _RiskBar(label: 'Metabolic', value: metabolicVal, color: CKMColors.success),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RiskBar extends StatelessWidget {
  const _RiskBar({required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            Text(
              '$value%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 8,
            backgroundColor: const Color(0xFFE5E7EB),
            color: color,
          ),
        ),
      ],
    );
  }
}

class _RiskLine extends StatelessWidget {
  const _RiskLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: CKMColors.muted,
                ),
          ),
        ),
        Text(
          '$value%',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: color,
              ),
        ),
      ],
    );
  }
}

class _PatientsTab extends StatefulWidget {
  const _PatientsTab();

  @override
  State<_PatientsTab> createState() => _PatientsTabState();
}

class _PatientsTabState extends State<_PatientsTab> {
  String? _selectedPatientId;
  bool _highRiskOnly = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final focusId = context.watch<AppState>().doctorDashboardFocusPatientId;
    if (focusId != _selectedPatientId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedPatientId = focusId);
      });
    }
  }

  PatientProfile? get _selectedPatient {
    if (_selectedPatientId == null) return null;
    for (final p in CKMRepository.patients) {
      if (p.id == _selectedPatientId) return p;
    }
    return null;
  }

  void _openPatient(PatientProfile patient) {
    CKMRepository.selectPatient(patient);
    final app = context.read<AppState>();
    app.focusDoctorDashboardPatient(patientId: patient.id);
    app.setDoctorDashboardTab(4);
  }

  Widget _patientTile(PatientProfile patient, {bool compact = false}) {
    final selected = _selectedPatientId == patient.id;
    return Material(
      color: selected ? CKMColors.primarySoft.withValues(alpha: 0.55) : null,
      borderRadius: BorderRadius.circular(CKMRadius.lg),
      child: CkmPatientListTile(
        patient: patient,
        compact: compact,
        onOpenDetail: () => _openPatient(patient),
        onEdit: () {
          CKMRepository.selectPatient(patient);
          context.read<AppState>().focusDoctorDashboardPatient(
                patientId: patient.id,
              );
          Navigator.pushNamed(context, AppRoutes.doctorDashboardEditPatient);
        },
      ),
    );
  }

  Widget _listPanel({required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProCard(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Patient records'.tr(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                    ),
                    Text(
                      'Showing all active patients'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: CKMColors.muted,
                          ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() => _highRiskOnly = !_highRiskOnly);
                  CkmFeedback.showInfo(
                    context,
                    _highRiskOnly
                        ? 'Showing high-risk patients only.'
                        : 'Showing all active patients.',
                  );
                },
                icon: Icon(
                  _highRiskOnly ? LucideIcons.filterX : LucideIcons.filter,
                  size: 16,
                ),
                label: Text('Filter results'.tr()),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: _highRiskOnly
                        ? CKMColors.primary
                        : CKMColors.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: [
              for (final patient in CKMRepository.patients.where(
                (p) => !_highRiskOnly || !p.isStable,
              ))
                Padding(
                  padding: const EdgeInsets.only(bottom: CKMSpacing.md),
                  child: _patientTile(patient, compact: compact),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppState>().patientRegistryVersion;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1100;
        return _listPanel(compact: wide);
      },
    );
  }
}

class _AiInsightsTab extends StatelessWidget {
  const _AiInsightsTab();

  @override
  Widget build(BuildContext context) {
    return const _DashboardAiInsightsSingleScreen();
  }
}

class _DashboardAiInsightsSingleScreen extends StatefulWidget {
  const _DashboardAiInsightsSingleScreen();

  @override
  State<_DashboardAiInsightsSingleScreen> createState() =>
      _DashboardAiInsightsSingleScreenState();
}

class _DashboardAiInsightsSingleScreenState
    extends State<_DashboardAiInsightsSingleScreen> {
  late PatientProfile _patient = CKMRepository.selectedPatient;

  @override
  void initState() {
    super.initState();
    _patient = CKMRepository.selectedPatient;
  }

  void _select(PatientProfile p) {
    if (p.id == _patient.id) return;
    setState(() => _patient = p);
    CKMRepository.selectPatient(p);
    context.read<AppState>().focusDoctorDashboardPatient(
          patientId: p.id,
          openWhatIf: false,
        );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.watch<AppState>();
    final focusId = app.doctorDashboardFocusPatientId;
    if (focusId == null) return;
    final match = CKMRepository.patients
        .where((p) => p.id == focusId)
        .cast<PatientProfile?>()
        .firstWhere((p) => p != null, orElse: () => null);
    if (match == null) return;
    if (match.id != _patient.id) {
      setState(() => _patient = match);
      CKMRepository.selectPatient(match);
    }
  }

  @override
  Widget build(BuildContext context) {
    const pal = _AiDashPalette();
    final p = _patient;
    final t = p.twin;
    final riskPct = t.overallRiskScore.clamp(0, 100);
    final lines = AppConfig.enableAiSimulation
        ? explainabilityLinesFor(p)
        : <String>['AI simulation is off for this build (feature flag).'.tr()];

    Widget patientHeader() {
      final unstable = !p.isStable;
      final statusFg = unstable ? pal.danger : pal.success;
      return _AiDashCard(
        bg: Colors.white,
        border: pal.keyBoxBorder,
        child: LayoutBuilder(
          builder: (context, c) {
            final narrow = c.maxWidth < 980;
            final dropdown = Container(
              constraints: BoxConstraints(
                minWidth: 220,
                maxWidth: narrow ? double.infinity : 360,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: CKMColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: CKMColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<PatientProfile>(
                  value: p,
                  isExpanded: true,
                  icon: const Icon(LucideIcons.chevronDown, size: 18),
                  items: [
                    for (final o in CKMRepository.patients)
                      DropdownMenuItem(
                        value: o,
                        child: Text(
                          o.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (x) {
                    if (x == null) return;
                    _select(x);
                  },
                ),
              ),
            );

            final pills = Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _AiMiniPill(
                  label: '${'Risk:'.tr()} $riskPct/100',
                  bg: pal.confPillBg,
                  fg: pal.confPillFg,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                    border:
                        Border.all(color: statusFg.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    unstable ? 'UNSTABLE'.tr() : 'STABLE'.tr(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: statusFg,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                  ),
                ),
                _AiMiniPill(
                  label: AppConfig.enableAiSimulation ? 'AI Powered'.tr() : 'Demo'.tr(),
                  bg: pal.badgeBg,
                  fg: pal.badgeFg,
                ),
              ],
            );

            final left = Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: pal.iconBlueBg,
                  child: Text(
                    p.avatar,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: pal.iconBlueFg,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI & CKM INSIGHTS'.tr(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w900,
                              color: pal.mutedText,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${p.id} · ${p.stage} · BP ${p.bp} · HbA1c ${p.hba1c}% · eGFR ${p.egfr}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: pal.mutedText),
                      ),
                      const SizedBox(height: 10),
                      pills,
                    ],
                  ),
                ),
              ],
            );

            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  left,
                  const SizedBox(height: 12),
                  dropdown,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: left),
                const SizedBox(width: 14),
                dropdown,
              ],
            );
          },
        ),
      );
    }

    Widget diagnosisCard() {
      return _AiDashCard(
        bg: pal.diagnosisBg,
        border: pal.diagnosisBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _AiIconCircle(
                  icon: LucideIcons.sparkles,
                  bg: pal.iconBlueBg,
                  fg: pal.iconBlueFg,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AI Diagnosis'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
                _AiMiniPill(
                  label: '98% Confidence'.tr(),
                  bg: pal.confPillBg,
                  fg: pal.confPillFg,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${'CKM Syndrome'.tr()} ${p.stage.replaceAll('Stage ', '')} — '
              ' — Cardiovascular–Kidney–Metabolic overlap with high interdependence between Type 2 Diabetes, Hypertension, and early CKD progression.'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.35,
                    color: pal.bodyText,
                  ),
            ),
            const SizedBox(height: 14),
            _AiDashCard(
              bg: pal.complicationsBg,
              border: pal.complicationsBorder,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AiSectionTitle(
                    icon: LucideIcons.alertTriangle,
                    iconColor: pal.danger,
                    title: 'PREDICTED COMPLICATIONS'.tr(),
                    titleColor: pal.danger,
                  ),
                  const SizedBox(height: 12),
                  _AiComplicationTile(
                    icon: LucideIcons.heart,
                    iconColor: pal.danger,
                    title: 'Heart'.tr(),
                    body:
                        'High probability of heart failure within 18 months — highly interdependent with kidney function and metabolic health.'.tr(),
                  ),
                  _AiComplicationTile(
                    icon: LucideIcons.activity,
                    iconColor: pal.danger,
                    title: 'Kidneys'.tr(),
                    body:
                        'CKD likely to progress to Stage 4 within 12 months — driven by cardiovascular strain and metabolic overlap.'.tr(),
                  ),
                  _AiComplicationTile(
                    icon: LucideIcons.leaf,
                    iconColor: pal.success,
                    title: 'Metabolic'.tr(),
                    body:
                        'Metabolic syndrome with poor glycemic control — acting as a catalyst for rapid CKD and CVD progression.'.tr(),
                  ),
                ],
              ),
            ),
            if (lines.isNotEmpty) ...[
              const SizedBox(height: 14),
              _AiWhyBox(lines: lines),
            ],
          ],
        ),
      );
    }

    Widget riskCard() {
      final level =
          riskPct >= 60 ? 'High'.tr() : (riskPct >= 40 ? 'Moderate'.tr() : 'Low'.tr());
      return _AiDashCard(
        bg: pal.riskBg,
        border: pal.riskBorder,
        child: Row(
          children: [
            _AiRingScore(score: riskPct, color: pal.danger),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AiSectionTitle(
                    icon: LucideIcons.alertTriangle,
                    iconColor: pal.danger,
                    title: 'Risk Assessment'.tr(),
                    titleColor: pal.titleText,
                  ),
                  const SizedBox(height: 8),
                  _AiKeyValue(
                    k: 'Risk Level:'.tr(),
                    v: '$level ($riskPct/100)',
                    vColor: pal.danger,
                  ),
                  const SizedBox(height: 4),
                  _AiKeyValue(k: '5yr CVD probability:'.tr(), v: '${t.riskCardio}%'),
                  const SizedBox(height: 4),
                  _AiKeyValue(k: 'CKD progression:'.tr(), v: '${t.riskKidney}%'),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget projectionsCard() {
      return _AiDashCard(
        bg: pal.projBg,
        border: pal.projBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _AiIconCircle(
                  icon: LucideIcons.eye,
                  bg: pal.iconAmberBg,
                  fg: pal.iconAmberFg,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AI Long-term Projections'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
                Text(
                  '2 YEAR OUTLOOK'.tr(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: pal.projAccent,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _AiMetricBarRow(
              label: 'Glycemic Instability'.tr(),
              valuePct: 74,
              delta: '+12%',
              color: pal.projAccent,
              deltaColor: pal.danger,
            ),
            const SizedBox(height: 12),
            _AiMetricBarRow(
              label: 'Cardiac Stress Index'.tr(),
              valuePct: 34,
              delta: '+5%',
              color: pal.projAccent,
              deltaColor: pal.danger,
            ),
            const SizedBox(height: 12),
            _AiMetricBarRow(
              label: 'Renal Decline Risk'.tr(),
              valuePct: 42,
              delta: '+8%',
              color: pal.projAccent,
              deltaColor: pal.projAccent,
            ),
          ],
        ),
      );
    }

    Widget correlationCard() {
      return _AiDashCard(
        bg: pal.corrBg,
        border: pal.corrBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _AiIconCircle(
                  icon: LucideIcons.barChart3,
                  bg: pal.iconBlueBg,
                  fg: pal.iconBlueFg,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'CKM Disease Correlation'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _AiMetricBarRow(
              label: 'Diabetes <> CKD'.tr(),
              valuePct: 87,
              delta: '87%',
              color: pal.corrAccent,
              deltaColor: pal.titleText,
              showDeltaAsPct: true,
            ),
            const SizedBox(height: 12),
            _AiMetricBarRow(
              label: 'Hypertension <> CVD'.tr(),
              valuePct: 76,
              delta: '76%',
              color: pal.corrAccent,
              deltaColor: pal.titleText,
              showDeltaAsPct: true,
            ),
            const SizedBox(height: 12),
            _AiMetricBarRow(
              label: 'Metabolic <> CKD'.tr(),
              valuePct: 64,
              delta: '64%',
              color: pal.corrAccent,
              deltaColor: pal.titleText,
              showDeltaAsPct: true,
            ),
          ],
        ),
      );
    }

    Widget ctas() {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                context.read<AppState>().focusDoctorDashboardPatient(
                      patientId: p.id,
                      openWhatIf: false,
                      tab: 3,
                    );
              },
              icon: const Icon(LucideIcons.pill, size: 16),
              label: Text('Open Treatment Lab'.tr()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () {
                context.read<AppState>().focusDoctorDashboardPatient(
                      patientId: p.id,
                      openWhatIf: true,
                      tab: 3,
                    );
              },
              icon: const Icon(LucideIcons.flaskConical, size: 16),
              style: FilledButton.styleFrom(
                backgroundColor: pal.ctaBg,
                foregroundColor: Colors.white,
              ),
              label: Text('What-if now'.tr()),
            ),
          ),
        ],
      );
    }

    return ListView(
      children: [
        patientHeader(),
        const SizedBox(height: CKMSpacing.lg),
        if (!AppConfig.enableAiSimulation)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProCard(
              color: CKMColors.warningSoft,
              borderColor: CKMColors.warning.withValues(alpha: 0.28),
              child: Text(
                'AI features are disabled (ENABLE_AI=false). Explanations below are static / demo only.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
        diagnosisCard(),
        const SizedBox(height: CKMSpacing.lg),
        riskCard(),
        const SizedBox(height: CKMSpacing.lg),
        projectionsCard(),
        const SizedBox(height: CKMSpacing.lg),
        correlationCard(),
        const SizedBox(height: CKMSpacing.lg),
        ctas(),
        const SizedBox(height: CKMSpacing.lg),
      ],
    );
  }
}

class _TreatmentLabTab extends StatelessWidget {
  const _TreatmentLabTab();

  @override
  Widget build(BuildContext context) {
    return const _DashboardTreatmentLab();
  }
}

class _DashboardTreatmentLab extends StatefulWidget {
  const _DashboardTreatmentLab();

  @override
  State<_DashboardTreatmentLab> createState() => _DashboardTreatmentLabState();
}

class _DashboardTreatmentLabState extends State<_DashboardTreatmentLab> {
  late PatientProfile _patient = CKMRepository.selectedPatient;
  final _whatIfInput = TextEditingController(
    text: 'Empagliflozin 25mg + Losartan 100mg',
  );

  @override
  void initState() {
    super.initState();
    _patient = CKMRepository.selectedPatient;
  }

  @override
  void dispose() {
    _whatIfInput.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.watch<AppState>();
    final focusId = app.doctorDashboardFocusPatientId;
    if (focusId == null) return;
    final match = CKMRepository.patients
        .where((p) => p.id == focusId)
        .cast<PatientProfile?>()
        .firstWhere((p) => p != null, orElse: () => null);
    if (match == null) return;
    if (match.id != _patient.id) {
      setState(() {
        _patient = match;
      });
      CKMRepository.selectPatient(match);
    }
  }

  void _select(PatientProfile p) {
    setState(() => _patient = p);
    CKMRepository.selectPatient(p);
    context.read<AppState>().focusDoctorDashboardPatient(
          patientId: p.id,
          openWhatIf: false,
        );
  }

  void _acceptTreatment() {
    // Handled by [DashboardWhatIfSection] via repository hook.
  }

  void _rejectTreatment() {
    // Handled by [DashboardWhatIfSection] via repository hook.
  }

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
    if (n.contains('metformin')) return 'Glycemic control'.tr();
    if (n.contains('losartan') || n.contains('artan')) {
      return 'BP & Kidney protection'.tr();
    }
    if (n.contains('atorvastatin') || n.contains('statin')) {
      return 'Cholesterol management'.tr();
    }
    if (n.contains('empagliflozin') || n.contains('dapagliflozin')) {
      return 'Cardiorenal benefit'.tr();
    }
    return 'CKM risk reduction'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final wide = screenW >= 1120;

    final header = ProCard(
      child: LayoutBuilder(
        builder: (context, c) {
          final narrow = c.maxWidth < 980;
          final dropdown = Container(
            constraints: BoxConstraints(
              minWidth: 220,
              maxWidth: narrow ? double.infinity : 360,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: CKMColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CKMColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<PatientProfile>(
                value: _patient,
                isExpanded: true,
                icon: const Icon(LucideIcons.chevronDown, size: 18),
                items: [
                  for (final p in CKMRepository.patients)
                    DropdownMenuItem(
                      value: p,
                      child: Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (p) {
                  if (p == null) return;
                  _select(p);
                },
              ),
            ),
          );

          final left = Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: CKMColors.primarySoft,
                child: Text(
                  _patient.avatar,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TREATMENT SUGGESTIONS & WHAT-IF'.tr(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w900,
                            color: CKMColors.muted,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _patient.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_patient.id} · ${_patient.stage} · BP ${_patient.bp} · HbA1c ${_patient.hba1c}%',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: CKMColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                left,
                const SizedBox(height: 12),
                dropdown,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: left),
              const SizedBox(width: 14),
              dropdown,
            ],
          );
        },
      ),
    );

    final list = _TreatmentPatientGrid(
      selectedId: _patient.id,
      patients: CKMRepository.patients,
      onOpenPlan: (p) => _select(p),
      onOpenWhatIf: (p) {
        _select(p);
      },
    );

    final meds = _patient.twin.medications;

    if (!wide) {
      return ListView(
        children: [
          header,
          const SizedBox(height: 12),
          list,
          const SizedBox(height: 14),
          _DashTreatmentPlanPanel(
            patient: _patient,
            meds: meds,
            confidencePctFor: _confidencePctFor,
            predictingFor: _predictingFor,
          ),
          const SizedBox(height: 14),
          DashboardWhatIfSection(
            patient: _patient,
            treatmentController: _whatIfInput,
          ),
        ],
      );
    }

    final leftWidth = screenW >= 1440 ? 460.0 : 420.0;
    return ListView(
      children: [
        header,
        const SizedBox(height: CKMSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: leftWidth, child: list),
            const SizedBox(width: CKMSpacing.lg),
            Expanded(
              child: Column(
                children: [
                  _DashTreatmentPlanPanel(
                    patient: _patient,
                    meds: meds,
                    confidencePctFor: _confidencePctFor,
                    predictingFor: _predictingFor,
                  ),
                  const SizedBox(height: 14),
                  DashboardWhatIfSection(
                    patient: _patient,
                    treatmentController: _whatIfInput,
                    compact: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashTreatmentPlanPanel extends StatelessWidget {
  const _DashTreatmentPlanPanel({
    required this.patient,
    required this.meds,
    required this.confidencePctFor,
    required this.predictingFor,
  });

  final PatientProfile patient;
  final List<PatientMedRow> meds;
  final int Function(String name, bool done) confidencePctFor;
  final String Function(String name) predictingFor;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SoftIcon(icon: LucideIcons.pill, color: CKMColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Treatment Plan'.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Suggested Medications'.tr(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 10),
          if (meds.isEmpty)
            _DashMedCard(
              name: '—',
              doseAndSchedule: 'No medications in mock twin'.tr(),
              confidencePct: 0,
              predicting: 'Add in intake or API'.tr(),
            )
          else
            for (final med in meds)
              _DashMedCard(
                name: med.name,
                doseAndSchedule: '${med.dose} ${med.schedule}',
                confidencePct: confidencePctFor(med.name, med.done),
                predicting: predictingFor(med.name),
              ),
          const SizedBox(height: 10),
          Text(
            'Lifestyle Recommendations'.tr(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 10),
          if (patient.twin.lifestyleTips.isEmpty)
            Text(
              'No lifestyle tips in mock data.'.tr(),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: CKMColors.muted),
            )
          else
            for (final tip in patient.twin.lifestyleTips)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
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

class _DashMedCard extends StatelessWidget {
  const _DashMedCard({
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
              decoration: const BoxDecoration(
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
                          '${'Predicting:'.tr()} $predicting',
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

class _DashWhatIfPanel extends StatelessWidget {
  const _DashWhatIfPanel({
    required this.patient,
    required this.controller,
    required this.hasRun,
    required this.onRun,
    required this.onTryAgain,
    required this.onAccept,
    required this.onReject,
  });

  final PatientProfile patient;
  final TextEditingController controller;
  final bool hasRun;
  final VoidCallback onRun;
  final VoidCallback onTryAgain;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final p = patient;
    final t = p.twin;
    final bpAfter = _dashWhatIfSimulatedBp(p.bp);
    final egfrAfter = (p.egfr + 6).clamp(15, 120);
    final hba1cAfter = (p.hba1c - 0.9).clamp(4.0, 20.0);
    final cvdBefore = t.riskCardio;
    final cvdAfter = (cvdBefore * 0.65).round().clamp(5, 99);

    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SoftIcon(
                icon: LucideIcons.flaskConical,
                color: CKMColors.secondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'What-If Simulation'.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              PillBadge(
                label: 'Test Treatment'.tr(),
                color: CKMColors.secondary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ProCard(
            color: const Color(0xFFEFF6FF),
            borderColor: CKMColors.primary.withValues(alpha: 0.20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Treatment input'.tr(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller,
                  maxLines: 2,
                  decoration: InputDecoration(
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
                    onPressed: onRun,
                    style: FilledButton.styleFrom(
                      backgroundColor: CKMColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(LucideIcons.sparkles, size: 18),
                    label: Text(
                      'Run Simulation'.tr(),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!hasRun)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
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
                    decoration: const BoxDecoration(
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
                    'Awaiting Simulation'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Adjust your hypothetical treatment above\nand hit Run Simulation.'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: CKMColors.muted,
                        ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                ProCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Simulation Results'.tr(),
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
                              'Positive Outcome'.tr(),
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: CKMColors.success,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _DashSimMetric(
                        label: 'Blood Pressure'.tr(),
                        before: p.bp,
                        after: bpAfter,
                        delta: _dashSignedPctDelta(
                          _dashBpMean(p.bp),
                          _dashBpMean(bpAfter),
                        ),
                      ),
                      _DashSimMetric(
                        label: 'eGFR (Kidney)'.tr(),
                        before: '${p.egfr}',
                        after: '$egfrAfter mL/min',
                        delta: _dashSignedPctDelta(p.egfr, egfrAfter),
                      ),
                      _DashSimMetric(
                        label: 'HbA1c'.tr(),
                        before: '${p.hba1c.toStringAsFixed(1)}%',
                        after: '${hba1cAfter.toStringAsFixed(1)}%',
                        delta: _dashSignedPctDelta(p.hba1c, hba1cAfter),
                      ),
                      _DashSimMetric(
                        label: '10-Year CVD Risk'.tr(),
                        before: '$cvdBefore%',
                        after: '$cvdAfter%',
                        delta: _dashSignedPctDelta(cvdBefore, cvdAfter),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: onAccept,
                    style: FilledButton.styleFrom(
                      backgroundColor: CKMColors.success,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(LucideIcons.check, size: 18),
                    label: Text(
                      'Accept Treatment'.tr(),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onReject,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CKMColors.destructive,
                          side: BorderSide(
                            color: CKMColors.destructive.withValues(alpha: 0.65),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(LucideIcons.x, size: 16),
                        label: Text('Reject'.tr()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onTryAgain,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(LucideIcons.refreshCcw, size: 16),
                        label: Text('Try Again'.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DashSimMetric extends StatelessWidget {
  const _DashSimMetric({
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: CKMColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              delta,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CKMColors.success,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

String _dashWhatIfSimulatedBp(String bp) {
  final parts = bp.split('/');
  if (parts.length != 2) return bp;
  final sys0 = int.tryParse(parts[0].trim());
  final dia0 = int.tryParse(parts[1].trim());
  if (sys0 == null || dia0 == null) return bp;
  final sys = (sys0 - 12).clamp(90, 200);
  final dia = (dia0 - 6).clamp(55, 120);
  return '$sys/$dia';
}

double _dashBpMean(String bp) {
  final parts = bp.split('/');
  if (parts.length != 2) return 0;
  final a = int.tryParse(parts[0].trim());
  final b = int.tryParse(parts[1].trim());
  if (a == null || b == null) return 0;
  return (a + b) / 2;
}

String _dashSignedPctDelta(num before, num after) {
  if (before == 0) return '0%';
  final raw = ((after - before) / before * 100).round();
  return '${raw >= 0 ? '+' : ''}$raw%';
}

class _TreatmentPatientGrid extends StatelessWidget {
  const _TreatmentPatientGrid({
    required this.selectedId,
    required this.patients,
    required this.onOpenPlan,
    required this.onOpenWhatIf,
  });

  final String selectedId;
  final List<PatientProfile> patients;
  final ValueChanged<PatientProfile> onOpenPlan;
  final ValueChanged<PatientProfile> onOpenWhatIf;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Patients'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const Spacer(),
              Text(
                '${patients.length}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: CKMColors.muted,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in patients)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TreatmentPatientCard(
                patient: p,
                selected: p.id == selectedId,
                onOpenPlan: () => onOpenPlan(p),
                onOpenWhatIf: () => onOpenWhatIf(p),
              ),
            ),
        ],
      ),
    );
  }
}

class _TreatmentPatientCard extends StatelessWidget {
  const _TreatmentPatientCard({
    required this.patient,
    required this.selected,
    required this.onOpenPlan,
    required this.onOpenWhatIf,
  });

  final PatientProfile patient;
  final bool selected;
  final VoidCallback onOpenPlan;
  final VoidCallback onOpenWhatIf;

  @override
  Widget build(BuildContext context) {
    final meds = patient.twin.medications;
    final border = selected
        ? CKMColors.primary.withValues(alpha: 0.55)
        : CKMColors.border;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: CKMColors.primarySoft,
                child: Text(
                  patient.avatar,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${patient.stage} · ${patient.id}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: CKMColors.muted),
                    ),
                  ],
                ),
              ),
              PillBadge(
                label: patient.isStable ? 'Stable'.tr() : 'Review'.tr(),
                color: patient.isStable ? CKMColors.success : CKMColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Medications'.tr(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: CKMColors.muted,
                  letterSpacing: 0.6,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final med in meds.take(6))
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: med.done
                        ? CKMColors.success.withValues(alpha: 0.10)
                        : CKMColors.warning.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: (med.done ? CKMColors.success : CKMColors.warning)
                          .withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    '${med.name} ${med.dose}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color:
                              med.done ? CKMColors.success : CKMColors.warning,
                        ),
                  ),
                ),
              if (meds.length > 6)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: CKMColors.background,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: CKMColors.border),
                  ),
                  child: Text(
                    '+${meds.length - 6} ${'more'.tr()}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: CKMColors.muted,
                        ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpenPlan,
                  icon: const Icon(LucideIcons.pill, size: 16),
                  label: Text('View plan'.tr()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onOpenWhatIf,
                  icon: const Icon(LucideIcons.flaskConical, size: 16),
                  style: FilledButton.styleFrom(
                    backgroundColor: CKMColors.secondary,
                    foregroundColor: Colors.white,
                  ),
                  label: Text('What if'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonitoringTab extends StatelessWidget {
  const _MonitoringTab();

  @override
  Widget build(BuildContext context) {
    return const _DashboardLiveMonitoring();
  }
}

class _DashboardLiveMonitoring extends StatefulWidget {
  const _DashboardLiveMonitoring();

  @override
  State<_DashboardLiveMonitoring> createState() =>
      _DashboardLiveMonitoringState();
}

class _DashboardLiveMonitoringState extends State<_DashboardLiveMonitoring> {
  late PatientProfile _patient = CKMRepository.selectedPatient;
  /// 0 Glucose, 1 Blood pressure, 2 Heart rate, 3 SpO₂
  int _metricChartIndex = 0;

  @override
  void initState() {
    super.initState();
    _patient = CKMRepository.selectedPatient;
  }

  void _select(PatientProfile p) {
    setState(() => _patient = p);
    CKMRepository.selectPatient(p);
    context.read<AppState>().focusDoctorDashboardPatient(patientId: p.id);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final focusId = context.watch<AppState>().doctorDashboardFocusPatientId;
    if (focusId == null) return;
    for (final p in CKMRepository.patients) {
      if (p.id == focusId && p.id != _patient.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _patient = p);
        });
        break;
      }
    }
  }

  Widget _twinPanel() {
    return LiveMonitoringTwinPanel(
      key: ValueKey('${_patient.id}-${_patient.twin.gender}'),
      patient: _patient,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1020;

    final header = _LiveMonitoringPatientHeader(
      patient: _patient,
      allPatients: CKMRepository.patients,
      onSelect: _select,
    );

    final info = _MonitorPatientInfoCard(patient: _patient);
    final ckmFocus = _MonitorCkmFocusCard(patient: _patient);
    final vitals = _MonitorVitalsGrid(patient: _patient);
    final trend = _MonitorTrendCard(
      patient: _patient,
      metricIndex: _metricChartIndex,
      onSelect: (i) => setState(() => _metricChartIndex = i),
    );
    final labs = _MonitorKeyLabsCard(patient: _patient);
    final ai = _MonitorAiSummaryCard(patient: _patient);
    final risk = _MonitorRiskOutlookCard(patient: _patient);
    final upcoming = _MonitorUpcomingCard(patient: _patient);
    final twin = _twinPanel();

    if (!wide) {
      return ListView(
        children: [
          header,
          const SizedBox(height: 16),
          info,
          const SizedBox(height: 12),
          ckmFocus,
          const SizedBox(height: 12),
          vitals,
          const SizedBox(height: 14),
          trend,
          const SizedBox(height: 12),
          labs,
          const SizedBox(height: 12),
          ai,
          const SizedBox(height: 12),
          risk,
          const SizedBox(height: 12),
          upcoming,
          const SizedBox(height: 16),
          twin,
        ],
      );
    }

    return ListView(
      children: [
        header,
        const SizedBox(height: CKMSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  info,
                  const SizedBox(height: 12),
                  ckmFocus,
                  const SizedBox(height: 12),
                  vitals,
                  const SizedBox(height: 14),
                  trend,
                ],
              ),
            ),
            const SizedBox(width: CKMSpacing.lg),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  labs,
                  const SizedBox(height: 12),
                  ai,
                  const SizedBox(height: 12),
                  risk,
                  const SizedBox(height: 12),
                  upcoming,
                  const SizedBox(height: 16),
                  twin,
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LiveMonitoringPatientHeader extends StatelessWidget {
  const _LiveMonitoringPatientHeader({
    required this.patient,
    required this.allPatients,
    required this.onSelect,
  });

  final PatientProfile patient;
  final List<PatientProfile> allPatients;
  final ValueChanged<PatientProfile> onSelect;

  @override
  Widget build(BuildContext context) {
    final unstable = !patient.isStable;
    final courseFg = unstable ? CKMColors.destructive : CKMColors.success;
    final risk = patient.twin.overallRiskScore.clamp(0, 100);

    return ProCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
      child: LayoutBuilder(
        builder: (context, c) {
          final narrow = c.maxWidth < 720;

          final patientPicker = PopupMenuButton<PatientProfile>(
            tooltip: 'Switch patient'.tr(),
            offset: const Offset(0, 40),
            onSelected: onSelect,
            itemBuilder: (ctx) => [
              for (final p in allPatients)
                PopupMenuItem(
                  value: p,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight:
                                p.id == patient.id ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (p.id == patient.id)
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: CKMColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: CKMColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      patient.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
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
          );

          final chips = Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              PillBadge(
                label: 'Sensors: 4/4 active'.tr(),
                icon: LucideIcons.wifi,
                color: CKMColors.success,
                backgroundColor: CKMColors.success.withValues(alpha: 0.10),
              ),
              PillBadge(
                label: unstable ? 'UNSTABLE'.tr() : 'STABLE'.tr(),
                color: courseFg,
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
          );

          final identity = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: CKMColors.primarySoft,
                child: Text(
                  patient.avatar,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: CKMColors.primary,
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
                    if (narrow) patientPicker else ...[
                      Text(
                        patient.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '${patient.id} · ${patient.stage} · ${'Last sync'.tr()}: ${patient.lastSync}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: CKMColors.muted,
                          ),
                    ),
                    const SizedBox(height: 10),
                    chips,
                  ],
                ),
              ),
            ],
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                identity,
                const SizedBox(height: 12),
                patientPicker,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: identity),
              const SizedBox(width: 16),
              patientPicker,
            ],
          );
        },
      ),
    );
  }
}

// --- Dashboard Live Monitoring panels (dashboard-only; do not touch mobile) ---

class _MonitorPatientInfoCard extends StatelessWidget {
  const _MonitorPatientInfoCard({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            patient.name,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            '${patient.twin.gender} · ${patient.age} yrs · ID ${patient.id}',
            style:
                Theme.of(context).textTheme.bodySmall?.copyWith(color: CKMColors.muted),
          ),
          const SizedBox(height: 14),
          _MonitorInfoRow(
            icon: LucideIcons.stethoscope,
            label: 'CKM stage'.tr(),
            value: patient.stage,
          ),
          const SizedBox(height: 8),
          _MonitorInfoRow(
            icon: LucideIcons.phone,
            label: 'Phone'.tr(),
            value: patient.phone,
          ),
          const SizedBox(height: 8),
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
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: CKMColors.muted),
              children: [
                TextSpan(text: '$label: '),
                TextSpan(
                  text: value,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CKMColors.foreground,
                        fontWeight: FontWeight.w800,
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

class _MonitorCkmFocusCard extends StatelessWidget {
  const _MonitorCkmFocusCard({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    Color statusColor(String s) => switch (s) {
          'HIGH' => CKMColors.destructive,
          'MEDIUM' => CKMColors.warning,
          _ => CKMColors.success,
        };

    String bpStatus(String bp) {
      final parts = bp.split('/');
      final sys = int.tryParse(parts.first.trim()) ?? 120;
      if (sys >= 140) return 'HIGH';
      if (sys >= 130) return 'MEDIUM';
      return 'NORMAL';
    }

    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'CKM focus'.tr(),
            icon: LucideIcons.clipboardList,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: patient.isStable
                    ? CKMColors.success.withValues(alpha: 0.10)
                    : CKMColors.warningSoft,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: (patient.isStable ? CKMColors.success : CKMColors.warning)
                      .withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                patient.isStable ? 'STABLE'.tr() : 'UNSTABLE'.tr(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: patient.isStable ? CKMColors.success : CKMColors.warning,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _CkmFocusRow(
            icon: LucideIcons.trendingUp,
            color: CKMColors.destructive,
            title: patient.stage,
            subtitle: 'CKD trajectory from twin + labs'.tr(),
          ),
          const SizedBox(height: 10),
          _CkmFocusRow(
            icon: LucideIcons.droplet,
            color: patient.hba1c > 7.0 ? CKMColors.warning : CKMColors.success,
            title: 'HbA1c ${patient.hba1c}%',
            subtitle: patient.hba1c > 7.0
                ? 'Above typical glycemic target'.tr()
                : 'At or near target range'.tr(),
          ),
          const SizedBox(height: 10),
          _CkmFocusRow(
            icon: LucideIcons.activity,
            color: statusColor(bpStatus(patient.bp)),
            title: 'BP ${patient.bp}',
            subtitle: bpStatus(patient.bp) == 'NORMAL'
                ? 'Within monitoring band'.tr()
                : 'Needs follow-up in twin plan'.tr(),
          ),
          const SizedBox(height: 10),
          _CkmFocusRow(
            icon: LucideIcons.gauge,
            color: patient.egfr < 60 ? CKMColors.warning : CKMColors.success,
            title: 'eGFR ${patient.egfr} mL/min',
            subtitle: patient.egfr < 60
                ? 'Reduced reserve — protect BP & glucose'.tr()
                : 'Renal function acceptable for now'.tr(),
          ),
        ],
      ),
    );
  }
}

class _CkmFocusRow extends StatelessWidget {
  const _CkmFocusRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const Icon(LucideIcons.chevronRight, size: 18, color: CKMColors.muted),
      ],
    );
  }
}

class _MonitorVitalsGrid extends StatelessWidget {
  const _MonitorVitalsGrid({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    final t = patient.twin;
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
            const SizedBox(width: 12),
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
        const SizedBox(height: 12),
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
            const SizedBox(width: 12),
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
    final tc = _trendPillColor(trend);
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: baseColor),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: tc.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  _formatTrend(trend),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: tc,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: CKMColors.muted),
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: CKMColors.foreground,
                  ),
              children: [
                TextSpan(text: value),
                TextSpan(
                  text: ' $unit',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CKMColors.muted,
                        fontWeight: FontWeight.w700,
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
  if (t.isEmpty) return '—';
  if (t.toLowerCase() == 'stable' || t.toLowerCase().contains('stable')) {
    return t.length > 8 ? t.substring(0, 8) : t;
  }
  if (t.startsWith('+') || t.startsWith('-')) return t;
  return t;
}

Color _trendPillColor(String raw) {
  final t = raw.trim().toLowerCase();
  if (t.isEmpty) return CKMColors.muted;
  if (t.contains('stable')) return CKMColors.success;
  if (raw.trim().startsWith('-')) return CKMColors.success;
  if (raw.trim().startsWith('+')) return CKMColors.destructive;
  return CKMColors.muted;
}

class _MonitorTrendCard extends StatelessWidget {
  const _MonitorTrendCard({
    required this.patient,
    required this.metricIndex,
    required this.onSelect,
  });

  final PatientProfile patient;
  final int metricIndex;
  final void Function(int) onSelect;

  @override
  Widget build(BuildContext context) {
    final labels = [
      'Glucose'.tr(),
      'Blood pressure'.tr(),
      'Heart rate'.tr(),
      'Oxygen'.tr()
    ];
    final t = patient.twin;
    final series = _chartSeries(patient, metricIndex);
    final unit = switch (metricIndex) {
      0 => 'mg/dL (7d)'.tr(),
      1 => 'mmHg sys (7d est.)'.tr(),
      2 => 'bpm (7d est.)'.tr(),
      _ => '% (7d est.)'.tr(),
    };
    final color = metricIndex == 1
        ? const Color(0xFF7C3AED)
        : metricIndex == 2
            ? const Color(0xFFE11D48)
            : metricIndex == 3
                ? const Color(0xFF10B981)
                : CKMColors.primary;

    return ProCard(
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < labels.length; i++)
                Material(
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
                        vertical: 8,
                      ),
                      child: Text(
                        labels[i],
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: metricIndex == i
                                  ? Colors.white
                                  : CKMColors.muted,
                            ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: _MonitorLineChart(values: series, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            unit,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: CKMColors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            '${'Current:'.tr()} ${switch (metricIndex) {
              0 => '${t.glucoseMgDl} mg/dL',
              1 => patient.bp,
              2 => '${t.heartRateBpm} bpm',
              _ => '${t.spo2}%',
            }}',
            textAlign: TextAlign.center,
            style:
                Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _MonitorLineChart extends StatelessWidget {
  const _MonitorLineChart({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const Center(child: Text('—'));
    return LayoutBuilder(
      builder: (context, c) {
        return CustomPaint(
          painter: _MonitorLineChartPainter(values: values, lineColor: color),
          size: Size(c.maxWidth, 140),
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
    final gridPaint = Paint()
      ..color = CKMColors.border
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final span = (maxV - minV).abs() < 0.001 ? 1.0 : (maxV - minV);

    Offset pt(int i) {
      final x = size.width * i / (values.length - 1);
      final norm = (values[i] - minV) / span;
      final y = size.height * (0.85 - norm * 0.70);
      return Offset(x, y);
    }

    final path = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(pt(i).dx, pt(i).dy);
    }

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..color = lineColor.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MonitorLineChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.lineColor != lineColor;
  }
}

List<double> _chartSeries(PatientProfile p, int index) =>
    PatientDataHelpers.chartSeries(p, index);

class _MonitorKeyLabsCard extends StatelessWidget {
  const _MonitorKeyLabsCard({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    double clamp01(double v) => v.clamp(0.0, 1.0);
    final a1c = patient.hba1c;
    final egfr = patient.egfr.toDouble();
    final a1cTarget = 7.0;
    final egfrTarget = 60.0;

    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SoftIcon(icon: LucideIcons.flaskConical, color: CKMColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Key labs (twin + profile)'.tr(),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(
                '${'Adherence'.tr()} ${patient.adherence}%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: CKMColors.muted,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _LabBarRow(
            label: 'HbA1c',
            left: '${a1c.toStringAsFixed(1)}%',
            right: '/ ${a1cTarget.toStringAsFixed(0)}%',
            value: clamp01((a1cTarget / a1c).clamp(0.0, 1.0)),
            color: a1c > a1cTarget ? CKMColors.warning : CKMColors.success,
          ),
          const SizedBox(height: 12),
          _LabBarRow(
            label: 'eGFR',
            left: '${egfr.toStringAsFixed(0)} mL/min',
            right: '/ ${egfrTarget.toStringAsFixed(0)} mL/min',
            value: clamp01(egfr / egfrTarget),
            color: egfr < egfrTarget ? CKMColors.warning : CKMColors.success,
          ),
        ],
      ),
    );
  }
}

class _LabBarRow extends StatelessWidget {
  const _LabBarRow({
    required this.label,
    required this.left,
    required this.right,
    required this.value,
    required this.color,
  });

  final String label;
  final String left;
  final String right;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ),
            Text(
              '$left $right',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CKMColors.muted,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 10,
            backgroundColor: CKMColors.border.withValues(alpha: 0.7),
            color: color,
          ),
        ),
      ],
    );
  }
}

class _MonitorAiSummaryCard extends StatelessWidget {
  const _MonitorAiSummaryCard({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F3FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CKMColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SoftIcon(icon: LucideIcons.sparkles, color: CKMColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'AI twin summary'.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: CKMColors.primaryDark,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              PillBadge(
                label: 'LIVE'.tr(),
                color: CKMColors.primary,
                backgroundColor: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${'HbA1c'} ${patient.hba1c}% ${'is'.tr()} ${patient.hba1c > 7 ? 'above target'.tr() : 'near target'.tr()} ${'— adds metabolic load with BP'.tr()} ${patient.bp}. '
            '${'eGFR'} ${patient.egfr} ${'limits kidney reserve — risk rises when glucose/BP are suboptimal.'.tr()}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: CKMColors.foreground,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }
}

class _MonitorRiskOutlookCard extends StatelessWidget {
  const _MonitorRiskOutlookCard({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    final t = patient.twin;
    final rows = [
      (label: 'Cardiovascular'.tr(), sub: 'BP + twin trajectory'.tr(), pct: t.riskCardio, badge: 'HIGH'.tr()),
      (label: 'Type 2 diabetes'.tr(), sub: 'Glycemia & duration'.tr(), pct: t.riskDiabetes, badge: 'MEDIUM'.tr()),
      (label: 'CKD / kidney'.tr(), sub: 'eGFR + protein load'.tr(), pct: t.riskKidney, badge: 'MEDIUM'.tr()),
    ];

    Color badgeColor(String b) =>
        b == 'HIGH'.tr() ? CKMColors.destructive : CKMColors.warning;
    Color badgeBg(String b) =>
        (b == 'HIGH'.tr() ? CKMColors.destructive : CKMColors.warning)
            .withValues(alpha: 0.12);

    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RISK OUTLOOK'.tr(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w900,
                  color: CKMColors.muted,
                ),
          ),
          const SizedBox(height: 12),
          for (final r in rows) ...[
            Row(
              children: [
                SizedBox(
                  width: 54,
                  height: 54,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: (r.pct / 100).clamp(0.0, 1.0),
                        strokeWidth: 6,
                        backgroundColor: CKMColors.border,
                        color: badgeColor(r.badge),
                      ),
                      Text(
                        '${r.pct}%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: CKMColors.foreground,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.label,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r.sub,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: badgeBg(r.badge),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    r.badge,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: badgeColor(r.badge),
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                  ),
                ),
              ],
            ),
            if (r != rows.last) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _MonitorUpcomingCard extends StatelessWidget {
  const _MonitorUpcomingCard({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: CKMColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'Planned'.tr(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CKMColors.success,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              const Spacer(),
              Text(
                patient.twin.nextCheckup,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: CKMColors.muted,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('Follow-up'.tr(), style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            patient.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            'Twin check-up · review labs & BP'.tr(),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          _UpcomingDotRow(time: '09:00', title: 'Check-in & vitals link'.tr()),
          const SizedBox(height: 10),
          _UpcomingDotRow(time: '09:15', title: 'Consultation · CKM plan update'.tr()),
        ],
      ),
    );
  }
}

class _UpcomingDotRow extends StatelessWidget {
  const _UpcomingDotRow({required this.time, required this.title});

  final String time;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(top: 4),
          decoration: const BoxDecoration(
            color: CKMColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}


class _ConsultationTab extends StatelessWidget {
  const _ConsultationTab();

  @override
  Widget build(BuildContext context) {
    return const _DashboardChatCenter();
  }
}

class _DashboardChatCenter extends StatefulWidget {
  const _DashboardChatCenter();

  @override
  State<_DashboardChatCenter> createState() => _DashboardChatCenterState();
}

class _DashboardChatCenterState extends State<_DashboardChatCenter> {
  final _composer = TextEditingController();
  final _scroll = ScrollController();
  String _query = '';
  int _inboxTab = 0; // 0 all, 1 unread, 2 archive (mock)
  late PatientProfile _selected;

  /// Per-patient mock message store (dashboard-only).
  final Map<String, List<({String text, bool fromPatient, String time, _ChatMsgKind kind})>>
      _messagesByPatient = {};

  @override
  void initState() {
    super.initState();
    _selected = CKMRepository.selectedPatient;
    _ensureSeed(_selected);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToBottom());
  }

  @override
  void dispose() {
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _ensureSeed(PatientProfile p) {
    _messagesByPatient.putIfAbsent(
      p.id,
      () => [
        (
          text:
              'For information on interpreting your BP readings, please refer to the updated care plan: https://clinicpro.net/help/careplan-bp',
          fromPatient: false,
          time: '2:15 PM',
          kind: _ChatMsgKind.text,
        ),
        (
          text: "Please provide your contact information and we'll call you back.",
          fromPatient: false,
          time: '2:15 PM',
          kind: _ChatMsgKind.text,
        ),
        (
          text:
              'Name: ${p.name}\\nEmail: ${p.name.split(' ').first.toLowerCase()}@email.net\\nPhone: ${p.phone.isEmpty ? '+20 (01) 2345-6789' : p.phone}\\nComment: Urgent review requested for BP reading.',
          fromPatient: true,
          time: '',
          kind: _ChatMsgKind.contact,
        ),
      ],
    );
  }

  void _jumpToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
  }

  void _select(PatientProfile p) {
    setState(() => _selected = p);
    CKMRepository.selectPatient(p);
    _ensureSeed(p);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToBottom());
  }

  Future<void> _pickPatient({bool newChat = false}) async {
    final patients = CKMRepository.patients;
    if (patients.isEmpty) {
      CkmFeedback.showWarning(context, 'No patients available for consultation.');
      return;
    }
    final picked = await showModalBottomSheet<PatientProfile>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Text(
                  'Select patient'.tr(),
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              for (final p in patients)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: CKMColors.primarySoft,
                    child: Text(
                      p.avatar,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  title: Text(p.name),
                  subtitle: Text(p.id),
                  onTap: () => Navigator.pop(ctx, p),
                ),
            ],
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    if (newChat) {
      _messagesByPatient.putIfAbsent(picked.id, () => []);
      CkmFeedback.showInfo(
        context,
        'New consultation started with ${picked.name}.',
      );
    }
    _select(picked);
  }

  void _closeConsultation() {
    CkmFeedback.showSuccess(
      context,
      'Consultation with ${_selected.name} marked as closed.',
    );
  }

  void _send() {
    final text = _composer.text.trim();
    if (text.isEmpty) return;
    final now = TimeOfDay.now();
    final hh = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final mm = now.minute.toString().padLeft(2, '0');
    final suffix = now.period == DayPeriod.am ? 'AM' : 'PM';
    final time = '$hh:$mm $suffix';

    final list = _messagesByPatient[_selected.id] ?? [];
    list.add((text: text, fromPatient: false, time: time, kind: _ChatMsgKind.text));
    _messagesByPatient[_selected.id] = list;
    _composer.clear();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToBottom());
  }

  ({String text, String time}) _lastPreviewFor(PatientProfile p) {
    _ensureSeed(p);
    final msgs = _messagesByPatient[p.id];
    if (msgs == null || msgs.isEmpty) return (text: '—', time: '');
    final last = msgs.lastWhere(
      (m) => m.kind == _ChatMsgKind.text,
      orElse: () => msgs.last,
    );
    return (
      text: last.text,
      time: last.time,
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = CKMRepository.patients;
    final baseFiltered = _query.trim().isEmpty
        ? all
        : all
            .where(
              (p) =>
                  p.name.toLowerCase().contains(_query.toLowerCase()) ||
                  p.id.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();

    // Filters: 0 All, 1 High Risk, 2 Stable
    final filtered = switch (_inboxTab) {
      1 => baseFiltered.where((p) => !p.isStable || p.twin.riskCardio > 70).toList(),
      2 => baseFiltered.where((p) => p.isStable).toList(),
      _ => baseFiltered,
    };

    final messages = _messagesByPatient[_selected.id] ?? const [];

    return LayoutBuilder(
      builder: (context, c) {
        // Dashboard content width is smaller due to sidebar (304) + paddings (68),
        // so we use a lower breakpoint (e.g., 750) to keep a stable 2-column layout on Desktop.
        final wide = c.maxWidth >= 750;
        final listWidth = wide ? 360.0 : double.infinity;
        // If we are inside a parent scroll view, maxHeight can be unbounded.
        // Use a conservative "available" height to avoid RenderFlex overflow.
        final screenH = MediaQuery.sizeOf(context).height;
        final fallbackH = (screenH - 220).toDouble().clamp(0.0, screenH);
        final h = c.maxHeight.isFinite ? c.maxHeight : fallbackH;

        Widget tabPill(String label, int idx) {
          final active = _inboxTab == idx;
          return Material(
            color: active ? CKMColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(99),
            child: InkWell(
              onTap: () => setState(() => _inboxTab = idx),
              borderRadius: BorderRadius.circular(99),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: active
                        ? CKMColors.primary
                        : CKMColors.border,
                  ),
                ),
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: active ? Colors.white : CKMColors.muted,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
            ),
          );
        }

        final patientList = ProCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Chats'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'New',
                    onPressed: () => _pickPatient(newChat: true),
                    icon: const Icon(LucideIcons.plus, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search patients, IDs, alerts'.tr(),
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  tabPill('My chats'.tr(), 0),
                  const SizedBox(width: 8),
                  tabPill('High Risk'.tr(), 1),
                  const SizedBox(width: 8),
                  tabPill('Stable'.tr(), 2),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final p = filtered[i];
                    final active = p.id == _selected.id;
                    final preview = _lastPreviewFor(p);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: active ? CKMColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: CKMColors.primary.withValues(
                                      alpha: 0.15,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : const [],
                          border: Border.all(
                            color: active
                                ? CKMColors.primary
                                : CKMColors.border,
                          ),
                        ),
                        child: _ChatListRow(
                          patient: p,
                          subtitle: preview.text,
                          time: preview.time,
                          unread: !p.isStable,
                          active: active,
                          onTap: () => _select(p),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );

        final chat = ProCard(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ChatHeaderBar(
                patient: _selected,
                onSwitch: () => _pickPatient(),
                onClose: _closeConsultation,
              ),
              const SizedBox(height: CKMSpacing.md),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: CKMColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: CKMColors.border),
                  ),
                  child: ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    itemCount: messages.length,
                    itemBuilder: (context, i) {
                      final m = messages[i];
                      if (m.kind == _ChatMsgKind.contact) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 620),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: CKMColors.border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  width: 4,
                                  decoration: BoxDecoration(
                                    color: CKMColors.primary,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Contact Information'.tr(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(fontWeight: FontWeight.w900),
                                        ),
                                        const SizedBox(height: 10),
                                        _ContactGrid(text: m.text),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final isPatient = m.fromPatient;
                      final bubbleColor = isPatient
                          ? const Color(0xFFF3F4F6)
                          : CKMColors.primary;
                      final borderColor = isPatient
                          ? const Color(0xFFE5E7EB)
                          : CKMColors.primary;
                      final align = isPatient
                          ? Alignment.centerLeft
                          : Alignment.centerRight;
                      final fg = isPatient ? CKMColors.foreground : Colors.white;
                      return Align(
                        alignment: align,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 560),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                          decoration: BoxDecoration(
                            color: bubbleColor,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isPatient ? 4 : 16),
                              bottomRight: Radius.circular(isPatient ? 16 : 4),
                            ),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.text,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: fg,
                                      fontWeight: FontWeight.w600,
                                      height: 1.4,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  m.time,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: isPatient
                                            ? CKMColors.muted
                                            : Colors.white70,
                                        fontSize: 10,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: CKMSpacing.md),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      LucideIcons.wifiOff,
                      size: 14,
                      color: CKMColors.muted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Waiting for patient to reconnect...'.tr(),
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: CKMColors.muted),
                    ),
                  ],
                ),
              ),
              _ChatComposerBar(
                controller: _composer,
                onSend: _send,
              ),
            ],
          ),
        );

        if (!wide) {
          return SizedBox(
            height: h,
            child: Column(
              children: [
                Expanded(flex: 5, child: patientList),
                const SizedBox(height: CKMSpacing.lg),
                Expanded(flex: 7, child: chat),
              ],
            ),
          );
        }

        return SizedBox(
          height: h,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: listWidth, child: patientList),
              const SizedBox(width: CKMSpacing.lg),
              Expanded(child: chat),
            ],
          ),
        );
      },
    );
  }
}

class _ChatHeaderBar extends StatelessWidget {
  const _ChatHeaderBar({
    required this.patient,
    required this.onSwitch,
    required this.onClose,
  });

  final PatientProfile patient;
  final VoidCallback onSwitch;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: CKMColors.primarySoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CKMColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            patient.name.isEmpty ? 'P' : patient.name.characters.first,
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
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
              ),
              Text(
                '${'Patient ID:'.tr()} ${patient.id}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: CKMColors.muted,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: OutlinedButton.icon(
            onPressed: onSwitch,
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              side: const BorderSide(color: CKMColors.border),
            ),
            icon: const Icon(LucideIcons.refreshCcw, size: 16),
            label: Text('Switch'.tr()),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          height: 40,
          child: FilledButton(
            onPressed: onClose,
            style: FilledButton.styleFrom(
              backgroundColor: CKMColors.destructive,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontWeight: FontWeight.w900),
            ),
            child: Text('Close dialog'.tr()),
          ),
        ),
      ],
    );
  }
}

enum _ChatMsgKind { text, contact }

class _ContactGrid extends StatelessWidget {
  const _ContactGrid({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final rows = text.split('\\n');
    String v(String key) {
      final line = rows.cast<String?>().firstWhere(
            (l) => (l ?? '').toLowerCase().startsWith(key.toLowerCase()),
            orElse: () => '',
          ) ??
          '';
      final idx = line.indexOf(':');
      if (idx < 0) return '';
      return line.substring(idx + 1).trim();
    }

    Widget item(String label, String value) {
      return Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CKMColors.muted,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: item('Name:'.tr(), v('Name:'))),
            const SizedBox(width: 12),
            Expanded(child: item('Email:'.tr(), v('Email:'))),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: item('Phone:'.tr(), v('Phone:'))),
            const SizedBox(width: 12),
            Expanded(child: item('Comment:'.tr(), v('Comment:'))),
          ],
        ),
      ],
    );
  }
}

class _ChatListRow extends StatelessWidget {
  const _ChatListRow({
    required this.patient,
    required this.subtitle,
    required this.time,
    required this.unread,
    required this.active,
    required this.onTap,
  });

  final PatientProfile patient;
  final String subtitle;
  final String time;
  final bool unread;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w900,
          color: active ? Colors.white : CKMColors.foreground,
        );
    final subStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: active ? Colors.white70 : CKMColors.muted,
          fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
        );
    final timeStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: active ? Colors.white70 : CKMColors.muted,
          fontWeight: FontWeight.w800,
          fontSize: 10,
        );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: active ? Colors.white24 : CKMColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                patient.name.isEmpty ? 'P' : patient.name.characters.first,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: active ? Colors.white : CKMColors.primary,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              patient.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: titleStyle,
                            ),
                            const SizedBox(width: 8),
                            // Risk indicator dot
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: (patient.twin.riskCardio > 70) 
                                  ? Colors.red 
                                  : (patient.isStable ? Colors.green : Colors.orange),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(time, style: timeStyle),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: subStyle,
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 10),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active ? Colors.white : CKMColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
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

class _ChatComposerBar extends StatefulWidget {
  const _ChatComposerBar({
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  State<_ChatComposerBar> createState() => _ChatComposerBarState();
}

class _ChatComposerBarState extends State<_ChatComposerBar> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
  }

  @override
  void didUpdateWidget(covariant _ChatComposerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChange);
      widget.controller.addListener(_onChange);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final count = widget.controller.text.characters.length;
    final counter = '$count / 1200';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CKMColors.border),
      ),
      child: Column(
        children: [
          TextField(
            controller: widget.controller,
            maxLines: 4,
            minLines: 2,
            onSubmitted: (_) => widget.onSend(),
            decoration: InputDecoration(
              hintText: "We'll contact you ...",
              filled: true,
              fillColor: Colors.transparent,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ComposerIcon(
                icon: LucideIcons.user,
                onTap: () => CkmFeedback.showInfo(
                  context,
                  'Contact card template inserted.',
                ),
              ),
              const SizedBox(width: 8),
              _ComposerIcon(
                icon: LucideIcons.layoutGrid,
                onTap: () => CkmFeedback.showInfo(
                  context,
                  'Care plan quick-reply added to message.',
                ),
              ),
              const SizedBox(width: 8),
              _ComposerIcon(
                icon: LucideIcons.paperclip,
                onTap: () => CkmFeedback.showInfo(
                  context,
                  'Attachment picker opened (demo).',
                ),
              ),
              const SizedBox(width: 8),
              _ComposerIcon(
                icon: LucideIcons.image,
                onTap: () => CkmFeedback.showInfo(
                  context,
                  'Image upload ready (demo).',
                ),
              ),
              const Spacer(),
              Text(
                counter,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: CKMColors.muted.withValues(alpha: 0.5),
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: widget.onSend,
                  style: FilledButton.styleFrom(
                    backgroundColor: CKMColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.w900),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  icon: const Icon(LucideIcons.send, size: 18),
                  label: const Text('Send message'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComposerIcon extends StatelessWidget {
  const _ComposerIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CKMColors.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 18, color: CKMColors.muted),
        ),
      ),
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    void demoAction(String label) {
      CkmFeedback.showInfo(context, '$label — demo preview loaded.');
    }

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 1020;
        final sections = <Widget>[
          _SettingsSectionCard(
            title: 'ACCOUNT & PROFESSIONAL'.tr(),
            children: [
              _SettingsRowTile(
                icon: LucideIcons.clipboardList,
                iconBg: const Color(0xFFDBEAFE),
                iconFg: const Color(0xFF1E6FD9),
                title: 'Professional Profile'.tr(),
                subtitle: 'Specialty, Credentials & License'.tr(),
                onTap: () => demoAction('Professional Profile'),
              ),
              const _SettingsDivider(),
              _SettingsRowTile(
                icon: LucideIcons.shield,
                iconBg: const Color(0xFFDBEAFE),
                iconFg: const Color(0xFF1E6FD9),
                title: 'Privacy Policy'.tr(),
                subtitle: 'Hospital & Patient Data Regulations'.tr(),
                onTap: () => demoAction('Privacy Policy'),
              ),
              const _SettingsDivider(),
              _SettingsRowTile(
                icon: LucideIcons.lock,
                iconBg: const Color(0xFFFEE2E2),
                iconFg: CKMColors.destructive,
                title: 'Change Password'.tr(),
                subtitle: 'Last changed 14 days ago'.tr(),
                onTap: () => demoAction('Change Password'),
              ),
            ],
          ),
          _SettingsSectionCard(
            title: 'SYSTEM PREFERENCES'.tr(),
            children: [
              LanguageSettingTile(
                scope: AppLocaleScope.doctorDashboard,
                iconColor: CKMColors.primary,
                activeThumbColor: CKMColors.primary,
                activeTrackColor: CKMColors.primary.withValues(alpha: 0.35),
                softIconSize: 50,
                softIconInnerSize: 24,
              ),
            ],
          ),
        ];

        return ListView(
          children: [
            _DashboardSettingsProfileCard(
              onTap: () => demoAction('Dr. Sarah Ahmed profile'),
            ),
            const SizedBox(height: CKMSpacing.lg),
            if (!wide) ...[
              ...sections.expand((w) sync* {
                yield w;
                yield const SizedBox(height: CKMSpacing.lg);
              }),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: sections[0]),
                  const SizedBox(width: CKMSpacing.lg),
                  Expanded(child: sections[1]),
                ],
              ),
            const SizedBox(height: CKMSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => AuthNavigation.signOutAndGoToRole(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: CKMColors.destructive,
                  side: BorderSide(
                    color: CKMColors.destructive.withValues(alpha: 0.35),
                  ),
                  backgroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                ),
                icon: const Icon(LucideIcons.x, size: 16),
                label: Text('Sign Out'.tr()),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DashboardSettingsProfileCard extends StatelessWidget {
  const _DashboardSettingsProfileCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CKMRadius.lg),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CKMRadius.lg),
            gradient: const LinearGradient(
              colors: [
                CKMColors.doctorMobileHeaderBlue,
                Color(0xFF0A3A6A),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white30),
                ),
                child: const Icon(
                  LucideIcons.stethoscope,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dr. Sarah Ahmed',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Doctor ID: D-007',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: CKMColors.doctorMobileSuccessGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Cardiologist - Active',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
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
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: CKMColors.muted,
                  letterSpacing: 2.0,
                ),
          ),
          const SizedBox(height: CKMSpacing.md),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsRowTile extends StatelessWidget {
  const _SettingsRowTile({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconFg, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(
              LucideIcons.chevronRight,
              color: CKMColors.muted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 66),
      child: Divider(color: CKMColors.border.withValues(alpha: 0.9), height: 22),
    );
  }
}

class _DashboardDonutRingPainter extends CustomPainter {
  _DashboardDonutRingPainter({required this.segments, this.thickness = 22.0});

  final List<_DashboardDonutSeg> segments;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2.1;
    var start = -math.pi / 2;
    for (final s in segments) {
      if (s.fraction <= 0) {
        continue;
      }
      final sweep = s.fraction * 2 * math.pi;
      final paint = Paint()
        ..color = s.c
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DashboardDonutRingPainter oldDelegate) => true;
}

class _DashboardDonutSeg {
  const _DashboardDonutSeg({required this.fraction, required this.c});

  final double fraction;
  final Color c;
}

class DoctorDashboardNewPatientScreen extends StatefulWidget {
  const DoctorDashboardNewPatientScreen({super.key, this.initialPatient});

  /// When non-null the form is pre-filled for a clinic visit / patient update.
  final PatientProfile? initialPatient;

  @override
  State<DoctorDashboardNewPatientScreen> createState() =>
      _DoctorDashboardNewPatientScreenState();
}

enum _DashHxTri { yes, no, noInfo }

class _DoctorDashboardNewPatientScreenState
    extends State<DoctorDashboardNewPatientScreen> {
  final Map<String, TextEditingController> _ctl = {};
  late final TextEditingController _sbp;
  late final TextEditingController _dbp;
  _DashHxTri _hxHtn = _DashHxTri.noInfo;
  _DashHxTri _hxDm = _DashHxTri.noInfo;
  _DashHxTri _hxCkd = _DashHxTri.noInfo;
  _DashHxTri _hxDialysis = _DashHxTri.noInfo;
  bool _hxNoneOfAbove = false;
  CkmMedicationFlags _medFlags = const CkmMedicationFlags();

  final List<String> _alerts = [];

  @override
  void initState() {
    super.initState();
    _ctl['fullName'] = TextEditingController();
    _ctl['age'] = TextEditingController();
    _ctl['gender'] = TextEditingController();
    _ctl['height'] = TextEditingController();
    _ctl['weight'] = TextEditingController();

    for (final f in ckmLaboratoryFields) {
      _ctl['lab_${f.key}'] = TextEditingController(text: f.example);
    }
    for (final f in ckmVitalFields) {
      _ctl['vit_${f.key}'] = TextEditingController(text: f.example);
    }
    ensureSnapshotControllers(_ctl);

    // --- Pre-fill when editing an existing patient (clinic visit) ---
    final patient = widget.initialPatient;
    if (patient != null) {
      _ctl['fullName']!.text = patient.name;
      _ctl['age']!.text = patient.age.toString();
      _ctl['gender']!.text = patient.twin.gender;
      _ctl['weight']!.text = patient.twin.weightKg.toStringAsFixed(1);
      _ctl['lab_hba1c']!.text = patient.hba1c.toString();
      _ctl['vit_bp']!.text = patient.bp;
      _ctl['vit_heartRate']!.text = patient.twin.heartRateBpm.toString();
      _ctl['vit_spo2']!.text = patient.twin.spo2.toString();
      _ctl['vit_temperature']!.text = patient.twin.temperatureC.toString();
      _ctl['vit_glucose']!.text = patient.twin.glucoseMgDl.toString();
      // Infer past medical history from clinical values
      final sysBp = int.tryParse(patient.bp.split('/').first.trim()) ?? 0;
      _hxHtn = sysBp >= 130 ? _DashHxTri.yes : _DashHxTri.no;
      _hxDm = patient.hba1c >= 6.5 ? _DashHxTri.yes : _DashHxTri.no;
      _hxCkd = patient.egfr < 60 ? _DashHxTri.yes : _DashHxTri.no;
      _hxDialysis = patient.egfr < 15 ? _DashHxTri.yes : _DashHxTri.no;
    }

    final bp0 = _ctl['vit_bp']!.text.trim();
    if (bp0.contains('/')) {
      final p = bp0.split('/');
      _sbp = TextEditingController(text: p[0].trim());
      _dbp = TextEditingController(text: p.length > 1 ? p[1].trim() : '');
    } else {
      _sbp = TextEditingController(text: bp0);
      _dbp = TextEditingController();
    }

    void syncBp() {
      final a = _sbp.text.trim();
      final b = _dbp.text.trim();
      if (a.isNotEmpty && b.isNotEmpty) {
        _ctl['vit_bp']!.text = '$a/$b';
      }
    }

    _sbp.addListener(syncBp);
    _dbp.addListener(syncBp);
  }

  @override
  void dispose() {
    for (final c in _ctl.values) {
      c.dispose();
    }
    _sbp.dispose();
    _dbp.dispose();
    super.dispose();
  }

  void _validate() {
    _alerts.clear();
    final errs = <String>[];
    if (CkmValidation.requiredNonEmpty(_ctl['fullName']?.text) != null) {
      errs.add('Full name is required');
    }
    final ageErr = CkmValidation.integerInRange(_ctl['age']?.text, 12, 120);
    if (ageErr != null) {
      errs.add('Age: $ageErr');
    }
    final gender = _ctl['gender']?.text.trim() ?? '';
    if (!kGenderOptions.contains(gender)) {
      errs.add('Please choose gender (Male or Female)');
    }
    if (CkmValidation.positiveNumber(_ctl['height']?.text, min: 100, max: 250) !=
        null) {
      errs.add('Height (cm) invalid');
    }
    if (CkmValidation.positiveNumber(_ctl['weight']?.text, min: 30, max: 300) !=
        null) {
      errs.add('Weight (kg) invalid');
    }

    final hba1cErr = CkmValidation.hba1c(_ctl['lab_hba1c']?.text);
    if (hba1cErr != null) {
      errs.add('HbA1c: $hba1cErr');
    }
    final bpErr = CkmValidation.bp(_ctl['vit_bp']?.text);
    if (bpErr != null) {
      errs.add('BP: $bpErr');
    }
    for (final f in ckmLaboratoryFields) {
      if (f.key == 'hba1c') continue;
      if (CkmValidation.requiredNonEmpty(_ctl['lab_${f.key}']?.text) != null) {
        errs.add('${f.label} is required');
      }
    }
    for (final f in ckmVitalFields) {
      if (f.key == 'bp') continue;
      if (CkmValidation.requiredNonEmpty(_ctl['vit_${f.key}']?.text) != null) {
        errs.add('${f.label} is required');
      }
    }

    _alerts.addAll(errs);
  }

  Future<void> _runTwin() async {
    setState(_validate);
    if (_alerts.isNotEmpty) {
      return;
    }

    final snapshot = buildPatientSnapshotFromControllers(
      ctl: _ctl,
      patientIdOverride: widget.initialPatient?.id,
      history: {
        'htn': _hxHtn.name,
        'dm': _hxDm.name,
        'ckd': _hxCkd.name,
        'dialysis': _hxDialysis.name,
      },
      medicationFlags: _medFlags,
    );

    final profile = CKMRepository.registerFromSnapshot(snapshot);
    try {
      await CkmSnapshotRepository().saveSnapshot(snapshot);
    } catch (_) {
      if (!AppConfig.offlineReviewMode) {
        if (!mounted) return;
        CkmFeedback.showError(
          context,
          'Could not save patient data. Please check required fields.',
        );
        return;
      }
    }

    if (!mounted) return;
    context.read<AppState>().notifyPatientRegistryChanged();
    context.read<AppState>().focusDoctorDashboardPatient(
          patientId: profile.id,
          tab: 2,
        );
    if (!mounted) return;
    Navigator.pop(context);
    Navigator.pushNamed(
      context,
      AppRoutes.doctorDashboardAi,
      arguments: profile.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1100;

    Widget field({
      required String label,
      required TextEditingController c,
      TextInputType type = TextInputType.text,
      String? hint,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CKMColors.muted,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            keyboardType: type,
            decoration: InputDecoration(
              hintText: hint,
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
          ),
        ],
      );
    }

    Widget triRow(
      String title,
      _DashHxTri value,
      void Function(_DashHxTri) onChanged,
    ) {
      const segStyle = TextStyle(fontSize: 11, fontWeight: FontWeight.w900);
      final v = _hxNoneOfAbove ? _DashHxTri.no : value;
      return ProCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Opacity(
              opacity: _hxNoneOfAbove ? 0.45 : 1,
              child: AbsorbPointer(
                absorbing: _hxNoneOfAbove,
                child: SegmentedButton<_DashHxTri>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity(horizontal: -2, vertical: -2),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  segments: const [
                    ButtonSegment(value: _DashHxTri.yes, label: Text('Yes', style: segStyle)),
                    ButtonSegment(value: _DashHxTri.no, label: Text('No', style: segStyle)),
                    ButtonSegment(
                      value: _DashHxTri.noInfo,
                      label: Text('No info', style: segStyle),
                    ),
                  ],
                  selected: {v},
                  onSelectionChanged: (s) {
                    if (s.isEmpty) return;
                    setState(() {
                      _hxNoneOfAbove = false;
                      onChanged(s.first);
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget section(String title, String subtitle, IconData icon, Widget child) {
      return ProCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SoftIcon(icon: icon),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: CKMColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      );
    }

    Widget alerts() {
      if (_alerts.isEmpty) return const SizedBox.shrink();
      return ProCard(
        color: CKMColors.destructiveSoft,
        borderColor: CKMColors.destructive.withValues(alpha: 0.28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.alertTriangle,
                    color: CKMColors.destructive, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Data validation',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: CKMColors.destructive,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final a in _alerts)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $a',
                    style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      );
    }

    final demographics = section(
      'Demographics & body',
      'Same fields as mobile “Add New Patient”.',
      LucideIcons.userPlus,
      Column(
        children: [
          field(
            label: 'Full name',
            c: _ctl['fullName']!,
            hint: 'Full legal name',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: field(
                  label: 'Age',
                  c: _ctl['age']!,
                  type: TextInputType.number,
                  hint: '58',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CkmGenderField(
                  controller: _ctl['gender']!,
                  label: 'GENDER',
                  dense: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: field(
                  label: 'Height (cm)',
                  c: _ctl['height']!,
                  type: TextInputType.number,
                  hint: '175',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: field(
                  label: 'Weight (kg)',
                  c: _ctl['weight']!,
                  type: TextInputType.number,
                  hint: '82',
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final history = section(
      'Past medical history (CKM triad)',
      'HTN, diabetes, CKD, dialysis.',
      LucideIcons.clipboardList,
      Column(
        children: [
          triRow('Hypertension (treated or known)', _hxHtn, (x) => _hxHtn = x),
          const SizedBox(height: 10),
          triRow('Type 2 diabetes / dysglycemia', _hxDm, (x) => _hxDm = x),
          const SizedBox(height: 10),
          triRow('Chronic kidney disease (CKD)', _hxCkd, (x) => _hxCkd = x),
          const SizedBox(height: 10),
          triRow('Dialysis (any modality)', _hxDialysis, (x) => _hxDialysis = x),
          const SizedBox(height: 10),
          ProCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: _hxNoneOfAbove,
                    activeColor: CKMColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    onChanged: (b) {
                      setState(() {
                        final on = b ?? false;
                        _hxNoneOfAbove = on;
                        if (on) {
                          _hxHtn = _hxDm = _hxCkd = _hxDialysis = _DashHxTri.no;
                        } else {
                          _hxHtn = _hxDm = _hxCkd = _hxDialysis =
                              _DashHxTri.noInfo;
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'None of the above',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Patient has no relevant past history for any of the conditions above.',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: CKMColors.muted, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    Widget numberRow({
      required String label,
      required String unit,
      required TextEditingController c,
    }) {
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CKMColors.muted,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: c,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    suffixText: unit,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: CKMColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: CKMColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final vitals = section(
      'Vital signs',
      'Enter vitals (same RAQIB schema).',
      LucideIcons.zap,
      Column(
        children: [
          Row(
            children: [
              Expanded(
                child: numberRow(label: 'Systolic BP', unit: 'mmHg', c: _sbp),
              ),
              const SizedBox(width: 10),
              Expanded(
                child:
                    numberRow(label: 'Diastolic BP', unit: 'mmHg', c: _dbp),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: numberRow(
                  label: 'Heart rate'.tr(),
                  unit: 'bpm',
                  c: _ctl['vit_heartRate']!,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: numberRow(
                  label: 'SpO₂',
                  unit: '%',
                  c: _ctl['vit_spo2']!,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: numberRow(
                  label: 'Respiratory rate',
                  unit: ckmVitalFields.firstWhere((e) => e.key == 'rr').unit,
                  c: _ctl['vit_rr']!,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: numberRow(
                  label: 'Body temperature',
                  unit: '°C',
                  c: _ctl['vit_temperature']!,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          numberRow(
            label: 'Blood glucose',
            unit: 'mg/dL',
            c: _ctl['vit_glucose']!,
          ),
        ],
      ),
    );

    Widget labsGroup(String title, IconData icon, Set<String> keys) {
      final labs = ckmLaboratoryFields.where((f) => keys.contains(f.key)).toList();
      return section(
        title,
        'Same fields as mobile intake.',
        icon,
        Column(
          children: [
            for (var i = 0; i < labs.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: numberRow(
                      label: labs[i].label,
                      unit: labs[i].unit,
                      c: _ctl['lab_${labs[i].key}']!,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < labs.length
                        ? numberRow(
                            label: labs[i + 1].label,
                            unit: labs[i + 1].unit,
                            c: _ctl['lab_${labs[i + 1].key}']!,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    final labsKidney = labsGroup(
      'Kidney function (CKD) & electrolytes',
      LucideIcons.circuitBoard,
      const {'creatinine', 'bun', 'albumin', 'sodium', 'potassium'},
    );

    final labsMetabolic = labsGroup(
      'Metabolic panel',
      LucideIcons.pill,
      const {'hba1c', 'hdl', 'hemoglobin', 'ldl', 'triglycerides'},
    );

    final labsLiver = labsGroup(
      'Liver enzymes',
      LucideIcons.activity,
      const {'alt', 'ast'},
    );

    final labsCardiac = labsGroup(
      'Cardiac & inflammation markers',
      LucideIcons.heartPulse,
      const {'bnp', 'troponin', 'crp'},
    );

    final snapshotSection = section(
      'Clinical profile & medications',
      'Identifiers, smoking status, and active therapies.',
      LucideIcons.database,
      Column(
        children: [
          CkmSnapshotFormSection(controllers: _ctl, showHeader: false),
          const SizedBox(height: 8),
          CkmMedicationFlagsSection(
            flags: _medFlags,
            onChanged: (f) => setState(() => _medFlags = f),
          ),
        ],
      ),
    );

    final content = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    alerts(),
                    const SizedBox(height: 12),
                    demographics,
                    const SizedBox(height: 12),
                    history,
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    alerts(),
                    const SizedBox(height: 12),
                    vitals,
                    const SizedBox(height: 12),
                    labsKidney,
                    const SizedBox(height: 12),
                    labsMetabolic,
                    const SizedBox(height: 12),
                    labsLiver,
                    const SizedBox(height: 12),
                    labsCardiac,
                    const SizedBox(height: 12),
                    snapshotSection,
                  ],
                ),
              ),
            ],
          )
        : Column(
            children: [
              alerts(),
              const SizedBox(height: 12),
              demographics,
              const SizedBox(height: 12),
              history,
              const SizedBox(height: 12),
              vitals,
              const SizedBox(height: 12),
              labsKidney,
              const SizedBox(height: 12),
              labsMetabolic,
              const SizedBox(height: 12),
              labsLiver,
              const SizedBox(height: 12),
              labsCardiac,
              const SizedBox(height: 12),
              snapshotSection,
            ],
          );

    return Scaffold(
      backgroundColor: CKMColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.arrowLeft),
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.initialPatient != null
                              ? 'Edit patient — clinic visit'
                              : 'New patient intake',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.initialPatient != null
                              ? 'Update labs, vitals and history, then re-run the digital twin.'
                              : 'Single-screen dashboard version (mirrors mobile intake fields).',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: CKMColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
                  child: Align(alignment: Alignment.topCenter, child: content),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: CKMColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: _runTwin,
                    icon: const Icon(LucideIcons.sparkles, size: 18),
                    label: Text(
                      widget.initialPatient != null
                          ? 'Save & run AI digital twin'
                          : 'Save & run AI digital twin',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF111827),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DoctorDashboardAiAnalysisScreen extends StatelessWidget {
  const DoctorDashboardAiAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Keep behavior consistent with mobile: show analysis for selected patient.
    final p = CKMRepository.selectedPatient;
    final t = p.twin;
    final lines = AppConfig.enableAiSimulation
        ? explainabilityLinesFor(p)
        : <String>['AI simulation is off for this build (feature flag).'];
    final riskPct = t.overallRiskScore.clamp(0, 100);
    final confidence = aiConfidencePercentFor(p);
    final diagnosisSummary = aiDiagnosisSummaryFor(p);
    final complications = aiComplicationsFor(p);
    final projections = aiProjectionsFor(p);
    final correlations = aiCorrelationsFor(p);
    final foresight = aiForesightFor(p);

    const pal = _AiDashPalette();

    Widget appBar() {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(LucideIcons.arrowLeft),
              tooltip: 'Back',
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                'AI Analysis',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: pal.badgeBg,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: pal.badgeBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.sparkles, size: 14, color: pal.badgeFg),
                  const SizedBox(width: 6),
                  Text(
                    AppConfig.enableAiSimulation ? 'AI Powered' : 'Demo',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: pal.badgeFg,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget diagnosisCard() {
      return _AiDashCard(
        bg: pal.diagnosisBg,
        border: pal.diagnosisBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _AiIconCircle(
                  icon: LucideIcons.sparkles,
                  bg: pal.iconBlueBg,
                  fg: pal.iconBlueFg,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AI Diagnosis',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
                _AiMiniPill(
                  label: '$confidence% Confidence',
                  bg: pal.confPillBg,
                  fg: pal.confPillFg,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              diagnosisSummary,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.35,
                    color: pal.bodyText,
                  ),
            ),
            const SizedBox(height: 14),
            _AiDashCard(
              bg: pal.complicationsBg,
              border: pal.complicationsBorder,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AiSectionTitle(
                    icon: LucideIcons.alertTriangle,
                    iconColor: pal.danger,
                    title: 'PREDICTED COMPLICATIONS',
                    titleColor: pal.danger,
                  ),
                  const SizedBox(height: 12),
                  for (final c in complications)
                    _AiComplicationTile(
                      icon: switch (c.title) {
                        'Heart' => LucideIcons.heart,
                        'Kidneys' => LucideIcons.activity,
                        _ => LucideIcons.leaf,
                      },
                      iconColor: c.severityHigh ? pal.danger : pal.success,
                      title: c.title,
                      body: c.body,
                    ),
                ],
              ),
            ),
            if (lines.isNotEmpty) ...[
              const SizedBox(height: 14),
              _AiWhyBox(lines: lines),
            ],
          ],
        ),
      );
    }

    Widget riskCard() {
      final level = riskPct >= 60
          ? 'High'
          : (riskPct >= 40 ? 'Moderate' : 'Low');
      return _AiDashCard(
        bg: pal.riskBg,
        border: pal.riskBorder,
        child: Row(
          children: [
            _AiRingScore(
              score: riskPct,
              color: pal.danger,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AiSectionTitle(
                    icon: LucideIcons.alertTriangle,
                    iconColor: pal.danger,
                    title: 'Risk Assessment',
                    titleColor: pal.titleText,
                  ),
                  const SizedBox(height: 8),
                  _AiKeyValue(
                    k: 'Risk Level:',
                    v: '$level ($riskPct/100)',
                    vColor: pal.danger,
                  ),
                  const SizedBox(height: 4),
                  _AiKeyValue(
                    k: '5yr CVD probability:',
                    v: '${t.riskCardio}%',
                  ),
                  const SizedBox(height: 4),
                  _AiKeyValue(
                    k: 'CKD progression:',
                    v: '${t.riskKidney}%',
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget projectionsCard() {
      return _AiDashCard(
        bg: pal.projBg,
        border: pal.projBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _AiIconCircle(icon: LucideIcons.eye, bg: pal.iconAmberBg, fg: pal.iconAmberFg),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AI Long-term\nProjections',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                        ),
                  ),
                ),
                Text(
                  '2 YEAR\nOUTLOOK',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: pal.projAccent,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < projections.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _AiMetricBarRow(
                label: projections[i].label,
                valuePct: projections[i].valuePct,
                delta: projections[i].delta,
                color: pal.projAccent,
                deltaColor: projections[i].valuePct >= 55
                    ? pal.danger
                    : pal.projAccent,
              ),
            ],
            const SizedBox(height: 14),
            _AiDashCard(
              bg: Colors.white,
              border: pal.keyBoxBorder,
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons.lightbulb, size: 18, color: pal.projAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Key AI Foresight:',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          foresight,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: pal.bodyText,
                                height: 1.35,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget correlationCard() {
      return _AiDashCard(
        bg: pal.corrBg,
        border: pal.corrBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _AiIconCircle(icon: LucideIcons.barChart3, bg: pal.iconBlueBg, fg: pal.iconBlueFg),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'CKM Disease Correlation',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < correlations.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _AiMetricBarRow(
                label: correlations[i].label,
                valuePct: correlations[i].valuePct,
                delta: '${correlations[i].valuePct}%',
                color: pal.corrAccent,
                deltaColor: pal.titleText,
                showDeltaAsPct: true,
              ),
            ],
          ],
        ),
      );
    }

    final wide = MediaQuery.sizeOf(context).width >= 1100;
    final gap = wide ? 14.0 : 12.0;

    final left = Column(
      children: [
        diagnosisCard(),
      ],
    );
    final right = Column(
      children: [
        riskCard(),
        SizedBox(height: gap),
        projectionsCard(),
        SizedBox(height: gap),
        correlationCard(),
        SizedBox(height: gap),
        SizedBox(
          height: 52,
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              // Mirror the mobile flow but keep doctor inside the dashboard:
              // open Treatment Lab focused on the same patient.
              context.read<AppState>().focusDoctorDashboardPatient(
                    patientId: p.id,
                    openWhatIf: false,
                    tab: 3,
                  );
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.doctorDashboard,
                (route) => false,
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: pal.ctaBg,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(LucideIcons.link, size: 18),
                SizedBox(width: 10),
                Text('View Treatment Plan →',
                    style: TextStyle(fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: pal.pageBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Align(
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  appBar(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: PatientContextHero(patient: p),
                  ),
                  if (!AppConfig.enableAiSimulation)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ProCard(
                        color: CKMColors.warningSoft,
                        borderColor:
                            CKMColors.warning.withValues(alpha: 0.28),
                        child: Text(
                          'AI features are disabled (ENABLE_AI=false). Explanations below are static / demo only.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: left),
                            SizedBox(width: gap),
                            Expanded(child: right),
                          ],
                        )
                      : Column(
                          children: [
                            left,
                            SizedBox(height: gap),
                            right,
                          ],
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AiDashPalette {
  const _AiDashPalette();

  // page
  final Color pageBg = const Color(0xFFF6FBFF);
  final Color bodyText = const Color(0xFF2F3A44);
  final Color titleText = const Color(0xFF1A1A1A);
  final Color mutedText = const Color(0xFF7A8793);

  // header badge
  final Color badgeBg = const Color(0xFFE8F5FF);
  final Color badgeBorder = const Color(0xFFB3E0FF);
  final Color badgeFg = const Color(0xFF1C77C3);

  // card colors
  final Color diagnosisBg = const Color(0xFFEFF8FF);
  final Color diagnosisBorder = const Color(0xFFB9E2FF);

  final Color complicationsBg = const Color(0xFFFFF1F1);
  final Color complicationsBorder = const Color(0xFFFFC9C9);

  final Color riskBg = const Color(0xFFFFF1F1);
  final Color riskBorder = const Color(0xFFFFC9C9);

  final Color projBg = const Color(0xFFFFF7E6);
  final Color projBorder = const Color(0xFFFFE2A6);
  final Color projAccent = const Color(0xFFF0A017);

  final Color corrBg = const Color(0xFFEFF8FF);
  final Color corrBorder = const Color(0xFFB9E2FF);
  final Color corrAccent = const Color(0xFF1E88E5);

  final Color keyBoxBorder = const Color(0xFFE6EEF5);

  // icons
  final Color iconBlueBg = const Color(0xFFD9F0FF);
  final Color iconBlueFg = const Color(0xFF1C77C3);
  final Color iconAmberBg = const Color(0xFFFFE9C2);
  final Color iconAmberFg = const Color(0xFFF0A017);

  // pills / status
  final Color confPillBg = const Color(0xFFD9F0FF);
  final Color confPillFg = const Color(0xFF1C77C3);

  final Color danger = const Color(0xFFE53935);
  final Color success = const Color(0xFF2E7D32);

  // CTA
  final Color ctaBg = const Color(0xFF127AA8);
}

class _AiDashCard extends StatelessWidget {
  const _AiDashCard({
    required this.child,
    required this.bg,
    required this.border,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final Color bg;
  final Color border;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _AiMiniPill extends StatelessWidget {
  const _AiMiniPill({required this.label, required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w900,
            ),
      ),
    );
  }
}

class _AiIconCircle extends StatelessWidget {
  const _AiIconCircle({required this.icon, required this.bg, required this.fg});
  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(icon, size: 16, color: fg),
    );
  }
}

class _AiSectionTitle extends StatelessWidget {
  const _AiSectionTitle({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.titleColor,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
          ),
        ),
      ],
    );
  }
}

class _AiComplicationTile extends StatelessWidget {
  const _AiComplicationTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    const pal = _AiDashPalette();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: pal.keyBoxBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 10),
            SizedBox(
              width: 74,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                body,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.35,
                      color: pal.bodyText,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: pal.riskBg,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: pal.riskBorder),
              ),
              child: Text(
                'High',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: pal.danger,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiRingScore extends StatelessWidget {
  const _AiRingScore({required this.score, required this.color});
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const size = 70.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: (score / 100.0).clamp(0.0, 1.0),
            strokeWidth: 7,
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
          ),
          Text(
            '$score',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}

class _AiKeyValue extends StatelessWidget {
  const _AiKeyValue({required this.k, required this.v, this.vColor});
  final String k;
  final String v;
  final Color? vColor;

  @override
  Widget build(BuildContext context) {
    const pal = _AiDashPalette();
    return Row(
      children: [
        Text(
          k,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: pal.mutedText,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(width: 6),
        Text(
          v,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: vColor ?? pal.titleText,
                fontWeight: FontWeight.w900,
              ),
        ),
      ],
    );
  }
}

class _AiMetricBarRow extends StatelessWidget {
  const _AiMetricBarRow({
    required this.label,
    required this.valuePct,
    required this.delta,
    required this.color,
    required this.deltaColor,
    this.showDeltaAsPct = false,
  });

  final String label;
  final int valuePct;
  final String delta;
  final Color color;
  final Color deltaColor;
  final bool showDeltaAsPct;

  @override
  Widget build(BuildContext context) {
    const pal = _AiDashPalette();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: pal.bodyText,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Text(
              showDeltaAsPct ? delta : '$valuePct%',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(width: 8),
            if (!showDeltaAsPct)
              Text(
                delta,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: deltaColor,
                      fontWeight: FontWeight.w900,
                    ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: (valuePct / 100.0).clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: color.withValues(alpha: 0.12),
            color: color,
          ),
        ),
      ],
    );
  }
}

class _AiWhyBox extends StatelessWidget {
  const _AiWhyBox({required this.lines});
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    const pal = _AiDashPalette();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.keyBoxBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Why the twin flags risk',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons.cornerDownRight,
                      size: 16, color: pal.iconBlueFg),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: pal.bodyText,
                            height: 1.3,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    this.valueColor,
    required this.subValue,
    this.subColor,
  });

  final String title;
  final String value;
  final Color? valueColor;
  final String subValue;
  final Color? subColor;

  @override
  Widget build(BuildContext context) {
    return ProCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CKMColors.muted,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: valueColor ?? CKMColors.foreground,
                  fontWeight: FontWeight.w900,
                  fontSize: 42,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subValue,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: subColor ?? CKMColors.muted,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}

class _CkmStageCard extends StatelessWidget {
  const _CkmStageCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.fgColor,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 32,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: fgColor.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _HighRiskPatientRow extends StatelessWidget {
  const _HighRiskPatientRow({
    required this.initials,
    required this.name,
    required this.stage,
    required this.risk,
    required this.color,
  });

  final String initials;
  final String name;
  final String stage;
  final int risk;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(color: color, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(
              name,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              stage,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '$risk%',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: risk / 100,
                minHeight: 8,
                backgroundColor: color.withValues(alpha: 0.1),
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DistributionLegend extends StatelessWidget {
  const _DistributionLegend({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: CKMColors.muted,
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}
