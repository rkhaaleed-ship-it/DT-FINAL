import 'package:easy_localization/easy_localization.dart';

/// Provenance for dashboard + twin confidence (sensor / manual / lab import).
enum VitalSource { sensor, manual, lab }

extension VitalSourceX on VitalSource {
  String get shortLabel => switch (this) {
    VitalSource.sensor => 'SENSOR'.tr(),
    VitalSource.manual => 'MANUAL'.tr(),
    VitalSource.lab => 'LAB'.tr(),
  };
}
