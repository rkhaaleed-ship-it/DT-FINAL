import 'package:flutter/material.dart';

/// Pops the route stack if possible; otherwise replaces with [routeName] (e.g. login/home).
void ckmPopOrNamed(BuildContext context, String routeName) {
  final nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.pop();
  } else {
    nav.pushNamedAndRemoveUntil(routeName, (route) => false);
  }
}
