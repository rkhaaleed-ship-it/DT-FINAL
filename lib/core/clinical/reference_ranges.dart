/// Unit-testable guardrails; extend per lab / age later.
String? hba1cIssue({required double hba1c, required int age}) {
  if (hba1c < 3.5 || hba1c > 18) {
    return 'HbA1c is outside plausible reporting range (3.5–18%).';
  }
  if (age < 2 && hba1c > 12) {
    return 'Unusually high HbA1c for age — double-check entry.';
  }
  return null;
}

String? egfrIssue({required int egfr, required int age}) {
  if (egfr < 0 || egfr > 200) {
    return 'eGFR is outside common UI bounds — verify unit and value.';
  }
  if (age < 18 && egfr < 15) {
    return 'Extreme eGFR for age — flag for review.';
  }
  return null;
}
