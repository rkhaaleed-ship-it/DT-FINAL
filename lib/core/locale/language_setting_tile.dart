import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/app_theme.dart';
import '../widgets/pro_widgets.dart';
import 'app_locale_service.dart';

/// Sliding language toggle — left = English, right = Arabic — scoped per surface.
class LanguageSettingTile extends StatelessWidget {
  const LanguageSettingTile({
    super.key,
    required this.scope,
    this.iconColor = CKMColors.primary,
    this.activeThumbColor,
    this.activeTrackColor,
    this.softIconSize = 40,
    this.softIconInnerSize = 18,
  });

  final AppLocaleScope scope;
  final Color iconColor;
  final Color? activeThumbColor;
  final Color? activeTrackColor;
  final double softIconSize;
  final double softIconInnerSize;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final thumb = activeThumbColor ?? iconColor;
    final track = activeTrackColor ?? iconColor.withValues(alpha: 0.35);

    return Row(
      children: [
        SoftIcon(
          icon: LucideIcons.languages,
          color: iconColor,
          size: softIconSize,
          iconSize: softIconInnerSize,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Change Language'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          fit: FlexFit.loose,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'EN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isArabic ? CKMColors.muted : iconColor,
                    ),
                  ),
                  Switch.adaptive(
                    value: isArabic,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    activeThumbColor: thumb,
                    activeTrackColor: track,
                    onChanged: (val) => AppLocaleService.setLanguage(
                      context,
                      scope: scope,
                      arabic: val,
                    ),
                  ),
                  Text(
                    'AR',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isArabic ? iconColor : CKMColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
