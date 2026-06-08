import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui' as ui;

import '../core/auth/auth_service.dart';
import '../core/session/app_state.dart';
import '../core/session/live_vitals_controller.dart';
import '../core/theme/app_theme.dart';
import '../data/repositories/ckm_app_repository.dart';
import '../features/auth/auth_screens.dart';
import 'app_navigator.dart';
import 'app_routes.dart';

class CKMRaqibTwinProApp extends StatelessWidget {
  const CKMRaqibTwinProApp({super.key, this.initialRtl = false});

  final bool initialRtl;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState(rtlLayout: initialRtl)),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider.value(value: CkmAppRepository.instance),
        ChangeNotifierProvider(create: (_) => LiveVitalsController()),
      ],
      child: Consumer<AppState>(
        builder: (context, app, _) {
          final locale = context.locale;
          return MaterialApp(
            navigatorKey: appNavigatorKey,
            title: 'RAQIB CKM Twin Pro',
            debugShowCheckedModeBanner: false,
            theme: CKMTheme.light,
            locale: locale,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            builder: (context, child) {
              return Directionality(
                textDirection: app.rtlLayout
                    ? ui.TextDirection.rtl
                    : ui.TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              );
            },
            initialRoute: AppRoutes.splash,
            routes: AppRoutes.routes,
            onUnknownRoute: (settings) => MaterialPageRoute<void>(
              builder: (_) => UnknownRouteScreen(routeName: settings.name),
            ),
          );
        },
      ),
    );
  }
}
