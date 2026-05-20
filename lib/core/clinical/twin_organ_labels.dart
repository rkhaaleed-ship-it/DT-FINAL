import 'package:easy_localization/easy_localization.dart';

import 'twin_organ_hotspot.dart';

/// Organ display names (AR / EN via easy_localization).
abstract final class TwinOrganLabels {
  static String name(TwinOrgan organ) => switch (organ) {
        TwinOrgan.heart => 'Heart'.tr(),
        TwinOrgan.lungs => 'Lungs'.tr(),
        TwinOrgan.diabetes => 'Diabetes'.tr(),
        TwinOrgan.kidneys => 'Kidneys'.tr(),
      };

  static String riskLabel(TwinOrgan organ) => switch (organ) {
        TwinOrgan.heart => 'Cardiovascular risk'.tr(),
        TwinOrgan.lungs => 'Respiratory stress'.tr(),
        TwinOrgan.diabetes => 'Diabetes risk'.tr(),
        TwinOrgan.kidneys => 'Renal risk'.tr(),
      };
}
