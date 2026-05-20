import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/pro_widgets.dart';

/// Shimmer-style placeholder (no extra packages).
class CkmSkeletonBox extends StatefulWidget {
  const CkmSkeletonBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 8,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<CkmSkeletonBox> createState() => _CkmSkeletonBoxState();
}

class _CkmSkeletonBoxState extends State<CkmSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              colors: [
                CKMColors.border.withValues(alpha: .35),
                CKMColors.border.withValues(alpha: .12),
                CKMColors.border.withValues(alpha: .35),
              ],
              stops: [0, t.clamp(0, 1), 1],
            ),
          ),
        );
      },
    );
  }
}

class CkmPatientRowSkeleton extends StatelessWidget {
  const CkmPatientRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ProCard(
        child: Row(
          children: [
            const CkmSkeletonBox(width: 48, height: 48, radius: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  CkmSkeletonBox(width: 180, height: 14),
                  SizedBox(height: 8),
                  CkmSkeletonBox(width: 120, height: 10, radius: 6),
                ],
              ),
            ),
            const CkmSkeletonBox(width: 64, height: 22, radius: 99),
          ],
        ),
      ),
    );
  }
}

/// Generic empty state: title, body, CTA.
class CkmEmptyState extends StatelessWidget {
  const CkmEmptyState({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String body;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: ProCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 44, color: CKMColors.muted),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (onAction != null && actionLabel != null) ...[
                const SizedBox(height: 14),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Friendly error with retry. No PHI in [message] or [code].
class CkmErrorState extends StatelessWidget {
  const CkmErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.code = 'CKM-ERR',
  });

  final String message;
  final VoidCallback onRetry;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ProCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: CKMColors.destructive,
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              'Ref: $code (for support / logs)',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: CKMColors.muted),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
