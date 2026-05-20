import 'package:flutter/material.dart';

import 'app_locale_service.dart';

/// Applies the saved locale for a single app surface when its routes are shown.
class LocaleScopeHost extends StatefulWidget {
  const LocaleScopeHost({
    super.key,
    required this.scope,
    required this.child,
  });

  final AppLocaleScope scope;
  final Widget child;

  @override
  State<LocaleScopeHost> createState() => _LocaleScopeHostState();
}

class _LocaleScopeHostState extends State<LocaleScopeHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppLocaleService.syncScope(context, widget.scope);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
