import 'dart:ui' show ImageFilter;

import 'package:bakemart/core/shared/models/packing_model.dart';
import 'package:bakemart/core/shared/models/storage_helper.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/ui/supabase_image.dart';
import 'package:bakemart/core/shared/widgets/text_form_field/text_form_field.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/enums/buckts.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/home/tabs/work_tab/tabs/worker_tab/logic/production_cubit/production_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecipeDialog extends StatelessWidget {
  final List<StorageItemModel> items;
  final VoidCallback onDone;

  const RecipeDialog({required this.items, required this.onDone, super.key});

  List<StorageItemModel> _itemsOfCard(String itemName) {
    final int cardNumber = StorageHelper.cardNumberOf(itemName);
    return items.where((i) => i.cardNumber == cardNumber).toList();
  }

  List<String> _namesWithItems(List<String> names) =>
      names.where((n) => _itemsOfCard(n).isNotEmpty).toList();

  Widget _fieldRow(BuildContext context, StorageItemModel item, int index) {
    final ProductionCubit cubit = context.read<ProductionCubit>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: Directionality(
            textDirection: .ltr,
            child: SizedBox(
              width: 80,
              height: 25,
              child: CustomTextFormField(
                "",
                centered: true,
                controller: cubit.recipeControllerFor(item.id, index),
                textFontSize: 12,
                keyBoardType: TextInputType.number,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 5,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Icon(Icons.all_inbox, size: 16),
      ],
    );
  }

  Widget _gramRow(BuildContext context, StorageItemModel item) {
    final ProductionCubit cubit = context.read<ProductionCubit>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: Directionality(
            textDirection: .ltr,
            child: SizedBox(
              width: 80,
              height: 25,
              child: CustomTextFormField(
                "",
                centered: true,
                controller: cubit.gramControllerFor(item.id),
                textFontSize: 12,
                keyBoardType: TextInputType.number,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 5,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 16,
          child: Center(
            child: Text(
              "g".tr(),
              style: TextStyle(
                fontSize:context.locale.languageCode=="ar"?13: 12,
                color: Colors.amber,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cardShell(
      BuildContext context,
      StorageItemModel item,
      bool isAr, {
        required bool dark,
        required Widget Function(int index) rowBuilder,
      }) {
    final List<PackingModel> packings = item.packings;
    final bool showGram = context.read<ProductionCubit>().hasGramStock(item);
    return GlassCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      radius: 30,
      otherRadius: 30,
      dark: dark,
      child: Directionality(
        textDirection: isAr ? .rtl : .ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 25,
              height: 25,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: ThemingColors.primaryColor.withAlpha(
                  (0.3 * 255).toInt(),
                ),
                borderRadius: isAr
                    ? const BorderRadius.only(
                  topRight: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                  topLeft: Radius.circular(5),
                  bottomLeft: Radius.circular(5),
                )
                    : const BorderRadius.only(
                  topLeft: Radius.circular(50),
                  bottomLeft: Radius.circular(50),
                  topRight: Radius.circular(5),
                  bottomRight: Radius.circular(5),
                ),
              ),
              child: SupabaseImageProvider(
                filePath: Buckets.itemsImages,
                fileName: item.id,
                loadingIconSize: 14,
                iconSize: 14,
                addIconSize: 18,
                cacheWidth: 75,
                cacheHeight: 75,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isAr ? item.nameAr : item.nameEn,
                style: TextStyle(fontSize: isAr ? 12 : 11),
              ),
            ),
            const SizedBox(width: 15),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: packings.length + (showGram ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (_, index) => Padding(
                  padding: isAr
                      ? const EdgeInsets.only(left: 5)
                      : const EdgeInsets.only(right: 5),
                  child: index == packings.length
                      ? _gramRow(context, item)
                      : rowBuilder(index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemCard(BuildContext context, StorageItemModel item, bool isAr) {
    return _cardShell(
      context,
      item,
      isAr,
      dark: false,
      rowBuilder: (index) => _fieldRow(context, item, index),
    );
  }

  Widget _pillCard(BuildContext context, StorageItemModel item, bool isAr) {
    final ProductionCubit cubit = context.read<ProductionCubit>();
    return _cardShell(
      context,
      item,
      isAr,
      dark: !cubit.isItemFilled(item),
      rowBuilder: (index) => _fieldRow(context, item, index),
    );
  }

  Widget _pill(BuildContext context, bool isAr) {
    final ProductionCubit cubit = context.read<ProductionCubit>();
    return ValueListenableBuilder<int>(
      valueListenable: cubit.recipeTick,
      builder: (ctx, _, _) {
        final List<StorageItemModel> pillItems = items
            .where(cubit.isInRecipePill)
            .toList();
        return Container(
          width: double.infinity,
          height: 210,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: context.isDark
                ? ThemingColors.black.withAlpha((0.7 * 255).toInt())
                : ThemingColors.white.withAlpha((0.7 * 255).toInt()),
            border: Border.all(
              width: 1,
              color: context.isDark
                  ? ThemingColors.white.withAlpha((0.2 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
            ),
          ),
          child: pillItems.isEmpty
              ? Center(
            child: Text(
              "noData".tr(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: context.isDark
                    ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                    : ThemingColors.black.withAlpha((0.4 * 255).toInt()),
              ),
            ),
          )
              : ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: pillItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (_, index) => KeyedSubtree(
              key: ValueKey(pillItems[index].id),
              child: _pillCard(context, pillItems[index], isAr),
            ),
          ),
        );
      },
    );
  }

  Widget _cardTile(BuildContext context, String itemName, bool isAr) {
    final ProductionCubit cubit = context.read<ProductionCubit>();
    final List<StorageItemModel> cardItems = _itemsOfCard(itemName);
    final Color collapsedColor = context.isDark
        ? ThemingColors.white
        : ThemingColors.black;
    final Color expandedColor = collapsedColor.withAlpha((0.4 * 255).toInt());
    return ExpansionTile(
      initiallyExpanded: cubit.isAnyFilled(cardItems),
      splashColor: Colors.transparent,
      iconColor: context.isDark
          ? ThemingColors.white.withAlpha((0.3 * 255).toInt())
          : ThemingColors.black.withAlpha((0.4 * 255).toInt()),
      collapsedIconColor: collapsedColor,
      textColor: expandedColor,
      collapsedTextColor: collapsedColor,
      shape: RoundedRectangleBorder(side: BorderSide.none),
      controlAffinity: ListTileControlAffinity.leading,
      tilePadding: isAr
          ? const EdgeInsets.only(right: 50)
          : const EdgeInsets.only(left: 50),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 5),
      title: Row(
        children: [
          Flexible(
            child: Text(
              itemName.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: isAr ? 13 : 12),
            ),
          ),
        ],
      ),
      children: [
        for (final cardItem in cardItems)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _itemCard(context, cardItem, isAr),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = context.locale.languageCode == "ar";
    final ProductionCubit cubit = context.read<ProductionCubit>();
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: AlertDialog(
        titlePadding: const EdgeInsets.only(left: 15, right: 15, top: 15),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 15,
        ),
        actionsPadding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(
            width: 0.3,
            color: context.isDark
                ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
          ),
        ),
        backgroundColor: context.isDark
            ? ThemingColors.black.withAlpha((0.8 * 255).toInt())
            : ThemingColors.white.withAlpha((0.8 * 255).toInt()),
        title: Text(
          "recipe".tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20),
        ),
        content: Directionality(
          textDirection: isAr ? .rtl : .ltr,
          child: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _pill(context, isAr),
                const SizedBox(height: 20),
                Text(
                  "storage".tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final group in StorageHelper.groups.where(
                              (g) => _namesWithItems(g.items).isNotEmpty,
                        ))
                          ExpansionTile(
                            initiallyExpanded: cubit.isAnyFilled(
                              items.where(
                                    (i) => group.items.any(
                                      (name) =>
                                  StorageHelper.cardNumberOf(name) ==
                                      i.cardNumber,
                                ),
                              ),
                            ),
                            splashColor: Colors.transparent,
                            iconColor: ThemingColors.primaryColor.withAlpha(
                              (0.3 * 255).toInt(),
                            ),
                            collapsedIconColor: ThemingColors.primaryColor,
                            textColor: Colors.blueGrey.withAlpha(
                              (0.4 * 255).toInt(),
                            ),
                            collapsedTextColor: Colors.blueGrey,
                            shape: RoundedRectangleBorder(side: BorderSide.none),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Row(
                              textDirection: isAr ? .rtl : .ltr,
                              children: [
                                Flexible(
                                  child: Text(
                                    group.title.tr(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            children: [
                              for (final itemName in _namesWithItems(group.items))
                                _cardTile(context, itemName, isAr),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: cubit.recipeTick,
            builder: (ctx, _, _) {
              final bool canDone = cubit.isAnyFilled(items);
              final Widget cancel = InkWell(
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () => Navigator.pop(context),
                child: GlassCard(
                  margin: EdgeInsets.zero,
                  padding: canDone
                      ? const EdgeInsets.symmetric(vertical: 2, horizontal: 10)
                      : const EdgeInsets.symmetric(vertical: 2),
                  child: const Center(
                    child: Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: ThemingColors.primaryColor,
                    ),
                  ),
                ),
              );
              return Row(
                children: [
                  canDone ? cancel : Expanded(child: cancel),
                  if (canDone) const SizedBox(width: 20),
                  if (canDone)
                    Expanded(
                      child: InkWell(
                        hoverColor: Colors.transparent,
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onTap: () {
                          onDone();
                          Navigator.pop(context);
                        },
                        child: GlassCard(
                          margin: EdgeInsets.zero,
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: const Center(
                            child: Icon(
                              Icons.done,
                              size: 18,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}