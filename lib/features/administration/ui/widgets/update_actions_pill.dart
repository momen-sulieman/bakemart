import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class UpdateActionsPill extends StatelessWidget {
  final bool saving;
  final bool compact;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const UpdateActionsPill({
    required this.saving,
    required this.onCancel,
    required this.onSave,
    this.compact = false,
    super.key,
  });
  static const double slotHeight = 32;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final bool arabic = context.locale.languageCode == 'ar';
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 15,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: dark
              ? Colors.white.withAlpha((0.2 * 255).toInt())
              : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
          width: 0.7,
        ),
        boxShadow: compact
            ? null
            : [
          BoxShadow(
            color: dark
                ? Colors.white.withAlpha((0.1 * 255).toInt())
                : Colors.black.withAlpha((0.1 * 255).toInt()),
            blurRadius: 10,
            spreadRadius: -2,
            offset: const Offset(5, -5),
          ),
          BoxShadow(
            color: dark
                ? Colors.black.withAlpha((0.4 * 255).toInt())
                : Colors.white.withAlpha((0.4 * 255).toInt()),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(15, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: arabic ? .rtl : .ltr,
        children: [
          InkWell(
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            onTap: saving ? null : onCancel,
            child: Icon(
              Icons.close,
              size: 18,
              color: Colors.redAccent.withAlpha(saving ? 70 : 255),
            ),
          ),
          SizedBox(
            height: 17,
            width: compact ? 24 : 35,
            child: Center(
              child: Container(
                width: 1,
                color: dark
                    ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                    : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
              ),
            ),
          ),
          InkWell(
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            onTap: saving ? null : onSave,
            child: SizedBox(
              width: 18,
              child: saving
                  ? LoadingAnimationWidget.staggeredDotsWave(
                color: Colors.green,
                size: 13,
              )
                  : const Icon(Icons.done, size: 18, color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }
}