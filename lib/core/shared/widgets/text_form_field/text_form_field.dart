import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../theming/theming_colors.dart';

class CustomTextFormField extends StatelessWidget {
  final String title, validationText;
  final String? hint;
  final double? textFontSize, floatingLabelSize, lableFontSize, hintFontSize;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final EdgeInsetsGeometry? contentPadding;
  final bool bold,
      english,
      labelInvisible,
      obscurity,
      centered,
      centeredLabel,
      cenetredFloating,
      isDense,
      validate,
      emailValidation,
      passwordValidation,
      passwordMatch,
      auth,
      isPhone,
      autofocus;
  final String selectedCountryCode;
  final List<String> availableCountryCodes;
  final ValueChanged<String?>? onCountryChanged;
  final TextInputType keyBoardType;
  final TextCapitalization capitalization;
  final TextEditingController controller;
  final TextEditingController? otherController;
  final void Function(String)? onChanged;
  final String? errorText;

  const CustomTextFormField(
    this.title, {
    required this.controller,
    this.hint,
    this.centered = false,
    this.centeredLabel = false,
    this.cenetredFloating = false,
    this.floatingLabelSize = 13,
    this.lableFontSize = 13,
    this.hintFontSize = 13,
    this.textFontSize = 13,
    this.prefixIcon,
    this.suffixIcon,
    this.english = true,
    this.labelInvisible = false,
    this.validate = false,
    this.auth = false,
    this.bold = false,
    this.emailValidation = false,
    this.passwordValidation = false,
    this.passwordMatch = false,
    this.isPhone = false,
    this.selectedCountryCode = '+20',
    this.availableCountryCodes = const ['+20', '+966', '+971', '+1', '+44'],
    this.onCountryChanged,
    this.otherController,
    this.keyBoardType = TextInputType.text,
    this.obscurity = false,
    this.validationText = "cannotBeEmpty",
    this.capitalization = TextCapitalization.none,
    this.onChanged,
    this.errorText,
    this.isDense = false,
    this.contentPadding,
    this.autofocus = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color iconColor = context.isDark ? Colors.blueGrey : Colors.blueGrey;

    Widget? leadingPrefix;
    if (isPhone) {
      leadingPrefix = Padding(
        padding: const EdgeInsets.only(left: 12, right: 6),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedCountryCode,
            icon: Icon(Icons.arrow_drop_down, size: 18, color: iconColor),
            borderRadius: .circular(20),
            elevation: 0,
            dropdownColor: context.isDark
                ? Colors.blueGrey
                : ThemingColors.white,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: context.isDark ? ThemingColors.white : ThemingColors.black,
            ),
            menuWidth: 65,
            items: availableCountryCodes.map((code) {
              return DropdownMenuItem<String>(value: code, child: Text(code));
            }).toList(),
            onChanged: onCountryChanged,
          ),
        ),
      );
    } else if (prefixIcon != null) {
      leadingPrefix = Icon(prefixIcon, size: 18, color: iconColor);
    }

    return Directionality(
      textDirection: english ? .ltr : .rtl,
      child: TextFormField(
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        controller: controller,
        cursorHeight: 12,
        autofocus: autofocus,
        textAlign: centered ? .center : .start,
        textDirection: english ? .ltr : .rtl,
        validator: validate
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return validationText.tr();
                }
                if (isPhone) {
                  if (value.length < 8 || value.length > 11) {
                    return 'phoneValidation'.tr();
                  }
                }
                if (emailValidation) {
                  final emailRegex = RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  );
                  if (!emailRegex.hasMatch(value)) {
                    return 'emailValidation'.tr();
                  }
                }
                if (passwordValidation) {
                  if (value.length < 8) {
                    return 'passwordValidation'.tr();
                  }
                }
                if (passwordMatch && otherController != null) {
                  if (value != otherController!.text) {
                    return 'passwordMissmatch'.tr();
                  }
                }
                return null;
              }
            : null,
        obscureText: obscurity,
        cursorColor: context.isDark
            ? ThemingColors.white.withAlpha((0.6 * 255).toInt())
            : ThemingColors.black.withAlpha((0.6 * 255).toInt()),
        textCapitalization: capitalization,
        keyboardType: isPhone ? TextInputType.phone : keyBoardType,
        style: TextStyle(fontSize: textFontSize, fontWeight: bold? .bold: null),
        decoration: InputDecoration(
          isDense: isDense,
          contentPadding: contentPadding,
          hintText: hint,
          errorText: errorText,
          floatingLabelAlignment: cenetredFloating ? .center : .start,
          hintStyle: TextStyle(
            fontSize: hintFontSize,
            color: context.isDark
                ? auth
                      ? ThemingColors.white.withAlpha((0.3 * 255).toInt())
                      : ThemingColors.white.withAlpha((0.3 * 255).toInt())
                : auth
                ? Colors.blueGrey.withAlpha((0.5 * 255).toInt())
                : ThemingColors.black.withAlpha((0.3 * 255).toInt()),
          ),
          filled: true,
          fillColor: context.isDark
              ? ThemingColors.black.withAlpha((0.6 * 255).toInt())
              : ThemingColors.white.withAlpha((0.6 * 255).toInt()),
          label: centeredLabel
              ? Center(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: lableFontSize,
                      color: labelInvisible
                          ? Colors.transparent
                          : context.isDark
                          ? auth
                                ? Colors.blueGrey
                                : ThemingColors.white
                          : auth
                          ? Colors.blueGrey
                          : ThemingColors.black,
                    ),
                  ),
                )
              : null,
          labelText: centeredLabel ? null : title,
          labelStyle: centeredLabel
              ? null
              : TextStyle(
                  fontSize: lableFontSize,
                  color: labelInvisible
                      ? Colors.transparent
                      : context.isDark
                      ? auth
                            ? Colors.blueGrey
                            : ThemingColors.white
                      : auth
                      ? Colors.blueGrey
                      : ThemingColors.black,
                ),
          floatingLabelStyle: TextStyle(
            fontSize: floatingLabelSize,
            color: auth
                ? Colors.blueGrey
                : context.isDark
                ? ThemingColors.white.withAlpha((0.8 * 255).toInt())
                : ThemingColors.black.withAlpha((0.8 * 255).toInt()),
          ),
          prefixIcon: leadingPrefix,
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
              color: context.isDark
                  ? auth
                        ? Colors.blueGrey.withAlpha((0.3 * 255).toInt())
                        : ThemingColors.white.withAlpha((0.2 * 255).toInt())
                  : auth
                  ? Colors.blueGrey.withAlpha((0.3 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
              width: 1,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: Colors.redAccent, width: 0.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
              color: context.isDark
                  ? auth
                        ? Colors.blueGrey.withAlpha((0.4 * 255).toInt())
                        : ThemingColors.white.withAlpha((0.2 * 255).toInt())
                  : auth
                  ? Colors.blueGrey.withAlpha((0.4 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
              color: context.isDark
                  ? auth
                        ? Colors.blueGrey
                        : ThemingColors.white.withAlpha((0.8 * 255).toInt())
                  : auth
                  ? Colors.blueGrey
                  : ThemingColors.black.withAlpha((0.8 * 255).toInt()),
              width: 1,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
              color: Colors.redAccent.withAlpha((0.2 * 255).toInt()),
              width: 1,
            ),
          ),
          errorStyle: const TextStyle(color: Colors.redAccent),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
