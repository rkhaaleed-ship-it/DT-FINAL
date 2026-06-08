/// Returned to Treatment Plan when doctor finishes What-If review.
class WhatIfDecisionResult {
  const WhatIfDecisionResult({
    required this.accepted,
    required this.message,
    this.drugs = const [],
    this.scenarioName,
  });

  final bool accepted;
  final String message;
  final List<String> drugs;
  final String? scenarioName;
}
