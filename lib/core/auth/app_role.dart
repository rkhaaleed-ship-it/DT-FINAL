/// Healthcare app roles for route guards and session routing.
enum AppRole {
  none,
  patient,
  doctor,
}

extension AppRoleX on AppRole {
  bool get isAuthenticated => this != AppRole.none;

  String get storageKey => name;
}
