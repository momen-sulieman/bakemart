import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wheel_picker/wheel_picker.dart';

String unitLabelFor(double unitFactor) {
  if (unitFactor == 1) return "storageGramUnit".tr();
  if (unitFactor == 453.59237) return "storagePoundsUnit".tr();
  return "storageKilogramUnit".tr();
}

int unitIndexFor(double unitFactor) {
  if (unitFactor == 1) return 0;
  if (unitFactor == 453.59237) return 2;
  return 1;
}

class UnitWheel extends StatelessWidget {
  final WheelPickerController controller;
  final ValueChanged<int> onChanged;

  const UnitWheel({
    required this.controller,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAr = context.locale.languageCode == "ar";
    final List<String> units = [
      "storageGram".tr(),
      "storageKilogram".tr(),
      "storagePounds".tr(),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_right, size: 20, color: ThemingColors.primaryColor),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: context.isDark
                  ? ThemingColors.darkGrey
                  : ThemingColors.lightGrey,
              border: Border.all(width: 0.3, color: ThemingColors.primaryColor),
            ),
            child: SizedBox(
              height: 60,
              width: isAr ? 65 : 75,
              child: WheelPicker(
                looping: false,
                controller: controller,
                style: WheelPickerStyle(
                  itemExtent: 19,
                  surroundingOpacity: context.isDark ? 0.5 : 0.3,
                  diameterRatio: 20,
                ),
                onIndexChanged: (index, _) => onChanged(index),
                builder: (context, index) => Center(
                  child: Text(
                    units[index],
                    style: TextStyle(fontSize: isAr ? 12 : 11),
                  ),
                ),
              ),
            ),
          ),
          Icon(Icons.arrow_left, size: 20, color: ThemingColors.primaryColor),
        ],
      ),
    );
  }
}