/// Lightweight validation for intake (extend with Firebase / server rules later).
class CkmValidation {
  CkmValidation._();

  static String? requiredNonEmpty(String? v) {
    if (v == null || v.trim().isEmpty) return 'This field is required';
    return null;
  }

  static String? positiveNumber(String? v, {double? min, double? max}) {
    final e = requiredNonEmpty(v);
    if (e != null) return e;
    final n = double.tryParse(v!.replaceAll(',', '.'));
    if (n == null) return 'Enter a valid number';
    if (min != null && n < min) return 'Value too low';
    if (max != null && n > max) return 'Value too high';
    return null;
  }

  static String? hba1c(String? v) => positiveNumber(v, min: 3, max: 20);

  static String? bp(String? v) {
    final e = requiredNonEmpty(v);
    if (e != null) return e;
    final s = v!.trim();
    if (!RegExp(r'^\d{2,3}\s*/\s*\d{2,3}$').hasMatch(s)) {
      return 'Use SBP/DBP e.g. 120/80';
    }
    return null;
  }

  static String? integerInRange(String? v, int min, int max) {
    final e = requiredNonEmpty(v);
    if (e != null) return e;
    final n = int.tryParse(v!.trim());
    if (n == null) return 'Enter a whole number';
    if (n < min || n > max) return 'Must be between $min and $max';
    return null;
  }
}
