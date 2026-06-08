/// Parses free-text treatment lines into the drug JSON array required by the API.
abstract final class CkmDrugParser {
  /// Acute-acting agents → API `display_mode: trajectory` (T+1h / T+2h vitals).
  static const acuteDrugNames = {
    'insulin',
    'furosemide',
    'metoprolol',
    'nitroglycerin',
    'heparin',
  };

  /// Slow-acting agents → API `display_mode: safety` (text safety card).
  static const slowDrugNames = {
    'metformin',
    'atorvastatin',
    'losartan',
    'empagliflozin',
    'amlodipine',
    'lisinopril',
  };

  /// Splits on commas, semicolons, plus signs, and newlines; strips dose tokens.
  static List<String> parseTreatmentInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return [];

    final parts = trimmed
        .split(RegExp(r'[,;\n+]'))
        .map((s) => _normalizeDrugName(s))
        .where((s) => s.isNotEmpty)
        .toList();

    return parts.isEmpty ? [trimmed] : parts;
  }

  static String _normalizeDrugName(String segment) {
    var s = segment.trim();
    if (s.isEmpty) return '';

    // Drop leading dose numbers/units: "25mg Metformin" → "Metformin"
    s = s.replaceFirst(
      RegExp(
        r'^[\d.]+\s*(mg|mcg|g|units?|iu|ml|%)\s*',
        caseSensitive: false,
      ),
      '',
    );
    s = s.trim();

    // Keep first word as generic name when extra descriptors follow.
    final words = s.split(RegExp(r'\s+'));
    if (words.isEmpty) return '';
    final name = words.first;
    if (name.isEmpty) return s;
    return name[0].toUpperCase() + name.substring(1).toLowerCase();
  }

  static bool isAcuteDrug(String drug) {
    final key = drug.toLowerCase();
    return acuteDrugNames.any((a) => key.contains(a));
  }

  static bool isSlowDrug(String drug) {
    final key = drug.toLowerCase();
    return slowDrugNames.any((s) => key.contains(s));
  }

  static String inferDisplayMode(List<String> drugs) {
    if (drugs.any(isAcuteDrug)) return 'trajectory';
    return 'safety';
  }
}
