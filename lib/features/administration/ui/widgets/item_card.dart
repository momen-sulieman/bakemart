import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/widgets/text_form_field/text_form_field.dart';
import 'package:bakemart/core/utils/enums/packing_units.dart';
import 'package:bakemart/features/administration/logic/administration_cubit/administration_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../core/shared/models/storage_helper.dart';
import '../../../../core/theming/theming_colors.dart';
import '../../../../core/utils/enums/buckts.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import 'editable_supabase_image.dart';

class ItemCard extends StatelessWidget {
  final StorageItemModel item;
  final TextEditingController englishController;
  final TextEditingController arabicController;

  const ItemCard({
    required this.item,
    required this.englishController,
    required this.arabicController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final AdministrationCubit cubit = context.read<AdministrationCubit>();
    final Color panelBorderColor = context.isDark
        ? ThemingColors.white.withAlpha((0.2 * 255).toInt())
        : ThemingColors.black.withAlpha((0.4 * 255).toInt());
    final Color dimColor = context.isDark
        ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
        : ThemingColors.black.withAlpha((0.4 * 255).toInt());

    void edit({bool? enabled}) => cubit.editItem(item.id, enabled: enabled);

    Widget updateBar() {
      final bool saving = cubit.savingItemIds.contains(item.id);
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(right: 35, top: 10),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            border: Border.all(
              color: context.isDark
                  ? Colors.white.withAlpha((0.2 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
              width: 0.7,
            ),
            boxShadow: [
              BoxShadow(
                color: context.isDark
                    ? Colors.white.withAlpha((0.1 * 255).toInt())
                    : Colors.black.withAlpha((0.1 * 255).toInt()),
                blurRadius: 10,
                spreadRadius: -2,
                offset: const Offset(5, -5),
              ),
              BoxShadow(
                color: context.isDark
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
            children: [
              InkWell(
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: saving ? null : () => cubit.cancelItem(item.id),
                child: Icon(
                  Icons.close,
                  size: 18,
                  color: Colors.redAccent.withAlpha(saving ? 70 : 255),
                ),
              ),
              SizedBox(
                height: 17,
                width: 35,
                child: Center(
                  child: Container(
                    width: 1,
                    color: context.isDark
                        ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                        : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
                  ),
                ),
              ),
              InkWell(
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: saving ? null : () => cubit.saveItem(item.id),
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
        ),
      );
    }

    Widget field({
      required bool english,
      required String lable,
      required TextEditingController controller,
    }) {
      return SizedBox(
        height: 45,
        child: CustomTextFormField(
          lable,
          controller: controller,
          english: english,
          contentPadding: const EdgeInsets.all(5),
          textFontSize: english ? 13 : 14,
          auth: true,
          floatingLabelSize: english ? 13 : 16,
          onChanged: (_) => edit(),
        ),
      );
    }

    Widget packField({
      required String lable,
      required int index,
      required PackingField packingField,
      bool numeric = false,
      bool integer = false,
    }) {
      return SizedBox(
        height: 35,
        child: CustomTextFormField(
          lable,
          centered: true,
          centeredLabel: true,
          controller: cubit.packingControllerFor(item, index, packingField),
          keyBoardType: integer
              ? TextInputType.number
              : numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          contentPadding: const EdgeInsets.all(5),
          textFontSize: 13,
          auth: true,
          floatingLabelSize: 13,
          onChanged: (_) => edit(),
        ),
      );
    }

    Widget cardSelector() {
      final TextEditingController controller = cubit.cardNumberControllerFor(
        item,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final int? selected = int.tryParse(value.text);
                final bool hasSelection =
                    selected != null &&
                        selected >= 0 &&
                        selected < StorageHelper.allItems.length;
                return Theme(
                  data: Theme.of(context).copyWith(
                    splashFactory: NoSplash.splashFactory,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    dividerTheme: DividerThemeData(
                      color: panelBorderColor,
                      thickness: 0.7,
                      indent: 15,
                      endIndent: 15,
                    ),
                  ),
                  child: PopupMenuButton<int>(
                    position: PopupMenuPosition.under,
                    offset: const Offset(0, 4),
                    padding: EdgeInsets.zero,
                    elevation: 0,
                    splashRadius: 0,
                    color: context.isDark
                        ? ThemingColors.darkGrey
                        : ThemingColors.white,
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                      maxWidth: constraints.maxWidth,
                      maxHeight: 260,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(width: 1, color: panelBorderColor),
                    ),
                    onSelected: (int number) {
                      controller.text = number.toString();
                      edit();
                    },
                    itemBuilder: (_) => [
                      for (
                      int i = 0;
                      i < StorageHelper.allItems.length;
                      i++
                      ) ...[
                        if (i > 0) const PopupMenuDivider(height: 1),
                        PopupMenuItem<int>(
                          value: i,
                          height: 37,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Center(
                            child: Text(
                              StorageHelper.allItems[i].tr(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: i == selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: i == selected
                                    ? ThemingColors.primaryColor
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 3,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        color: context.isDark
                            ? ThemingColors.white.withAlpha((0.1 * 255).toInt())
                            : ThemingColors.black.withAlpha(
                          (0.1 * 255).toInt(),
                        ),
                        border: Border.all(width: 1, color: panelBorderColor),
                      ),
                      child: Row(
                        textDirection: context.locale.languageCode == "ar"
                            ? .rtl
                            : .ltr,
                        children: [
                          const SizedBox(width: 20),
                          Expanded(
                            child: Text(
                              hasSelection
                                  ? StorageHelper.allItems[selected].tr()
                                  : "card number",
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: hasSelection ? null : dimColor,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            size: 20,
                            color: ThemingColors.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    Widget unitSelector({
      required String lable,
      required int index,
      required PackingField packingField,
    }) {
      final TextEditingController controller = cubit.packingControllerFor(
        item,
        index,
        packingField,
      );
      return ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final String current = value.text;
          final List<String> units = [
            ...PackingUnits.all,
            if (current.isNotEmpty && !PackingUnits.all.contains(current))
              current,
          ];
          return Theme(
            data: Theme.of(context).copyWith(
              splashFactory: NoSplash.splashFactory,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              dividerTheme: DividerThemeData(
                color: panelBorderColor,
                thickness: 0.7,
                indent: 15,
                endIndent: 15,
              ),
            ),
            child: PopupMenuButton<String>(
              position: PopupMenuPosition.under,
              offset: const Offset(0, 4),
              padding: EdgeInsets.zero,
              elevation: 0,
              splashRadius: 0,
              color: context.isDark
                  ? ThemingColors.darkGrey
                  : ThemingColors.white,
              constraints: const BoxConstraints(
                minWidth: 95,
                maxWidth: 95,
                maxHeight: 238,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(width: 1, color: panelBorderColor),
              ),
              onSelected: (String selected) {
                controller.text = selected;
                edit();
              },
              itemBuilder: (_) => [
                for (int i = 0; i < units.length; i++) ...[
                  if (i > 0) const PopupMenuDivider(height: 1),
                  PopupMenuItem<String>(
                    value: units[i],
                    height: 35,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(
                      child: Text(
                        units[i].tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: units[i] == current
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: units[i] == current
                              ? ThemingColors.primaryColor
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
              child: Container(
                height: 35,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(width: 1, color: panelBorderColor),
                ),
                child: Row(
                  textDirection: context.locale.languageCode == "ar"
                      ? .rtl
                      : .ltr,
                  children: [
                    Expanded(
                      child: Text(
                        current.isEmpty ? lable : current.tr(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: current.isEmpty ? dimColor : null,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      size: 20,
                      color: ThemingColors.primaryColor,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    Widget packRow(int index) {
      final bool isExisting = index < item.packings.length;
      return Opacity(
        opacity: isExisting ? 1 : 0.5,
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: isExisting
                  ? InkWell(
                child: const Icon(
                  Icons.delete_forever_outlined,
                  size: 20,
                  color: Colors.redAccent,
                ),
              )
                  : null,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 95,
                        child: unitSelector(
                          lable: "bigger".tr(),
                          index: index,
                          packingField: PackingField.biggerUnit,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: packField(
                          lable: "contains".tr(),
                          index: index,
                          packingField: PackingField.smallPerBig,
                          integer: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 95,
                        child: unitSelector(
                          lable: "smaller".tr(),
                          index: index,
                          packingField: PackingField.smallerUnit,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: packField(
                          lable: "price".tr(),
                          index: index,
                          packingField: PackingField.price,
                          numeric: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: packField(
                          lable: "weight".tr(),
                          index: index,
                          packingField: PackingField.weight,
                          numeric: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget separator({required bool last}) {
      return Container(
        height: 2,
        margin: const EdgeInsets.only(top: 25, bottom: 25, left: 40, right: 5),
        color: last
            ? (context.isDark ? ThemingColors.black : ThemingColors.white)
            .withAlpha((0.4 * 255).toInt())
            : (context.isDark ? ThemingColors.black : ThemingColors.white),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (cubit.isItemUpdated(item.id)) updateBar(),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(top: 10),
          margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
              width: 2,
              color: context.isDark
                  ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
            ),
            borderRadius: BorderRadius.circular(40),
            color: context.isDark
                ? ThemingColors.black.withAlpha((0.6 * 255).toInt())
                : ThemingColors.white.withAlpha((0.8 * 255).toInt()),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: cubit.isItemUpdated(item.id) ? 1 : 0.5,
                          child: Transform.scale(
                            scale: 0.7,
                            child: Switch(
                              activeThumbColor: context.isDark
                                  ? ThemingColors.darkGrey
                                  : ThemingColors.lightGrey,
                              activeTrackColor: ThemingColors.primaryColor,
                              inactiveThumbColor: context.isDark
                                  ? ThemingColors.darkGrey
                                  : ThemingColors.darkGrey.withAlpha((0.2 * 255).toInt()),
                              inactiveTrackColor: context.isDark
                                  ? ThemingColors.lightGrey.withAlpha((0.4 * 255).toInt())
                                  : ThemingColors.darkGrey.withAlpha((0.02 * 255).toInt()),
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              value: item.enabled,
                              onChanged: (value) => edit(enabled: value),
                            ),
                          ),
                        ),
                        EditableSupabaseImage(
                          bucket: Buckets.itemsImages,
                          id: item.id,
                          hasImage: item.hasImage,
                          size: 60,
                          buttonSize: 18,
                          onUploaded: () => cubit.setItemImage(item.id, true),
                          onRemove: () => cubit.removeItemImage(item),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20, top: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          field(
                            english: true,
                            lable: "english".tr(),
                            controller: englishController,
                          ),
                          const SizedBox(height: 10),
                          field(
                            english: false,
                            lable: "arabic".tr(),
                            controller: arabicController,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              cardSelector(),
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  color: context.isDark
                      ? ThemingColors.white.withAlpha((0.1 * 255).toInt())
                      : ThemingColors.black.withAlpha((0.1 * 255).toInt()),
                  border: Border(
                    top: BorderSide(width: 1, color: panelBorderColor),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i <= item.packings.length; i++) ...[
                      if (i > 0) separator(last: i == item.packings.length),
                      packRow(i),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}