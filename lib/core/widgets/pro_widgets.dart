import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/app_theme.dart';

class ProScaffold extends StatelessWidget {
  const ProScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(CKMSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const BrandMark(size: 42),
                  const SizedBox(width: CKMSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  ...actions,
                ],
              ),
              const SizedBox(height: CKMSpacing.lg),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 54});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: CKMColors.primary,
        borderRadius: BorderRadius.circular(size * 0.35),
        boxShadow: [
          BoxShadow(
            color: CKMColors.primary.withValues(alpha: 0.25),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Icon(
        LucideIcons.stethoscope,
        size: size * 0.48,
        color: Colors.white,
      ),
    );
  }
}

class ProCard extends StatelessWidget {
  const ProCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(CKMSpacing.md),
    this.color = CKMColors.card,
    this.borderColor = CKMColors.border,
    this.cornerRadius = CKMRadius.lg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double cornerRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(cornerRadius),
        boxShadow: [
          BoxShadow(
            color: CKMColors.foreground.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.caption,
    this.color = CKMColors.primary,
    this.compact = false,
  });

  final String label;
  final String value;
  final String? caption;
  final IconData icon;
  final Color color;
  /// Slightly smaller metrics (dense layouts).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final iconBox = compact ? 40.0 : 52.0;
    final ico = compact ? 20.0 : 26.0;
    return ProCard(
      padding: EdgeInsets.all(compact ? CKMSpacing.md : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SoftIcon(
                icon: icon,
                color: color,
                size: iconBox,
                iconSize: ico,
              ),
              const Spacer(),
              Icon(LucideIcons.trendingUp, color: color, size: compact ? 15 : 18),
            ],
          ),
          SizedBox(height: compact ? 12 : 18),
          Text(
            value,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontSize: compact ? 26 : 32,
              height: 1.05,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: compact ? 14.5 : 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 5),
            Text(
              caption!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: compact ? 12.5 : 13.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SoftIcon extends StatelessWidget {
  const SoftIcon({
    super.key,
    required this.icon,
    this.color = CKMColors.primary,
    this.size,
    this.iconSize,
  });

  final IconData icon;
  final Color color;
  final double? size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final s = size ?? 42;
    final g = s * 0.31;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(g),
      ),
      child: Icon(icon, color: color, size: iconSize ?? 21),
    );
  }
}

class PillBadge extends StatelessWidget {
  const PillBadge({
    super.key,
    required this.label,
    this.icon,
    this.color = CKMColors.primary,
    this.backgroundColor,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 12),
            const SizedBox(width: 5),
          ],
          Text(
            label.tr(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    this.color = CKMColors.foreground,
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          SoftIcon(icon: icon!, color: color),
          const SizedBox(width: CKMSpacing.sm),
        ],
        Expanded(
          child: Text(
            title.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class RiskBadge extends StatelessWidget {
  const RiskBadge({super.key, required this.risk});

  final String risk;

  @override
  Widget build(BuildContext context) {
    final color = switch (risk.toLowerCase()) {
      'high' => CKMColors.destructive,
      'medium' => CKMColors.warning,
      _ => CKMColors.success,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        risk.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// CKM list risk display: only **Stable** vs **Unstable** (twin trajectory).
class StabilityBadge extends StatelessWidget {
  const StabilityBadge({
    super.key,
    required this.stable,
    this.stableColor,
    this.unstableColor,
  });

  final bool stable;
  final Color? stableColor;
  final Color? unstableColor;

  @override
  Widget build(BuildContext context) {
    final color = stable
        ? (stableColor ?? CKMColors.success)
        : (unstableColor ?? CKMColors.warning);
    final text = stable ? 'STABLE'.tr() : 'UNSTABLE'.tr();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    super.key,
    this.title = '',
    this.titleWidget,
    this.trailing,
    this.onBack,
    this.dark = false,
    this.showBack = true,
  });

  final String title;
  final Widget? titleWidget;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool dark;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : CKMColors.foreground;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 10, 11),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              onPressed: onBack ?? () => Navigator.maybePop(context),
              icon: Icon(
                Icons.arrow_back,
                size: 22,
                color: foreground,
              ),
            )
          else
            const SizedBox(width: 8),
          Expanded(
            child: titleWidget != null
                ? titleWidget!
                : title.isEmpty
                ? const SizedBox.shrink()
                : Text(
                    title.tr(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 17,
                      color: foreground,
                      height: 1.12,
                    ),
                  ),
          ),
          if (trailing != null)
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: trailing!,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MobileBottomNav extends StatelessWidget {
  const MobileBottomNav({super.key, required this.activeIndex, this.onItemTap});

  final int activeIndex;
  final void Function(int index)? onItemTap;

  @override
  Widget build(BuildContext context) {
    const items = <(String, IconData)>[
      ('Home', LucideIcons.home),
      ('Patients', LucideIcons.clipboardList),
      ('Monitor', LucideIcons.activity),
      ('Settings', LucideIcons.settings),
    ];
    const inactive = Color(0xFF5C6B7A);
    const barHeight = 58.0;

    return Material(
      color: Colors.white,
      elevation: 0,
      child: Container(
        height: barHeight,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 0.5)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  onTap: onItemTap == null ? null : () => onItemTap!(i),
                  child: Semantics(
                    label: items[i].$1.tr(),
                    button: true,
                    selected: i == activeIndex,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          items[i].$2,
                          size: 24,
                          color: i == activeIndex
                              ? CKMColors.doctorMobileHeaderBlue
                              : inactive,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i].$1.tr(),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                                color: i == activeIndex
                                    ? CKMColors.doctorMobileHeaderBlue
                                    : inactive,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 3,
                          width: 28,
                          decoration: BoxDecoration(
                            color: i == activeIndex
                                ? CKMColors.doctorMobileHeaderBlue
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ],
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

class MiniChart extends StatelessWidget {
  const MiniChart({super.key, this.color = CKMColors.primary});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: CustomPaint(
        painter: _MiniChartPainter(color),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  _MiniChartPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = CKMColors.border
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = [
      Offset(0, size.height * 0.72),
      Offset(size.width * .18, size.height * .52),
      Offset(size.width * .34, size.height * .60),
      Offset(size.width * .52, size.height * .32),
      Offset(size.width * .72, size.height * .42),
      Offset(size.width, size.height * .18),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniChartPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
