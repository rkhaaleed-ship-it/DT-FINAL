import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../theme/app_theme.dart';

/// Chooses doctor mobile vs clinical dashboard based on viewport width.
abstract final class DoctorWorkspaceNavigation {
  /// Wide screens (tablet / desktop browser) open CLINIC PRO by default.
  static const dashboardBreakpoint = 900.0;

  static bool prefersDashboard(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= dashboardBreakpoint;
  }

  static String homeRoute(BuildContext context) {
    return prefersDashboard(context)
        ? AppRoutes.doctorDashboard
        : AppRoutes.doctorHome;
  }

  static void openDashboard(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.doctorDashboard,
      (route) => false,
    );
  }

  static void openMobile(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.doctorHome,
      (route) => false,
    );
  }

  static void routeAfterDoctorSignIn(BuildContext context) {
    Navigator.pushReplacementNamed(context, homeRoute(context));
  }
}

/// Header control on doctor mobile — opens the full clinical dashboard.
class DoctorDashboardLauncher extends StatelessWidget {
  const DoctorDashboardLauncher({
    super.key,
    this.light = true,
    this.size = 44,
  });

  final bool light;
  final double size;

  @override
  Widget build(BuildContext context) {
    final borderColor = light
        ? Colors.white.withValues(alpha: 0.28)
        : CKMColors.border;
    final background = light
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white;
    final iconColor = light ? Colors.white : CKMColors.primary;

    return Tooltip(
      message: 'Open Dashboard'.tr(),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => DoctorWorkspaceNavigation.openDashboard(context),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            alignment: Alignment.center,
            child: Icon(
              LucideIcons.layoutDashboard,
              color: iconColor,
              size: size * 0.48,
            ),
          ),
        ),
      ),
    );
  }
}
