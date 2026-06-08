import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_theme.dart';
import '../../data/ckm_repository.dart';
import '../../features/twin/body_gltf_viewer.dart';

/// Premium patient identity strip for AI / treatment / monitoring screens.
class PatientContextHero extends StatelessWidget {
  const PatientContextHero({
    super.key,
    required this.patient,
    this.compact = false,
  });

  final PatientProfile patient;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = patient;
    final t = p.twin;
    final isFemale = t.gender.toLowerCase() == 'female';
    final accent = TwinStageColors.getAccent(
      isFemale ? PatientGender.female : PatientGender.male,
    );
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        accent.withValues(alpha: 0.18),
        const Color(0xFF0A4B84).withValues(alpha: 0.08),
        Colors.white,
      ],
    );
    final risk = t.overallRiskScore.clamp(0, 100);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: gradient,
        border: Border.all(color: accent.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -24,
              top: -24,
              child: Icon(
                LucideIcons.sparkles,
                size: 120,
                color: accent.withValues(alpha: 0.08),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 14 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: compact ? 52 : 62,
                        height: compact ? 52 : 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: CKMVisual.accentGradient(accent),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 2,
                          ),
                          boxShadow: CKMVisual.glowShadow(accent, intensity: 0.3),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p.avatar,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: compact ? 18 : 22,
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
                                  child: Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.3,
                                        ),
                                  ),
                                ),
                                _HeroPill(
                                  label: p.isStable ? 'Stable'.tr() : 'Review'.tr(),
                                  color: p.isStable
                                      ? CKMColors.success
                                      : CKMColors.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _HeroPill(
                                  label: p.id,
                                  color: CKMColors.primary,
                                  muted: true,
                                ),
                                _HeroPill(
                                  label: t.gender.tr(),
                                  color: accent,
                                ),
                                _HeroPill(
                                  label: '${p.age} ${'yrs'.tr()}',
                                  color: CKMColors.muted,
                                  muted: true,
                                ),
                                _HeroPill(
                                  label: p.stage,
                                  color: const Color(0xFF7C3AED),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 12 : 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: CKMColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _VitalChip(
                            icon: LucideIcons.activity,
                            label: 'BP',
                            value: p.bp,
                            color: const Color(0xFF2563EB),
                          ),
                        ),
                        _divider(),
                        Expanded(
                          child: _VitalChip(
                            icon: LucideIcons.droplet,
                            label: 'HbA1c',
                            value: '${p.hba1c}%',
                            color: const Color(0xFFDB2777),
                          ),
                        ),
                        _divider(),
                        Expanded(
                          child: _VitalChip(
                            icon: LucideIcons.droplets,
                            label: 'eGFR',
                            value: '${p.egfr}',
                            color: const Color(0xFF059669),
                          ),
                        ),
                        _divider(),
                        Expanded(
                          child: _VitalChip(
                            icon: LucideIcons.gauge,
                            label: 'Risk',
                            value: '$risk/100',
                            color: risk >= 60
                                ? CKMColors.destructive
                                : CKMColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.brain,
                          size: 14,
                          color: accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Digital twin synced · ${p.lastSync}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: CKMColors.muted,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: CKMColors.border,
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({
    required this.label,
    required this.color,
    this.muted = false,
  });

  final String label;
  final Color color;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: muted ? Colors.white : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: muted ? 0.25 : 0.35)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: muted ? CKMColors.foreground : color,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _VitalChip extends StatelessWidget {
  const _VitalChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: CKMColors.muted,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: color,
              ),
        ),
      ],
    );
  }
}
