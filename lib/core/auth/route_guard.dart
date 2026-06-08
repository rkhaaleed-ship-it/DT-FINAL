import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_routes.dart';
import 'app_role.dart';
import 'auth_service.dart';

/// Wraps protected routes — redirects unauthenticated or wrong-role users.
class AuthGuard extends StatelessWidget {
  const AuthGuard({
    super.key,
    required this.requiredRole,
    required this.child,
    this.fallbackRoute = AppRoutes.role,
  });

  final AppRole requiredRole;
  final Widget child;
  final String fallbackRoute;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (!auth.isAuthenticated) {
      return _RedirectScreen(
        targetRoute: requiredRole == AppRole.patient
            ? AppRoutes.patientLogin
            : AppRoutes.doctorLogin,
        message: 'Please sign in to continue.',
      );
    }
    if (auth.session.role != requiredRole) {
      return _RedirectScreen(
        targetRoute: fallbackRoute,
        message: 'You do not have access to this area.',
      );
    }
    return child;
  }
}

class _RedirectScreen extends StatefulWidget {
  const _RedirectScreen({required this.targetRoute, required this.message});

  final String targetRoute;
  final String message;

  @override
  State<_RedirectScreen> createState() => _RedirectScreenState();
}

class _RedirectScreenState extends State<_RedirectScreen> {
  @override
  void initState() {
    super.initState();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, widget.targetRoute);
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(widget.message),
      ),
    );
  }
}
