import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/app_theme.dart';

/// Full-page gradient canvas with optional decorative mesh orbs.
class GradientCanvas extends StatelessWidget {
  const GradientCanvas({
    super.key,
    required this.child,
    this.gradient,
    this.padding,
    this.showMesh = true,
    this.meshAccent,
    this.meshAccent2,
  });

  final Widget child;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;
  final bool showMesh;
  final Color? meshAccent;
  final Color? meshAccent2;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient ?? CKMVisual.dashboardCanvasGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showMesh)
            Positioned.fill(
              child: CKMVisual.canvasMesh(
                accent: meshAccent,
                accent2: meshAccent2,
              ),
            ),
          if (padding != null)
            Padding(padding: padding!, child: child)
          else
            child,
        ],
      ),
    );
  }
}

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
      body: GradientCanvas(
        child: SafeArea(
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
        gradient: CKMVisual.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.35),
        boxShadow: CKMVisual.glowShadow(CKMColors.primary, intensity: 0.32),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1,
        ),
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
    this.elevated = true,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double cornerRadius;
  final bool elevated;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final gradient = tint != null
        ? CKMVisual.cardSurfaceGradient(tint!)
        : (color == CKMColors.card ? CKMVisual.cardShineGradient : null);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient != null ? null : color,
        border: Border.all(
          color: borderColor.withValues(alpha: 0.92),
        ),
        borderRadius: BorderRadius.circular(cornerRadius),
        boxShadow: elevated
            ? CKMVisual.cardShadow(tint: tint ?? CKMColors.primary)
            : null,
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
      tint: color,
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
                filled: true,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  LucideIcons.trendingUp,
                  color: color,
                  size: compact ? 14 : 16,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 12 : 18),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) =>
                CKMVisual.metricValueGradient(color).createShader(bounds),
            child: Text(
              value,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: compact ? 26 : 32,
                height: 1.05,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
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
    this.filled = false,
    this.round = true,
  });

  final IconData icon;
  final Color color;
  final double? size;
  final double? iconSize;
  /// Gradient fill + white glyph — premium section / KPI icons.
  final bool filled;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final s = size ?? 42;
    final g = round ? s * 0.32 : CKMRadius.sm;
    final ico = iconSize ?? (filled ? s * 0.44 : s * 0.48);
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        gradient: filled
            ? CKMVisual.accentGradient(color)
            : CKMVisual.softTintGradient(color),
        borderRadius: BorderRadius.circular(g),
        border: Border.all(
          color: filled
              ? Colors.white.withValues(alpha: 0.28)
              : color.withValues(alpha: 0.2),
          width: filled ? 1.2 : 1,
        ),
        boxShadow: filled
            ? CKMVisual.glowShadow(color, intensity: 0.26)
            : [
                BoxShadow(
                  color: color.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        color: filled ? Colors.white : color,
        size: ico,
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (backgroundColor ?? color.withValues(alpha: 0.14)),
            (backgroundColor ?? color.withValues(alpha: 0.08)),
          ],
        ),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 11),
            ),
            const SizedBox(width: 6),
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
          SoftIcon(icon: icon!, color: color, filled: true, size: 40),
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        gradient: CKMVisual.softTintGradient(color),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.32)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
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
        decoration: BoxDecoration(
          gradient: CKMVisual.navBarGradient,
          border: Border(
            top: BorderSide(
              color: CKMColors.primary.withValues(alpha: 0.12),
              width: 0.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: CKMColors.primary.withValues(alpha: 0.08),
              blurRadius: 22,
              offset: const Offset(0, -8),
              spreadRadius: -4,
            ),
          ],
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
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: i == activeIndex
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      CKMColors.primarySoft,
                                      CKMColors.primarySoft
                                          .withValues(alpha: 0.55),
                                    ],
                                  )
                                : null,
                            color: i == activeIndex ? null : Colors.transparent,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Icon(
                            items[i].$2,
                            size: 22,
                            color: i == activeIndex
                                ? CKMColors.doctorMobileHeaderBlue
                                : inactive,
                          ),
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
                        const SizedBox(height: 3),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          height: 3,
                          width: i == activeIndex ? 28 : 0,
                          decoration: BoxDecoration(
                            gradient: i == activeIndex
                                ? CKMVisual.primaryGradient
                                : null,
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
      ..color = CKMColors.border.withValues(alpha: 0.55)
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

    final smooth = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
      smooth.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
    }
    smooth.lineTo(points.last.dx, points.last.dy);

    final fillPath = Path()
      ..addPath(smooth, Offset.zero)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.28),
          color.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    canvas.drawPath(
      smooth,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: 0.65), color],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final dot = points.last;
    canvas.drawCircle(
      dot,
      4,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      dot,
      3,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniChartPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
