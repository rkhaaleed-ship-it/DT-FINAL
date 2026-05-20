import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// On **web** wide viewports, constrains the app to a phone-sized column with a
/// subtle frame so localhost feels like a native mobile app.
class CkmWebMobileFrame extends StatelessWidget {
  const CkmWebMobileFrame({super.key, required this.child});

  final Widget child;

  static const _maxW = 430.0;
  static const _outerPadH = 16.0;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return child;
    }
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        if (w <= 520) {
          return child;
        }
        return ColoredBox(
          color: const Color(0xFF1A2332),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _outerPadH,
                vertical: 20,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxW, maxHeight: 920),
                child: Material(
                  color: CKMColors.background,
                  borderRadius: BorderRadius.circular(28),
                  clipBehavior: Clip.antiAlias,
                  elevation: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.45),
                          blurRadius: 48,
                          offset: const Offset(0, 20),
                        ),
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.04),
                          blurRadius: 0,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(27),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
