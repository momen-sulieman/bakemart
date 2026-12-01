import 'dart:ui' as ui;

import 'package:bakemart/core/shared/models/packing_model.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/widgets/transparent_button/transparent_button.dart';
import 'package:bakemart/core/utils/extensions/string_extension.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wheel_picker/wheel_picker.dart';

import '../../../../features/home/tabs/home_tab/ui/widgets/scroll_arrow.dart';
import '../../../dependency_injection/dependency_injection.dart';
import '../../../utils/enums/buckts.dart';
import '../../cubits/scroll_cubit/scroll_cubit.dart';
import '../../models/storage_helper.dart';
import '../../models/storage_model.dart';
import '../glass_card/glass_card.dart';
import '../../../theming/theming_colors.dart';
import '../../../utils/extensions/context_extensions.dart';
import '../../../../features/home/tabs/bakery_tab/tabs/bakery_storage/logic/storage_cubit/storage_cubit.dart';
import '../../../../features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import '../item_image/item_image.dart';
import '../supabase_image/ui/supabase_image.dart';
import '../text_form_field/text_form_field.dart';

class StorageItemCard extends StatelessWidget {
  final StorageModel? storage;
  final List<StorageModel>? storages;
  final String itemName;
  final bool? myStorage;

  const StorageItemCard.myStorage({
    required StorageModel this.storage,
    required this.itemName,
    this.myStorage = true,
    super.key,
  }) : storages = null;

  const StorageItemCard.market({
    required List<StorageModel> this.storages,
    required this.itemName,
    this.myStorage = false,
    super.key,
  }) : storage = null;

  const StorageItemCard.myShop({
    required StorageModel this.storage,
    required this.itemName,
    this.myStorage = false,
    super.key,
  }) : storages = null;

  bool get _isMarket => storages != null;

  bool get _isMyShop => storage != null;

  bool get _isMyStorage => myStorage ?? false;

  bool get _isShop => _isMyShop && !_isMyStorage;

  int get _cardNumber => StorageHelper.cardNumberOf(itemName);

  List<StorageItemModel> _itemsOf(StorageModel s) =>
      (s.items).where((i) => i.cardNumber == _cardNumber).toList();

  List<StorageItemModel> get _items =>
      storage == null ? <StorageItemModel>[] : _itemsOf(storage!);

  List<StorageModel> get _suppliers => storages == null
      ? <StorageModel>[]
      : storages!.where((s) => _itemsOf(s).isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    final String imagePath = StorageHelper.getItemImage(itemName);
    final itemPicture = DecorationImage(
      image: AssetImage(imagePath),
      fit: BoxFit.cover,
    );
    //Todo resolve red concept
    final bool isEnough = true;
    final Color statusColor = (isEnough ? Colors.greenAccent : Colors.redAccent)
        .withAlpha(((context.isDark ? 0.2 : 0.3) * 255).toInt());
    final MarketTabCubit? shopCubit = _isShop
        ? context.read<MarketTabCubit>()
        : null;
    final bool shopEditMode = shopCubit?.editMode ?? false;
    final List<StorageItemModel> displayItems = shopEditMode
        ? shopCubit!.allItems.where((i) => i.cardNumber == _cardNumber).toList()
        : _items;
    final bool isEmpty = _isMarket ? _suppliers.isEmpty : displayItems.isEmpty;
    return GlassCard(
      margin: EdgeInsets.symmetric(horizontal: 10),
      padding: EdgeInsets.zero,
      radius: 50,
      otherRadius: 10,
      responsive: true,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: .start,
            textDirection: context.locale.languageCode == "ar" ? .rtl : .ltr,
            children: [
              SizedBox(
                width: 105,
                child: Column(
                  children: [
                    Container(
                      height: 75,
                      width: 90,
                      margin: EdgeInsets.only(
                        top: 10,
                        left: context.locale.languageCode == "ar" ? 0 : 15,
                        right: context.locale.languageCode == "ar" ? 15 : 0,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: context.locale.languageCode == "ar"
                            ? .only(
                                topLeft: .circular(5),
                                bottomRight: .circular(5),
                                bottomLeft: .circular(35),
                                topRight: .circular(35),
                              )
                            : .only(
                                topLeft: .circular(35),
                                bottomRight: .circular(35),
                                bottomLeft: .circular(5),
                                topRight: .circular(5),
                              ),
                        image: itemPicture,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: .symmetric(vertical: 10, horizontal: 10),
                  child: Text(
                    itemName.tr(),
                    textDirection: context.locale.languageCode == "ar"
                        ? .rtl
                        : .ltr,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontWeight: .bold,
                      fontSize: context.locale.languageCode == "ar" ? 15 : 13,
                    ),
                  ),
                ),
              ),
              if (_isMyStorage)
                InkWell(
                  hoverColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: () => _showAddDialog(
                    context,
                    statusColor,
                    isEnough,
                    itemPicture,
                  ),
                  child: GlassCard(
                    margin: .symmetric(horizontal: 10, vertical: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    radius: 20,
                    otherRadius: 4,
                    responsive: true,
                    child: Icon(
                      Icons.add,
                      size: 20,
                      color: ThemingColors.primaryColor,
                    ),
                  ),
                ),
            ],
          ),
          Expanded(
            child: BlocProvider(
              create: (_) => DependencyInjection.getIt<ScrollCubit>(
                param1: 5,
                param2: Axis.vertical,
              ),
              child: Builder(
                builder: (context) {
                  final scrollCubit = context.read<ScrollCubit>();
                  final Color arrowBackground = context.isDark
                      ? ThemingColors.black
                      : ThemingColors.white;
                  return BlocBuilder<ScrollCubit, ScrollArrows>(
                    builder: (context, arrows) {
                      return Container(
                        width: .infinity,
                        margin: .all(10),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: .only(
                            bottomRight: context.locale.languageCode == "ar"
                                ? .circular(20)
                                : .circular(50),
                            bottomLeft: context.locale.languageCode == "ar"
                                ? .circular(50)
                                : .circular(20),
                            topRight: .circular(20),
                            topLeft: .circular(20),
                          ),
                          border: .all(
                            width: isEnough ? 1 : 3,
                            color: isEnough
                                ? context.isDark
                                      ? ThemingColors.white.withAlpha(
                                          (0.1 * 255).toInt(),
                                        )
                                      : ThemingColors.black.withAlpha(
                                          (0.12 * 255).toInt(),
                                        )
                                : Colors.red.withAlpha((0.2 * 255).toInt()),
                          ),
                          color: context.isDark
                              ? ThemingColors.black.withAlpha(
                                  (0.5 * 255).toInt(),
                                )
                              : ThemingColors.white.withAlpha(
                                  (0.7 * 255).toInt(),
                                ),
                        ),
                        child: isEmpty
                            ? Center(
                                child: Text(
                                  "noData".tr(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: .bold,
                                    color: context.isDark
                                        ? ThemingColors.white.withAlpha(
                                            (0.4 * 255).toInt(),
                                          )
                                        : ThemingColors.black.withAlpha(
                                            (0.4 * 255).toInt(),
                                          ),
                                  ),
                                ),
                              )
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  NotificationListener<
                                    ScrollMetricsNotification
                                  >(
                                    onNotification: (notification) {
                                      scrollCubit.updateFromMetrics(
                                        notification.metrics,
                                      );
                                      return false;
                                    },
                                    child: Padding(
                                      padding: .symmetric(
                                        vertical: 10,
                                        horizontal: 10,
                                      ),
                                      child: _isMyStorage
                                          ? ListView.separated(
                                              controller:
                                                  scrollCubit.controller,
                                              padding: .zero,
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              cacheExtent: 0,
                                              itemBuilder: (_, index) {
                                                final StorageItemModel item =
                                                    _items[index];
                                                final bool isAr =
                                                    context
                                                        .locale
                                                        .languageCode ==
                                                    "ar";
                                                final List<PackingModel>
                                                quantities =
                                                    item.quantity ?? [];
                                                return GlassCard(
                                                  margin: .zero,
                                                  padding: .symmetric(
                                                    horizontal: 10,
                                                    vertical: 7,
                                                  ),
                                                  otherRadius: 30,
                                                  child: Directionality(
                                                    textDirection: isAr
                                                        ? .rtl
                                                        : .ltr,
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Container(
                                                          width: 35,
                                                          height: 35,
                                                          decoration: BoxDecoration(
                                                            color: ThemingColors
                                                                .primaryColor
                                                                .withAlpha(
                                                                  (0.3 * 255)
                                                                      .toInt(),
                                                                ),
                                                            borderRadius: isAr
                                                                ? .only(
                                                                    topRight:
                                                                        .circular(
                                                                          50,
                                                                        ),
                                                                    bottomRight:
                                                                        .circular(
                                                                          50,
                                                                        ),
                                                                    topLeft:
                                                                        .circular(
                                                                          5,
                                                                        ),
                                                                    bottomLeft:
                                                                        .circular(
                                                                          5,
                                                                        ),
                                                                  )
                                                                : .only(
                                                                    topLeft:
                                                                        .circular(
                                                                          50,
                                                                        ),
                                                                    bottomLeft:
                                                                        .circular(
                                                                          50,
                                                                        ),
                                                                    topRight:
                                                                        .circular(
                                                                          5,
                                                                        ),
                                                                    bottomRight:
                                                                        .circular(
                                                                          5,
                                                                        ),
                                                                  ),
                                                          ),
                                                          child: ItemImage(
                                                            bucket: Buckets
                                                                .itemsImages,
                                                            id: item.id,
                                                            iconSize: 15,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        Expanded(
                                                          child: ConstrainedBox(
                                                            constraints:
                                                                const BoxConstraints(
                                                                  minHeight: 35,
                                                                ),
                                                            child: Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .center,
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    isAr
                                                                        ? item.nameAr
                                                                        : item.nameEn,
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        .ellipsis,
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          isAr
                                                                          ? 13
                                                                          : 12,
                                                                    ),
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                  width: 10,
                                                                ),
                                                                Padding(
                                                                  padding: isAr
                                                                      ? .only(
                                                                          left:
                                                                              15,
                                                                        )
                                                                      : .only(
                                                                          right:
                                                                              15,
                                                                        ),
                                                                  child: Column(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .end,
                                                                    children: [
                                                                      for (
                                                                        int i =
                                                                            0;
                                                                        i <
                                                                            quantities.length;
                                                                        i++
                                                                      ) ...[
                                                                        if (i >
                                                                            0)
                                                                          const SizedBox(
                                                                            height:
                                                                                4,
                                                                          ),
                                                                        Row(
                                                                          children: [
                                                                            Text(
                                                                              '${quantities[i].quantity?.toStringAsFixed(0)}',
                                                                              style: const TextStyle(
                                                                                fontSize: 12,
                                                                                fontWeight: .bold,
                                                                              ),
                                                                            ),
                                                                            const SizedBox(
                                                                              width: 10,
                                                                            ),
                                                                            TransparentButton(
                                                                              onTap: () {},
                                                                              buttonWidget: Icon(
                                                                                Icons.all_inbox,
                                                                                size: 12,
                                                                              ),
                                                                              isCircle: true,
                                                                              buttonHorizontalPading: 0,
                                                                              verticalPadding: 0,
                                                                              horizontalPadding: 0,
                                                                              buttonSize: 13,
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                              separatorBuilder: (_, _) =>
                                                  SizedBox(height: 6),
                                              itemCount: _items.length,
                                            )
                                          : _isMyShop
                                          ? ListView.separated(
                                              controller:
                                                  scrollCubit.controller,
                                              padding: .zero,
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              cacheExtent: 0,
                                              itemBuilder: (_, index) {
                                                final StorageItemModel item =
                                                    displayItems[index];
                                                final bool isAr =
                                                    context
                                                        .locale
                                                        .languageCode ==
                                                    "ar";
                                                final List<PackingModel>
                                                packings = item.packings;
                                                final String itemKey =
                                                    '${storage!.branchId}|${item.nameEn}';
                                                return BlocBuilder<
                                                  MarketTabCubit,
                                                  MarketTabState
                                                >(
                                                  builder: (context, _) {
                                                    final MarketTabCubit
                                                    cubit = context
                                                        .read<MarketTabCubit>();
                                                    final bool editMode =
                                                        cubit.editMode;
                                                    return GlassCard(
                                                      margin: .zero,
                                                      padding: .symmetric(
                                                        horizontal: 10,
                                                        vertical: 7,
                                                      ),
                                                      otherRadius: 30,
                                                      child: Directionality(
                                                        textDirection: isAr
                                                            ? .rtl
                                                            : .ltr,
                                                        child: Row(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            if (editMode) ...[
                                                              SizedBox(
                                                                height: 20,
                                                                width: 25,
                                                                child: Center(
                                                                  child: Transform.scale(
                                                                    scale: 0.5,
                                                                    child: Switch(
                                                                      activeThumbColor:
                                                                          context
                                                                              .isDark
                                                                          ? ThemingColors.darkGrey
                                                                          : ThemingColors.lightGrey,
                                                                      activeTrackColor:
                                                                          ThemingColors
                                                                              .primaryColor,
                                                                      inactiveThumbColor:
                                                                          context
                                                                              .isDark
                                                                          ? ThemingColors.darkGrey
                                                                          : ThemingColors.darkGrey.withAlpha(
                                                                              (0.2 *
                                                                                      255)
                                                                                  .toInt(),
                                                                            ),
                                                                      inactiveTrackColor:
                                                                          context
                                                                              .isDark
                                                                          ? ThemingColors.lightGrey.withAlpha(
                                                                              (0.4 *
                                                                                      255)
                                                                                  .toInt(),
                                                                            )
                                                                          : ThemingColors.darkGrey.withAlpha(
                                                                              (0.02 *
                                                                                      255)
                                                                                  .toInt(),
                                                                            ),
                                                                      materialTapTargetSize:
                                                                          MaterialTapTargetSize
                                                                              .shrinkWrap,
                                                                      value: cubit.isItemSelected(
                                                                        storage!
                                                                            .branchId,
                                                                        item.id,
                                                                      ),
                                                                      onChanged: (value) {
                                                                        if (value) {
                                                                          cubit.addItemToStorage(
                                                                            storage!.branchId,
                                                                            item,
                                                                          );
                                                                        } else {
                                                                          cubit.removeItemFromStorage(
                                                                            storage!.branchId,
                                                                            item.id,
                                                                          );
                                                                        }
                                                                      },
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                width: 10,
                                                              ),
                                                            ],
                                                            Container(
                                                              width: 35,
                                                              height: 35,
                                                              decoration: BoxDecoration(
                                                                color: ThemingColors
                                                                    .primaryColor
                                                                    .withAlpha(
                                                                      (0.3 * 255)
                                                                          .toInt(),
                                                                    ),
                                                                borderRadius:
                                                                    isAr
                                                                    ? .only(
                                                                        topRight:
                                                                            .circular(
                                                                              50,
                                                                            ),
                                                                        bottomRight:
                                                                            .circular(
                                                                              50,
                                                                            ),
                                                                        topLeft:
                                                                            .circular(
                                                                              5,
                                                                            ),
                                                                        bottomLeft:
                                                                            .circular(
                                                                              5,
                                                                            ),
                                                                      )
                                                                    : .only(
                                                                        topLeft:
                                                                            .circular(
                                                                              50,
                                                                            ),
                                                                        bottomLeft:
                                                                            .circular(
                                                                              50,
                                                                            ),
                                                                        topRight:
                                                                            .circular(
                                                                              5,
                                                                            ),
                                                                        bottomRight:
                                                                            .circular(
                                                                              5,
                                                                            ),
                                                                      ),
                                                              ),
                                                              child: ItemImage(
                                                                bucket: Buckets
                                                                    .itemsImages,
                                                                id: item.id,
                                                                iconSize: 15,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              width: 10,
                                                            ),
                                                            Expanded(
                                                              child: ConstrainedBox(
                                                                constraints:
                                                                    const BoxConstraints(
                                                                      minHeight:
                                                                          35,
                                                                    ),
                                                                child: Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    Expanded(
                                                                      child: Text(
                                                                        isAr
                                                                            ? item.nameAr
                                                                            : item.nameEn,
                                                                        maxLines:
                                                                            1,
                                                                        overflow:
                                                                            .ellipsis,
                                                                        style: TextStyle(
                                                                          fontSize:
                                                                              isAr
                                                                              ? 13
                                                                              : 12,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    const SizedBox(
                                                                      width: 10,
                                                                    ),
                                                                    Padding(
                                                                      padding:
                                                                          isAr
                                                                          ? .only(
                                                                              left: 5,
                                                                            )
                                                                          : .only(
                                                                              right: 5,
                                                                            ),
                                                                      child: Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.end,
                                                                        children: [
                                                                          for (
                                                                            int
                                                                            i = 0;
                                                                            i <
                                                                                packings.length;
                                                                            i++
                                                                          ) ...[
                                                                            if (i >
                                                                                0)
                                                                              const SizedBox(
                                                                                height: 5,
                                                                              ),
                                                                            Row(
                                                                              children: [
                                                                                editMode
                                                                                    ? SizedBox(
                                                                                        width: 70,
                                                                                        height: 25,
                                                                                        child: CustomTextFormField(
                                                                                          "price",
                                                                                          controller: cubit.packingControllerFor(
                                                                                            '$itemKey|$i',
                                                                                          ),
                                                                                          labelInvisible: true,
                                                                                          textFontSize: 12,
                                                                                          keyBoardType: TextInputType.number,
                                                                                          isDense: true,
                                                                                          contentPadding: const EdgeInsets.symmetric(
                                                                                            horizontal: 5,
                                                                                            vertical: 5,
                                                                                          ),
                                                                                        ),
                                                                                      )
                                                                                    : const Text(
                                                                                        "",
                                                                                        style: TextStyle(
                                                                                          fontSize: 12,
                                                                                          fontWeight: .bold,
                                                                                        ),
                                                                                      ),
                                                                                const SizedBox(
                                                                                  width: 10,
                                                                                ),
                                                                                TransparentButton(
                                                                                  onTap: () {},
                                                                                  buttonWidget: Icon(
                                                                                    Icons.all_inbox,
                                                                                    size: 12,
                                                                                  ),
                                                                                  isCircle: true,
                                                                                  buttonHorizontalPading: 0,
                                                                                  verticalPadding: 0,
                                                                                  horizontalPadding: 0,
                                                                                  buttonSize: 15,
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },
                                              separatorBuilder: (_, _) =>
                                                  SizedBox(height: 6),
                                              itemCount: displayItems.length,
                                            )
                                          : ListView.separated(
                                              controller:
                                                  scrollCubit.controller,
                                              padding: .zero,
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              itemBuilder: (_, index) {
                                                final StorageModel supplier =
                                                    _suppliers[index];
                                                final bool isAr =
                                                    context
                                                        .locale
                                                        .languageCode ==
                                                    "ar";
                                                return GlassCard(
                                                  margin: .zero,
                                                  padding: .symmetric(
                                                    horizontal: 10,
                                                    vertical: 7,
                                                  ),
                                                  otherRadius: 30,
                                                  child: Directionality(
                                                    textDirection: isAr
                                                        ? .rtl
                                                        : .ltr,
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Container(
                                                          width: 35,
                                                          height: 35,
                                                          clipBehavior:
                                                              Clip.antiAlias,
                                                          decoration: BoxDecoration(
                                                            color: ThemingColors
                                                                .primaryColor
                                                                .withAlpha(
                                                                  (0.3 * 255)
                                                                      .toInt(),
                                                                ),
                                                            borderRadius: isAr
                                                                ? .only(
                                                                    topRight:
                                                                        .circular(
                                                                          50,
                                                                        ),
                                                                    bottomRight:
                                                                        .circular(
                                                                          50,
                                                                        ),
                                                                    topLeft:
                                                                        .circular(
                                                                          5,
                                                                        ),
                                                                    bottomLeft:
                                                                        .circular(
                                                                          5,
                                                                        ),
                                                                  )
                                                                : .only(
                                                                    topLeft:
                                                                        .circular(
                                                                          50,
                                                                        ),
                                                                    bottomLeft:
                                                                        .circular(
                                                                          50,
                                                                        ),
                                                                    topRight:
                                                                        .circular(
                                                                          5,
                                                                        ),
                                                                    bottomRight:
                                                                        .circular(
                                                                          5,
                                                                        ),
                                                                  ),
                                                          ),
                                                          child: SupabaseImageProvider(
                                                            filePath: Buckets
                                                                .marketsImages,
                                                            fileName: supplier
                                                                .ownerId,
                                                            person: true,
                                                            loadingIconSize: 18,
                                                            iconSize: 18,
                                                            addIconSize: 18,
                                                            cacheWidth: 75,
                                                            cacheHeight: 75,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        Expanded(
                                                          child: Text(
                                                            supplier.storageName ??
                                                                '',
                                                            maxLines: 1,
                                                            overflow: .ellipsis,
                                                            style: TextStyle(
                                                              fontSize: isAr
                                                                  ? 13
                                                                  : 12,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                              separatorBuilder: (_, _) =>
                                                  SizedBox(height: 6),
                                              itemCount: _suppliers.length,
                                            ),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.topCenter,
                                    child: ScrollArrow(
                                      visible: arrows.start,
                                      icon: Icons.keyboard_arrow_up,
                                      onTap: scrollCubit.scrollBackward,
                                      backgroundColor: arrowBackground,
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: ScrollArrow(
                                      visible: arrows.end,
                                      icon: Icons.keyboard_arrow_down,
                                      onTap: scrollCubit.scrollForward,
                                      backgroundColor: arrowBackground,
                                    ),
                                  ),
                                ],
                              ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(
    BuildContext context,
    Color statusColor,
    bool isGreen,
    DecorationImage itemPicture,
  ) {
    final MarketTabCubit? marketCubit = _isShop
        ? context.read<MarketTabCubit>()
        : null;
    final StorageCubit? storageCubit = _isShop
        ? null
        : context.read<StorageCubit>();

    final List<StorageItemModel> cardItems =
        (storageCubit?.allItems ?? <StorageItemModel>[])
            .where((i) => i.cardNumber == _cardNumber)
            .toList();
    final int initialItemIndex = cardItems.length >= 3 ? 1 : 0;
    final ValueNotifier<int> selectedItemIndex = ValueNotifier<int>(
      initialItemIndex,
    );
    final ValueNotifier<bool> inputValidity = ValueNotifier<bool>(false);
    final TextEditingController inputController = TextEditingController(
      text: "0",
    );
    final WheelPickerController itemsController = WheelPickerController(
      itemCount: cardItems.isEmpty ? 1 : cardItems.length,
      initialIndex: initialItemIndex,
    );
    bool textValid = false;
    int selectedPackingIndex = 0;

    List<PackingModel> selectedPackings() => cardItems.isEmpty
        ? <PackingModel>[]
        : cardItems[selectedItemIndex.value].packings;

    WheelPickerController buildUnitController(int itemIndex) {
      final int count = cardItems.isEmpty
          ? 0
          : cardItems[itemIndex].packings.length;
      return WheelPickerController(
        itemCount: count == 0 ? 1 : count,
        initialIndex: 0,
      );
    }

    WheelPickerController unitController = buildUnitController(
      initialItemIndex,
    );

    void refreshValidity() {
      inputValidity.value = textValid && selectedPackings().isNotEmpty;
    }

    void onConfirm(double amount) {
      final List<PackingModel> packings = selectedPackings();
      if (packings.isEmpty) return;
      storageCubit!.addToStorage(
        item: cardItems[selectedItemIndex.value],
        packing: packings[selectedPackingIndex],
        amount: amount,
      );
    }

    showModalBottomSheet(
      context: context,
      barrierColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (modalContext) {
        final double keyboardHeight = MediaQuery.of(
          modalContext,
        ).viewInsets.bottom;
        return ValueListenableBuilder<bool>(
          valueListenable: inputValidity,
          builder: (context, isValid, _) {
            return AnimatedPadding(
              duration: const Duration(milliseconds: 100),
              curve: Curves.decelerate,
              padding: EdgeInsets.only(bottom: keyboardHeight),
              child: SingleChildScrollView(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaY: 20, sigmaX: 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(
                      bottom: 40,
                      left: 20,
                      right: 20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border(
                        top: BorderSide(color: statusColor, width: 4),
                      ),
                      color: context.isDark
                          ? ThemingColors.black.withAlpha((0.2 * 255).toInt())
                          : ThemingColors.white.withAlpha((0.2 * 255).toInt()),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 70,
                          margin: const EdgeInsets.symmetric(vertical: 15),
                          padding: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: statusColor,
                          ),
                        ),
                        Container(
                          height: 110,
                          width: MediaQuery.of(context).size.width * 0.36,
                          margin: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 15,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(30),
                              bottomRight: Radius.circular(30),
                            ),
                            image: itemPicture,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: GlassCard(
                                margin: EdgeInsets.zero,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 5,
                                  horizontal: 30,
                                ),
                                green: isGreen,
                                orange: !isGreen,
                                child: Text(
                                  itemName.tr(),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: cardItems.isEmpty ? 40 : 20),
                        if (cardItems.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(15),
                            width: 300,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              color: context.isDark
                                  ? ThemingColors.black.withAlpha(
                                      (0.5 * 255).toInt(),
                                    )
                                  : ThemingColors.black.withAlpha(
                                      (0.08 * 255).toInt(),
                                    ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.arrow_right,
                                  size: 22,
                                  color: ThemingColors.primaryColor,
                                ),
                                Expanded(
                                  child: Container(
                                    height: 155,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        width: 1,
                                        color: context.isDark
                                            ? ThemingColors.white.withAlpha(
                                                (0.15 * 255).toInt(),
                                              )
                                            : ThemingColors.black.withAlpha(
                                                (0.15 * 255).toInt(),
                                              ),
                                      ),
                                      color: context.isDark
                                          ? ThemingColors.black.withAlpha(
                                              (0.5 * 255).toInt(),
                                            )
                                          : ThemingColors.white.withAlpha(
                                              (0.5 * 255).toInt(),
                                            ),
                                    ),
                                    child: WheelPicker(
                                      looping: false,
                                      controller: itemsController,
                                      style: WheelPickerStyle(
                                        itemExtent: 50,
                                        surroundingOpacity: context.isDark
                                            ? 0.4
                                            : 0.5,
                                        diameterRatio: 20,
                                      ),
                                      onIndexChanged: (index, _) {
                                        selectedPackingIndex = 0;
                                        unitController = buildUnitController(
                                          index,
                                        );
                                        selectedItemIndex.value = index;
                                        refreshValidity();
                                      },
                                      builder: (context, index) => Center(
                                        child: GlassCard(
                                          margin: .symmetric(horizontal: 7),
                                          padding: .symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          otherRadius: 30,
                                          child: Directionality(
                                            textDirection:
                                                context.locale.languageCode ==
                                                    "ar"
                                                ? .rtl
                                                : .ltr,
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width: 30,
                                                  height: 30,
                                                  decoration: BoxDecoration(
                                                    color: ThemingColors
                                                        .primaryColor
                                                        .withAlpha(
                                                          (0.3 * 255).toInt(),
                                                        ),
                                                    borderRadius:
                                                        context
                                                                .locale
                                                                .languageCode ==
                                                            "ar"
                                                        ? .only(
                                                            topRight: .circular(
                                                              50,
                                                            ),
                                                            bottomRight:
                                                                .circular(50),
                                                            topLeft: .circular(
                                                              5,
                                                            ),
                                                            bottomLeft:
                                                                .circular(5),
                                                          )
                                                        : .only(
                                                            topLeft: .circular(
                                                              50,
                                                            ),
                                                            bottomLeft:
                                                                .circular(50),
                                                            topRight: .circular(
                                                              5,
                                                            ),
                                                            bottomRight:
                                                                .circular(5),
                                                          ),
                                                  ),
                                                  child: ItemImage(
                                                    bucket: Buckets.itemsImages,
                                                    id: cardItems[index].id,
                                                    iconSize: 15,
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: ConstrainedBox(
                                                    constraints:
                                                        const BoxConstraints(
                                                          minHeight: 35,
                                                        ),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            context
                                                                        .locale
                                                                        .languageCode ==
                                                                    "ar"
                                                                ? cardItems[index]
                                                                      .nameAr
                                                                : cardItems[index]
                                                                      .nameEn,
                                                            maxLines: 1,
                                                            overflow: .ellipsis,
                                                            style: TextStyle(
                                                              fontSize:
                                                                  context
                                                                          .locale
                                                                          .languageCode ==
                                                                      "ar"
                                                                  ? 13
                                                                  : 12,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_left,
                                  size: 22,
                                  color: ThemingColors.primaryColor,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        Container(
                          padding: const EdgeInsets.all(15),
                          width: 300,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            color: context.isDark
                                ? ThemingColors.black.withAlpha(
                                    (0.5 * 255).toInt(),
                                  )
                                : ThemingColors.black.withAlpha(
                                    (0.08 * 255).toInt(),
                                  ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Spacer(),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 60,
                                child: TextFormField(
                                  controller: inputController,
                                  cursorHeight: 12,
                                  cursorColor: context.isDark
                                      ? ThemingColors.white.withAlpha(
                                          (0.35 * 255).toInt(),
                                        )
                                      : ThemingColors.black.withAlpha(
                                          (0.35 * 255).toInt(),
                                        ),
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 13),
                                  onTap: () {
                                    inputController.clear();
                                    textValid = false;
                                    refreshValidity();
                                  },
                                  onChanged: (text) {
                                    final double? input = double.tryParse(
                                      text.toEnglishDigits(),
                                    );
                                    textValid = input != null && input > 0;
                                    refreshValidity();
                                  },
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    filled: true,
                                    fillColor: context.isDark
                                        ? ThemingColors.black.withAlpha(
                                            (0.5 * 255).toInt(),
                                          )
                                        : ThemingColors.white.withAlpha(
                                            (0.5 * 255).toInt(),
                                          ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: context.isDark
                                            ? ThemingColors.white.withAlpha(
                                                (0.35 * 255).toInt(),
                                              )
                                            : ThemingColors.black.withAlpha(
                                                (0.35 * 255).toInt(),
                                              ),
                                        width: 1,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: context.isDark
                                            ? ThemingColors.white.withAlpha(
                                                (0.15 * 255).toInt(),
                                              )
                                            : ThemingColors.black.withAlpha(
                                                (0.15 * 255).toInt(),
                                              ),
                                        width: 1,
                                      ),
                                    ),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_right,
                                size: 22,
                                color: ThemingColors.primaryColor,
                              ),
                              ValueListenableBuilder<int>(
                                valueListenable: selectedItemIndex,
                                builder: (context, itemIndex, _) {
                                  final List<PackingModel> packings =
                                      selectedPackings();
                                  return Container(
                                    key: ValueKey(itemIndex),
                                    height: 65,
                                    width: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      border: Border.all(
                                        width: 1,
                                        color: context.isDark
                                            ? ThemingColors.white.withAlpha(
                                                (0.15 * 255).toInt(),
                                              )
                                            : ThemingColors.black.withAlpha(
                                                (0.15 * 255).toInt(),
                                              ),
                                      ),
                                      color: context.isDark
                                          ? ThemingColors.black.withAlpha(
                                              (0.5 * 255).toInt(),
                                            )
                                          : ThemingColors.white.withAlpha(
                                              (0.5 * 255).toInt(),
                                            ),
                                    ),
                                    child: packings.isEmpty
                                        ? const SizedBox.shrink()
                                        : WheelPicker(
                                            looping: false,
                                            controller: unitController,
                                            style: WheelPickerStyle(
                                              itemExtent: 20,
                                              surroundingOpacity: context.isDark
                                                  ? 0.4
                                                  : 0.35,
                                              diameterRatio: 20,
                                            ),
                                            onIndexChanged: (index, _) {
                                              selectedPackingIndex = index;
                                            },
                                            builder: (context, index) => Center(
                                              child: Text(
                                                packings[index].biggerUnit.tr(),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize:
                                                      context
                                                              .locale
                                                              .languageCode ==
                                                          "ar"
                                                      ? 13
                                                      : 12,
                                                ),
                                              ),
                                            ),
                                          ),
                                  );
                                },
                              ),
                              Icon(
                                Icons.arrow_left,
                                size: 22,
                                color: ThemingColors.primaryColor,
                              ),
                              Spacer(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: 300,
                          child: Row(
                            children: [
                              isValid
                                  ? InkWell(
                                      onTap: () => Navigator.pop(modalContext),
                                      child: const GlassCard(
                                        margin: EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          vertical: 2,
                                          horizontal: 10,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          size: 18,
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    )
                                  : Expanded(
                                      child: InkWell(
                                        onTap: () =>
                                            Navigator.pop(modalContext),
                                        child: const GlassCard(
                                          margin: EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            vertical: 2,
                                            horizontal: 10,
                                          ),
                                          child: Icon(
                                            Icons.arrow_downward,
                                            size: 18,
                                            color: ThemingColors.primaryColor,
                                          ),
                                        ),
                                      ),
                                    ),
                              if (isValid)
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      final double input =
                                          double.tryParse(
                                            inputController.text
                                                .toEnglishDigits(),
                                          ) ??
                                          0;
                                      onConfirm(input);
                                      Navigator.pop(modalContext);
                                    },
                                    child: const GlassCard(
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Icon(
                                        Icons.done,
                                        size: 18,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
