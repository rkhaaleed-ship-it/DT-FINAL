import 'package:flutter/material.dart';

/// Animated dual-ring pulse for organ risk hotspots.
class PulsingIndicator extends StatefulWidget {
  const PulsingIndicator({
    super.key,
    required this.color,
    required this.label,
    required this.onTap,
    this.accessibilityLabel,
    this.compact = false,
    this.showNameTag = false,
  });

  final Color color;

  /// Visible organ name on the tag.
  final String label;

  /// Screen-reader / tooltip text (defaults to [label]).
  final String? accessibilityLabel;

  final VoidCallback onTap;
  final bool compact;
  final bool showNameTag;

  static double hitSize(bool compact) => compact ? 52.0 : 64.0;

  static double centerInset(bool compact) => hitSize(compact) / 2;

  @override
  State<PulsingIndicator> createState() => _PulsingIndicatorState();
}

class _PulsingIndicatorState extends State<PulsingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _pulseRing(double phase, double base, double expand) {
    final t = Curves.easeOutCubic.transform(phase);
    final size = base + t * expand;
    final opacity = (0.52 * (1 - t)).clamp(0.0, 0.52);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: widget.color.withValues(alpha: opacity),
          width: widget.compact ? 2 : 2.5,
        ),
        color: widget.color.withValues(alpha: opacity * 0.4),
        boxShadow: [
          BoxShadow(
            color: widget.color.withValues(alpha: opacity * 0.65),
            blurRadius: widget.compact ? 8 : 12,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final core = widget.compact ? 14.0 : 18.0;
    final waveBase = widget.compact ? 22.0 : 28.0;
    final waveExpand = widget.compact ? 28.0 : 36.0;
    final hit = PulsingIndicator.hitSize(widget.compact);

    return Semantics(
      button: true,
      label: widget.accessibilityLabel ?? widget.label,
      child: Tooltip(
        message: widget.accessibilityLabel ?? widget.label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: hit,
              height: hit,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final v = _controller.value;
                  final phaseA = v;
                  final phaseB = (v + 0.5) % 1.0;
                  return Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      _pulseRing(phaseA, waveBase, waveExpand),
                      _pulseRing(phaseB, waveBase, waveExpand),
                      Container(
                        width: core,
                        height: core,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              widget.color.withValues(alpha: 0.95),
                              widget.color,
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white,
                            width: widget.compact ? 2 : 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: widget.color.withValues(alpha: 0.75),
                              blurRadius: widget.compact ? 14 : 20,
                              spreadRadius: 1.5,
                            ),
                            BoxShadow(
                              color: widget.color.withValues(alpha: 0.35),
                              blurRadius: widget.compact ? 22 : 32,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      if (widget.showNameTag)
                        Positioned(
                          bottom: -4,
                          child: _OrganTag(
                            label: widget.label,
                            color: widget.color,
                            compact: widget.compact,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrganTag extends StatelessWidget {
  const _OrganTag({
    required this.label,
    required this.color,
    required this.compact,
  });

  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: compact ? 9 : 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
