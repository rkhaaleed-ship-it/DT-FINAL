import 'package:flutter/foundation.dart';

/// Debug-only diagnostic channel. **No PHI in production logs.**
void safeLogDeveloper(String code, [Object? detail]) {
  if (kReleaseMode) return;
  // ignore: avoid_print
  print('[CKM][$code] ${detail ?? ''}');
}
