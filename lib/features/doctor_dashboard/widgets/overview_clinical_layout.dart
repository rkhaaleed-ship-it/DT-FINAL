import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/feedback/ckm_feedback.dart';
import '../../../core/session/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/ckm_repository.dart';
import '../../../data/clinic_agenda_schedule.dart';
import '../../twin/dashboard_twin_rail.dart';

/// Enterprise overview spacing tokens (polish pass — layout unchanged).
abstract final class OverviewDashStyle {
  static const canvas = Color(0xFFF5F7FA);
  static const cardRadius = 16.0;
  static const railWidth = 320.0;
  static const railPadding = EdgeInsets.fromLTRB(16, 16, 14, 16);
  static const railPriorityBarWidth = 40.0;
  static const railPriorityRowGap = 14.0;
  static const railTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: titleColor,
    letterSpacing: -0.1,
  );
  static const cardGap = 16.0;
  static const sectionGap = 24.0;
  static const cardPadding = EdgeInsets.all(24);
  static const kpiHeight = 124.0;
  static const stageTileHeight = 124.0;
  static const activeListScrollHeight = 280.0;
  static const listRowGap = 16.0;
  static const riskBarWidth = 88.0;
  static const riskRowHeight = 40.0;
  static const avatarRadius = 15.0;
  static const riskAccent = Color(0xFFC2410C);
  static const riskTint = Color(0xFFFFF5F5);
  static const nameMuted = Color(0xFF6B7280);
  static const titleColor = Color(0xFF111827);
  static List<BoxShadow> get cardShadow => CKMVisual.cardShadow(
        tint: CKMColors.primary,
        elevation: 0.5,
      );

  static const metricValue = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.05,
    letterSpacing: -0.8,
    color: titleColor,
  );

  static const cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: titleColor,
    letterSpacing: -0.15,
  );

  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Color(0xFF9CA3AF),
    height: 1.35,
  );

  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Color(0xFF4B5563),
    height: 1.4,
  );
  static const scheduleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A4B84), Color(0xFF0084FF)],
  );
}

class OverviewClinicalLayout extends StatelessWidget {
  const OverviewClinicalLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final patients = CKMRepository.patients;

        final rightRail = w >= 800;
        final mainWidth =
            rightRail ? w - OverviewDashStyle.railWidth - 20 : w;
        final kpiCount = mainWidth >= 640
            ? 4
            : (mainWidth >= 300 ? 2 : 1);

        Widget lifecycleTwin() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OverviewTwinColumn(
                dashboardHeroStyle: true,
                embeddedViewerHeight: w >= 640 ? 320 : 280,
              ),
              const SizedBox(height: OverviewDashStyle.cardGap),
              OverviewLifecyclePanel(totalPatients: patients.length),
            ],
          );
        }

        Widget agendaSection() => const OverviewAgendaSection();

        final mainColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OverviewMetricStrip(crossAxisCount: kpiCount),
            const SizedBox(height: OverviewDashStyle.sectionGap),
            lifecycleTwin(),
            const SizedBox(height: OverviewDashStyle.sectionGap),
            agendaSection(),
          ],
        );

        final rightRailWidgets = OverviewRightRail(patients: patients);

        if (!rightRail) {
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                mainColumn,
                const SizedBox(height: OverviewDashStyle.sectionGap),
                rightRailWidgets,
              ],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 32, right: 4),
                child: mainColumn,
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: OverviewDashStyle.railWidth,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 32, left: 4),
                child: rightRailWidgets,
              ),
            ),
          ],
        );
      },
    );
  }
}

class OverviewMetricStrip extends StatelessWidget {
  const OverviewMetricStrip({super.key, required this.crossAxisCount});

  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _MetricData(
        'Total patients'.tr(),
        '247',
        '+3 this week'.tr(),
        LucideIcons.users,
        subtitleColor: CKMColors.success,
      ),
      _MetricData(
        'Active alerts'.tr(),
        '3',
        '2 high · 1 critical'.tr(),
        LucideIcons.bell,
        valueColor: CKMColors.destructive,
        subtitleColor: CKMColors.destructive,
        tint: const Color(0xFFFFF5F5),
      ),
      _MetricData(
        'AI analyses run'.tr(),
        '1,482',
        '99.5% uptime'.tr(),
        LucideIcons.brain,
        subtitleColor: CKMColors.success,
      ),
      _MetricData(
        'Simulations active'.tr(),
        '24',
        'What-if sessions'.tr(),
        LucideIcons.flaskConical,
      ),
    ];

    if (crossAxisCount >= 4) {
      return Row(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: OverviewDashStyle.cardGap),
            Expanded(child: _OverviewMetricCard(data: cards[i])),
          ],
        ],
      );
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: OverviewDashStyle.cardGap,
      crossAxisSpacing: OverviewDashStyle.cardGap,
      mainAxisExtent: OverviewDashStyle.kpiHeight,
      children: [for (final c in cards) _OverviewMetricCard(data: c)],
    );
  }
}

class _MetricData {
  const _MetricData(
    this.title,
    this.value,
    this.subtitle,
    this.icon, {
    this.valueColor,
    this.subtitleColor,
    this.tint,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color? valueColor;
  final Color? subtitleColor;
  final Color? tint;
}

class _OverviewMetricCard extends StatelessWidget {
  const _OverviewMetricCard({required this.data});

  final _MetricData data;

  @override
  Widget build(BuildContext context) {
    final accent = data.valueColor ?? CKMColors.primary;
    return Container(
      height: OverviewDashStyle.kpiHeight,
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            data.tint ?? Colors.white,
            (data.tint ?? CKMColors.backgroundTint).withValues(alpha: 0.55),
          ],
        ),
        borderRadius: BorderRadius.circular(OverviewDashStyle.cardRadius),
        border: Border.all(
          color: accent.withValues(alpha: 0.12),
        ),
        boxShadow: OverviewDashStyle.cardShadow,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final watermarkSize =
              math.min(48.0, constraints.maxWidth * 0.38).clamp(28.0, 48.0);
          return Stack(
            clipBehavior: Clip.hardEdge,
            fit: StackFit.expand,
            children: [
              Positioned(
                right: 4,
                bottom: 0,
                child: IgnorePointer(
                  child: Icon(
                    data.icon,
                    size: watermarkSize,
                    color: accent.withValues(alpha: 0.07),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Flexible(
                child: Text(
                  data.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: OverviewDashStyle.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: CKMColors.muted,
                    fontSize: 11,
                  ),
                ),
              ),
              Flexible(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (bounds) => CKMVisual.metricValueGradient(
                        data.valueColor ?? OverviewDashStyle.titleColor,
                      ).createShader(bounds),
                      child: Text(
                        data.value,
                        maxLines: 1,
                        style: OverviewDashStyle.metricValue.copyWith(
                          fontSize: 28,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  data.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OverviewDashStyle.caption.copyWith(
                    fontSize: 11,
                    color: data.subtitleColor ?? CKMColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class OverviewLifecyclePanel extends StatelessWidget {
  const OverviewLifecyclePanel({super.key, required this.totalPatients});

  final int totalPatients;

  static const _stages = [
    (
      'STAGE 0 — AT RISK',
      '63',
      'Metabolic risk factors only',
      Color(0xFFF1F8F4),
      Color(0xFF1B5E36),
    ),
    (
      'STAGE 1 — EARLY CKM',
      '89',
      'Obesity / early metabolic',
      Color(0xFFFFFAF0),
      Color(0xFFB45309),
    ),
    (
      'STAGE 2 — MODERATE',
      '61',
      'CKD / T2D / HTN present',
      Color(0xFFFFF7F5),
      Color(0xFFC2410C),
    ),
    (
      'STAGE 3-4 — SEVERE',
      '34',
      'High CV event risk',
      Color(0xFFFFF5F6),
      Color(0xFFB91C1C),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final total = totalPatients > 0 ? totalPatients : 247;

    return _surfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Patient lifecycle — CKM stages'.tr(),
            style: _sectionTitle(context),
          ),
          const SizedBox(height: 6),
          Text(
            '$total ${'total registered'.tr()}',
            style: _sectionSub(context),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 560;
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _stages.length; i++) ...[
                      if (i > 0)
                        const SizedBox(width: OverviewDashStyle.cardGap),
                      Expanded(child: _stageCell(_stages[i])),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _stageCell(_stages[0])),
                      const SizedBox(width: OverviewDashStyle.cardGap),
                      Expanded(child: _stageCell(_stages[1])),
                    ],
                  ),
                  const SizedBox(height: OverviewDashStyle.cardGap),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _stageCell(_stages[2])),
                      const SizedBox(width: OverviewDashStyle.cardGap),
                      Expanded(child: _stageCell(_stages[3])),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _stageCell((String, String, String, Color, Color) s) {
    return _CkmStageTile(
      label: s.$1.tr(),
      value: s.$2,
      description: s.$3.tr(),
      background: s.$4,
      foreground: s.$5,
    );
  }
}

class _CkmStageTile extends StatelessWidget {
  const _CkmStageTile({
    required this.label,
    required this.value,
    required this.description,
    required this.background,
    required this.foreground,
  });

  final String label;
  final String value;
  final String description;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: OverviewDashStyle.stageTileHeight,
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w600,
              fontSize: 10,
              height: 1.25,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: foreground,
                height: 1,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Align(
              alignment: Alignment.topLeft,
              child: Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: foreground.withValues(alpha: 0.9),
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Schedule strip + agenda sharing one selected calendar day.
class OverviewAgendaSection extends StatefulWidget {
  const OverviewAgendaSection({super.key});

  @override
  State<OverviewAgendaSection> createState() => _OverviewAgendaSectionState();
}

class _OverviewAgendaSectionState extends State<OverviewAgendaSection> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = ClinicAgendaSchedule.dateOnly(DateTime.now());
  }

  void _pickDate(DateTime day) {
    setState(() => _selectedDate = ClinicAgendaSchedule.dateOnly(day));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClinicScheduleStrip(
          selectedDate: _selectedDate,
          onDateSelected: _pickDate,
        ),
        const SizedBox(height: OverviewDashStyle.cardGap),
        OverviewAppointmentsAgenda(selectedDate: _selectedDate),
      ],
    );
  }
}

class ClinicScheduleStrip extends StatelessWidget {
  const ClinicScheduleStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();
    final days = ClinicAgendaSchedule.weekDaysContaining(selectedDate);
    final monthLabel = DateFormat('MMMM yyyy', locale).format(selectedDate);
    final today = ClinicAgendaSchedule.dateOnly(DateTime.now());

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        gradient: OverviewDashStyle.scheduleGradient,
        borderRadius: BorderRadius.circular(OverviewDashStyle.cardRadius),
        boxShadow: [
          BoxShadow(
            color: CKMColors.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'CLINIC SCHEDULE'.tr(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  final prev = DateTime(
                    selectedDate.year,
                    selectedDate.month - 1,
                    1,
                  );
                  onDateSelected(prev);
                },
                icon: const Icon(
                  LucideIcons.chevronLeft,
                  color: Colors.white,
                  size: 18,
                ),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              Text(
                monthLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
              IconButton(
                onPressed: () {
                  final next = DateTime(
                    selectedDate.year,
                    selectedDate.month + 1,
                    1,
                  );
                  onDateSelected(next);
                },
                icon: const Icon(
                  LucideIcons.chevronRight,
                  color: Colors.white,
                  size: 18,
                ),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: () => onDateSelected(
                  selectedDate.subtract(const Duration(days: 7)),
                ),
                icon: const Icon(
                  LucideIcons.chevronLeft,
                  color: Colors.white70,
                  size: 16,
                ),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              ),
              Expanded(
                child: Text(
                  '${DateFormat('d MMM', locale).format(days.first)} – ${DateFormat('d MMM', locale).format(days.last)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onDateSelected(
                  selectedDate.add(const Duration(days: 7)),
                ),
                icon: const Icon(
                  LucideIcons.chevronRight,
                  color: Colors.white70,
                  size: 16,
                ),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final d = days[i];
                final selected = ClinicAgendaSchedule.isSameDay(d, selectedDate);
                final isToday = ClinicAgendaSchedule.isSameDay(d, today);
                final hasVisits = ClinicAgendaSchedule.hasAppointments(d);
                final weekday =
                    DateFormat('EEE', locale).format(d).toUpperCase();

                return InkWell(
                  onTap: () => onDateSelected(d),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: isToday && !selected
                          ? Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                              width: 1.5,
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          weekday,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? CKMColors.primary
                                : Colors.white.withValues(alpha: 0.95),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: selected
                                ? const Color(0xFF111827)
                                : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasVisits
                                ? (selected
                                    ? CKMColors.primary
                                    : Colors.white.withValues(alpha: 0.9))
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class OverviewAppointmentsAgenda extends StatelessWidget {
  const OverviewAppointmentsAgenda({required this.selectedDate, super.key});

  final DateTime selectedDate;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();
    final entries =
        ClinicAgendaSchedule.appointmentsFor(selectedDate);
    final isToday = ClinicAgendaSchedule.isToday(selectedDate);
    final dateLine = DateFormat('EEEE, d MMMM yyyy', locale).format(selectedDate);
    final count = entries.length;

    return _surfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appointments Agenda'.tr(),
                      style: _sectionTitle(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isToday
                          ? 'Scheduled visits for today'.tr()
                          : dateLine,
                      style: _sectionSub(context),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: CKMColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  count == 0
                      ? 'No visits'.tr()
                      : (count == 1
                          ? '1 visit'.tr()
                          : '$count ${'visits'.tr()}'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: CKMColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (entries.isEmpty)
            _agendaEmptyState(isToday: isToday)
          else
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: CKMColors.border),
                ),
              _agendaRow(appointment: entries[i]),
            ],
        ],
      ),
    );
  }
}

Widget _agendaEmptyState({required bool isToday}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
    decoration: BoxDecoration(
      color: const Color(0xFFF9FAFB),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: CKMColors.border.withValues(alpha: 0.8)),
    ),
    child: Column(
      children: [
        Icon(
          LucideIcons.calendar,
          size: 28,
          color: CKMColors.muted.withValues(alpha: 0.7),
        ),
        const SizedBox(height: 10),
        Text(
          'No appointments on this day'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: OverviewDashStyle.titleColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isToday
              ? 'Clinic is clear — enjoy the breather'.tr()
              : 'Select another day or book a slot'.tr(),
          textAlign: TextAlign.center,
          style: OverviewDashStyle.caption,
        ),
      ],
    ),
  );
}

Widget _agendaRow({required ClinicAppointment appointment}) {
  final timeLabel = ClinicAgendaSchedule.formatTime(appointment.start);

  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              timeLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              appointment.patientId,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: CKMColors.primary,
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appointment.patientName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              appointment.service.tr(),
              style: const TextStyle(
                color: CKMColors.muted,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: appointment.statusColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          appointment.status.tr(),
          style: TextStyle(
            color: appointment.statusColor,
            fontWeight: FontWeight.w800,
            fontSize: 10,
          ),
        ),
      ),
    ],
  );
}

/// Right sidebar: stacked cards (population + priority, then active list).
class OverviewRightRail extends StatelessWidget {
  const OverviewRightRail({required this.patients, super.key});

  final List<PatientProfile> patients;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OverviewPopulationCard(patients: patients),
        const SizedBox(height: OverviewDashStyle.cardGap),
        OverviewActivePatientsPanel(patients: patients),
      ],
    );
  }
}

class OverviewPopulationCard extends StatelessWidget {
  const OverviewPopulationCard({required this.patients, super.key});

  final List<PatientProfile> patients;

  static const _priorityFallback = [
    ('HA', 'Hany Abdel-Rahman', 'Stage 4', 92),
    ('AH', 'Ahmed Hassan', 'Stage 3', 78),
  ];

  List<(String, String, String, int)> _priorityRows() {
    final sorted = [...patients]
      ..sort((a, b) => b.twin.overallRiskScore.compareTo(a.twin.overallRiskScore));
    if (sorted.isEmpty) return _priorityFallback;
    return sorted.take(2).map((p) {
      final risk = p.twin.overallRiskScore.clamp(0, 100);
      return (p.avatar, p.name, p.stage, risk);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final priorityRows = _priorityRows();

    return _surfaceCard(
      padding: OverviewDashStyle.railPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Population Overview'.tr(),
            style: OverviewDashStyle.railTitle,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: CustomPaint(
                  painter: _OverviewDonutPainter(
                    segments: [
                      _DonutSeg(0.75, CKMColors.destructive),
                      _DonutSeg(0.15, CKMColors.warning),
                      _DonutSeg(0.10, CKMColors.success),
                    ],
                    thickness: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '75%',
                      style: OverviewDashStyle.metricValue.copyWith(
                        fontSize: 30,
                        color: CKMColors.destructive,
                      ),
                    ),
                    Text(
                      'UNSTABLE'.tr(),
                      style: OverviewDashStyle.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: OverviewDashStyle.titleColor,
                        fontSize: 11,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _riskBar('Cardiac'.tr(), 84, CKMColors.destructive),
                    const SizedBox(height: 7),
                    _riskBar('Renal'.tr(), 62, CKMColors.warning),
                    const SizedBox(height: 7),
                    _riskBar('Metabolic'.tr(), 45, CKMColors.success),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: CKMColors.border),
          const SizedBox(height: 16),
          Text(
            'High-risk priority list'.tr(),
            style: OverviewDashStyle.railTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < priorityRows.length; i++) ...[
            if (i > 0)
              const SizedBox(height: OverviewDashStyle.railPriorityRowGap),
            _RailPriorityRow.fromTuple(priorityRows[i]),
          ],
        ],
      ),
    );
  }
}

Widget _riskBar(String label, int value, Color color) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: OverviewDashStyle.nameMuted,
              ),
            ),
          ),
          Text(
            '$value%',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 11,
              color: color,
            ),
          ),
        ],
      ),
      const SizedBox(height: 5),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: value / 100,
          minHeight: 5,
          backgroundColor: const Color(0xFFE5E7EB),
          color: color,
        ),
      ),
    ],
  );
}

class _RailPriorityRow extends StatelessWidget {
  const _RailPriorityRow({
    required this.initials,
    required this.name,
    required this.stage,
    required this.risk,
  });

  factory _RailPriorityRow.fromTuple((String, String, String, int) row) {
    return _RailPriorityRow(
      initials: row.$1,
      name: row.$2,
      stage: row.$3,
      risk: row.$4,
    );
  }

  final String initials;
  final String name;
  final String stage;
  final int risk;

  static const _accent = OverviewDashStyle.riskAccent;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: OverviewDashStyle.riskTint,
          child: Text(
            initials,
            style: const TextStyle(
              color: _accent,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: OverviewDashStyle.titleColor,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: OverviewDashStyle.riskTint,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: _accent.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  stage,
                  style: const TextStyle(
                    color: _accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$risk%',
                style: const TextStyle(
                  color: _accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: risk / 100,
                    minHeight: 7,
                    backgroundColor: OverviewDashStyle.riskTint,
                    color: _accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class OverviewActivePatientsPanel extends StatefulWidget {
  const OverviewActivePatientsPanel({required this.patients, super.key});

  final List<PatientProfile> patients;

  @override
  State<OverviewActivePatientsPanel> createState() =>
      _OverviewActivePatientsPanelState();
}

class _OverviewActivePatientsPanelState
    extends State<OverviewActivePatientsPanel> {
  final ScrollController _listScroll = ScrollController();
  bool _highRiskOnly = false;

  @override
  void dispose() {
    _listScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patients = _highRiskOnly
        ? widget.patients.where((p) => !p.isStable).toList()
        : widget.patients;

    return _surfaceCard(
      padding: OverviewDashStyle.railPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Active Patient List'.tr(),
                  style: OverviewDashStyle.railTitle,
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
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
                      size: 12,
                      color: CKMColors.primary,
                    ),
                    label: Text(
                      'Filter results'.tr(),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: CKMColors.primary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      side: const BorderSide(color: CKMColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      visualDensity: VisualDensity.compact,
                      backgroundColor:
                          CKMColors.primarySoft.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: OverviewDashStyle.activeListScrollHeight,
            child: Scrollbar(
              controller: _listScroll,
              thumbVisibility: true,
              radius: const Radius.circular(4),
              thickness: 5,
              child: ListView.separated(
                controller: _listScroll,
                padding: const EdgeInsets.only(right: 6),
                itemCount: patients.length,
                separatorBuilder: (_, _) => const Divider(
                  height: 1,
                  color: CKMColors.border,
                ),
                itemBuilder: (context, i) {
                  final p = patients[i];
                  return _CompactPatientRow(
                    patient: p,
                    onTap: () {
                      CKMRepository.selectPatient(p);
                      context.read<AppState>().focusDoctorDashboardPatient(
                            patientId: p.id,
                          );
                      context.read<AppState>().setDoctorDashboardTab(1);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactPatientRow extends StatelessWidget {
  const _CompactPatientRow({required this.patient, required this.onTap});

  final PatientProfile patient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final score = patient.twin.overallRiskScore.clamp(0, 100);
    final stable = patient.isStable;
    final statusColor = stable ? CKMColors.success : CKMColors.destructive;
    final statusLabel =
        stable ? 'Stable'.tr() : '${score.toString().padLeft(2, '0')}/100';

    final stageLine = patient.stage.replaceAll('Stage ', 'CKM Stage ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: CKMColors.primarySoft,
              child: Text(
                patient.avatar,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: CKMColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: OverviewDashStyle.titleColor,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${patient.id} $stageLine',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: CKMColors.primary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'CKM Stage'.tr(),
                        style: OverviewDashStyle.caption.copyWith(
                          fontSize: 11,
                          color: OverviewDashStyle.nameMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          stable ? 'Stable'.tr() : statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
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

Widget _surfaceCard({
  required Widget child,
  EdgeInsetsGeometry padding = OverviewDashStyle.cardPadding,
}) {
  return Container(
    padding: padding,
    decoration: BoxDecoration(
      gradient: CKMVisual.cardShineGradient,
      borderRadius: BorderRadius.circular(OverviewDashStyle.cardRadius),
      border: Border.all(
        color: CKMColors.primary.withValues(alpha: 0.1),
      ),
      boxShadow: OverviewDashStyle.cardShadow,
    ),
    child: child,
  );
}

TextStyle _sectionTitle(BuildContext context) => OverviewDashStyle.cardTitle;

TextStyle _sectionSub(BuildContext context) => OverviewDashStyle.caption;

class _DonutSeg {
  const _DonutSeg(this.fraction, this.color);
  final double fraction;
  final Color color;
}

class _OverviewDonutPainter extends CustomPainter {
  _OverviewDonutPainter({required this.segments, this.thickness = 20});

  final List<_DonutSeg> segments;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    var start = -math.pi / 2;
    for (final s in segments) {
      final sweep = 2 * math.pi * s.fraction;
      final paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - thickness / 2),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
