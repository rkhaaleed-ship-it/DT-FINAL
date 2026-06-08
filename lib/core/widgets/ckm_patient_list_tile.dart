import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_routes.dart';
import '../../data/ckm_repository.dart';
import '../theme/app_theme.dart';
import 'pro_widgets.dart';

/// Unified patient row for doctor mobile + web dashboard.
/// Matches the "chips + score + actions" design used across dashboard + mobile.
class CkmPatientListTile extends StatelessWidget {
  const CkmPatientListTile({
    super.key,
    required this.patient,
    this.onOpenDetail,
    this.onEdit,
    this.compact = false,
    this.doctorHomeStyle = false,
  });

  final PatientProfile patient;
  final VoidCallback? onOpenDetail;
  final VoidCallback? onEdit;
  final bool compact;
  final bool doctorHomeStyle;

  Future<void> _call() async {
    final raw = patient.phone.replaceAll(RegExp(r'[^\d+]+'), '');
    if (raw.isEmpty) return;
    final uri = Uri.parse('tel:$raw');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  List<String> _tags() {
    final tags = <String>[];
    final bp = patient.bp.split('/');
    final sys = int.tryParse(bp.isNotEmpty ? bp.first.trim() : '') ?? 0;
    if (sys >= 140) tags.add('HTN');
    if (patient.hba1c >= 7.0) tags.add('DM');
    if (patient.egfr < 60) tags.add('CKD');
    tags.add('CKM Stage ${patient.stage.replaceAll('Stage ', '')}');
    return tags.take(4).toList();
  }

  String _bpCaption() {
    final bp = patient.bp.split('/');
    final sys = int.tryParse(bp.isNotEmpty ? bp.first.trim() : '') ?? 0;
    if (sys >= 140) return 'uncontrolled BP'.tr();
    if (sys >= 130) return 'elevated BP'.tr();
    return 'BP in range'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final tags = _tags();
    final score = patient.twin.overallRiskScore.clamp(0, 100);
    final scoreText = '${score.toString().padLeft(2, '0')}/100';
    final unstable = !patient.isStable;
    final courseLabel = unstable ? 'Unstable'.tr() : 'Stable'.tr();
    final courseFg = unstable ? CKMColors.destructive : CKMColors.success;
    final padV = compact ? 12.0 : 14.0;
    final avatarR = compact ? 20.0 : 22.0;

    final card = ProCard(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: padV),
      borderColor:
          doctorHomeStyle ? CKMColors.doctorMobileCardBorder : CKMColors.border,
      cornerRadius: doctorHomeStyle ? 20 : CKMRadius.lg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: avatarR * 2,
                height: avatarR * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: unstable
                      ? CKMVisual.accentGradient(CKMColors.destructive)
                      : CKMVisual.accentGradient(CKMColors.primary),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                  boxShadow: CKMVisual.glowShadow(
                    unstable ? CKMColors.destructive : CKMColors.primary,
                    intensity: 0.2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  patient.avatar,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: compact ? 11 : 12,
                  ),
                ),
              ),
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: unstable
                        ? CKMColors.destructive
                        : CKMColors.doctorMobileSuccessGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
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
                        color: doctorHomeStyle
                            ? CKMColors.doctorMobileSectionTitle
                            : null,
                      ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: CKMColors.primarySoft,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        patient.id,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: CKMColors.primary,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${'CKM Stage'.tr()} ${patient.stage.replaceAll('Stage ', '')} · ${_bpCaption()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: courseFg.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        courseLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: courseFg,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    for (final t in tags)
                      PillBadge(
                        label: t,
                        color: CKMColors.doctorMobileHeaderBlue,
                        backgroundColor: CKMColors.primarySoft,
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: CKMColors.destructiveSoft,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: CKMColors.destructive.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Text(
                        scoreText,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: CKMColors.destructive,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _RoundIcon(
                icon: LucideIcons.pencil,
                tooltip: 'Edit'.tr(),
                onPressed: onEdit ?? () {},
                doctorHome: doctorHomeStyle,
              ),
              const SizedBox(height: 8),
              _RoundIcon(
                icon: LucideIcons.messagesSquare,
                tooltip: 'Chat'.tr(),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.doctorChat,
                    arguments: patient.name,
                  );
                },
                doctorHome: doctorHomeStyle,
              ),
              const SizedBox(height: 8),
              _RoundIcon(
                icon: LucideIcons.phone,
                tooltip: 'Call'.tr(),
                onPressed: _call,
                doctorHome: doctorHomeStyle,
                bgOverride: CKMColors.success.withValues(alpha: 0.10),
                fgOverride: CKMColors.success,
              ),
            ],
          ),
        ],
      ),
    );
    if (onOpenDetail == null) return card;
    return InkWell(
      onTap: onOpenDetail,
      borderRadius: BorderRadius.circular(
        doctorHomeStyle ? 20 : CKMRadius.lg,
      ),
      child: card,
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.doctorHome = false,
    this.bgOverride,
    this.fgOverride,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final bool doctorHome;
  final Color? bgOverride;
  final Color? fgOverride;

  @override
  Widget build(BuildContext context) {
    final bg = bgOverride ??
        (doctorHome ? const Color(0xFFE8F0FE) : CKMColors.primarySoft);
    final fg = fgOverride ??
        (doctorHome ? CKMColors.doctorMobileHeaderBlue : CKMColors.primary);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(icon, size: 18, color: fg),
          ),
        ),
      ),
    );
  }
}
