import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_routes.dart';
import '../navigation/doctor_workspace_navigation.dart';
import 'app_role.dart';
import 'auth_service.dart';

/// Central navigation helpers for auth-aware routing.
abstract final class AuthNavigation {
  static String homeRouteForRole(AppRole role, {BuildContext? context}) {
    return switch (role) {
      AppRole.patient => AppRoutes.patientHome,
      AppRole.doctor => context != null
          ? DoctorWorkspaceNavigation.homeRoute(context)
          : AppRoutes.doctorHome,
      AppRole.none => AppRoutes.role,
    };
  }

  static Future<void> routeAfterSplash(BuildContext context) async {
    final auth = context.read<AuthService>();
    if (!auth.isAuthenticated) {
      if (!context.mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.role);
      return;
    }
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(
      context,
      homeRouteForRole(auth.session.role, context: context),
    );
  }

  static Future<void> signOutAndGoToRole(BuildContext context) async {
    await context.read<AuthService>().signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.role,
      (_) => false,
    );
  }
}
