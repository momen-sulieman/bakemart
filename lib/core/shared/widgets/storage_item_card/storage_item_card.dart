import 'dart:ui' as ui;

import 'package:bakemart/core/shared/models/packing_model.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/widgets/text_form_field/text_form_field.dart';
import 'package:bakemart/core/shared/widgets/transparent_button/transparent_button.dart';
import 'package:bakemart/core/utils/extensions/string_extension.dart';
import 'package:bakemart/features/home/tabs/bakery_tab/tabs/bakery_storage/logic/unit_cubit/unit_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:wheel_picker/wheel_picker.dart';

import '../../../../features/home/tabs/home_tab/ui/widgets/scroll_arrow.dart';
import '../../../dependency_injection/dependency_injection.dart';
import '../../../utils/enums/buckts.dart';
import '../../cubits/scroll_cubit/scroll_cubit.dart';
import '../../cubits/search_cubit/search_cubit.dart';
import '../../models/storage_helper.dart';
import '../../models/storage_model.dart';
import '../card_search_menu/card_search_menu.dart';
import '../glass_card/glass_card.dart';
import '../items_search/items_search.dart';
import '../unit_wheel/unit_wheel.dart';
import '../../../theming/theming_colors.dart';
import '../../../utils/extensions/context_extensions.dart';
import '../../../../features/home/tabs/bakery_tab/tabs/bakery_storage/logic/storage_cubit/storage_cubit.dart';
import '../../../../features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import '../item_image/item_image.dart';

class StorageItemCard extends StatelessWidget {
  final StorageModel? storage;
  final String itemName;
  final bool? myStorage, wide;
  final double unitFactor;
  final String unitLabel;
  final bool deficitOnly;
  final bool addMode;

  const StorageItemCard.myStorage({
    required StorageModel this.storage,
    required this.itemName,
    this.myStorage = true,
    this.wide = false,
    this.unitFactor = 1000,
    this.unitLabel = '',
    this.deficitOnly = false,
    this.addMode = false,
    super.key,
  });

  const StorageItemCard.myShop({
    required StorageModel this.storage,
    required this.itemName,
    this.myStorage = false,
    this.wide = false,
    super.key,
  }) : unitFactor = 1000,
        unitLabel = '',
        deficitOnly = false,
        addMode = false;

  bool get _isMyShop => storage != null;

  bool get _isMyStorage => myStorage ?? false;

  bool get _isShop => _isMyShop && !_isMyStorage;

  int get _cardNumber => StorageHelper.cardNumberOf(itemName);

  List<StorageItemModel> _itemsOf(StorageModel s) =>
      (s.items).where((i) => i.cardNumber == _cardNumber).toList();

  bool _hasStock(StorageItemModel i) =>
      (i.quantity ?? <PackingModel>[]).any((p) => (p.quantity ?? 0) > 0);

  List<StorageItemModel> get _items {
    if (storage == null) return <StorageItemModel>[];
    final List<StorageItemModel> items = _itemsOf(storage!);
    if (!_isMyStorage) return items;
    if (deficitOnly) return items.where(StorageCubit.itemHasDeficit).toList();
    return items.where(_hasStock).toList();
  }

  String _formatGramNumber(double grams, double factor) {
    final double v = grams / factor;
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  }

  String _formatGrams(double grams, double factor, String label) =>
      '${_formatGramNumber(grams, factor)} $label';

  Widget _itemImage(StorageItemModel item, bool isAr) {
    return Container(
      width: 35,
      height: 35,
      decoration: BoxDecoration(
        color: ThemingColors.primaryColor.withAlpha((0.3 * 255).toInt()),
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
      child: ItemImage(
        bucket: Buckets.itemsImages,
        id: item.id,
        iconSize: 15,
      ),
    );
  }

  Widget _pricePill(BuildContext context, double? price) {
    final String text = price == null
        ? '-'
        : (price % 1 == 0 ? price.toInt().toString() : price.toStringAsFixed(2));
    return Container(
      width: 80,
      height: 25,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: context.isDark ? ThemingColors.darkGrey : ThemingColors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          width: 1,
          color: ThemingColors.white.withAlpha((0.2 * 255).toInt()),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _shopPriceField({
    required BuildContext context,
    required MarketTabCubit cubit,
    required bool editMode,
    required StorageItemModel item,
    required int index,
  }) {
    final String branchId = storage!.branchId;
    final bool enabled = editMode && cubit.isItemSelected(branchId, item.id);
    if (enabled) {
      return SizedBox(
        width: 80,
        height: 25,
        child: CustomTextFormField(
          "",
          contentPadding: .all(0),
          textFontSize: 11,
          bold: true,
          centered: true,
          controller: cubit.shopPriceController(branchId, item, index),
          keyBoardType: TextInputType.number,
          onChanged: (text) => cubit.shopPriceEdited(
            branchId: branchId,
            item: item,
            index: index,
            text: text,
          ),
        ),
      );
    }
    return _pricePill(context, cubit.shopPrice(branchId, item, index));
  }

  Widget _shopSwitch(
      BuildContext context,
      MarketTabCubit cubit,
      StorageItemModel item,
      ) {
    final String branchId = storage!.branchId;
    final bool selected = cubit.isItemSelected(branchId, item.id);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (selected) {
          cubit.removeItemFromStorage(branchId, item.id);
        } else {
          cubit.addItemToStorage(branchId, item);
        }
      },
      child: SizedBox(
        width: 40,
        height: 35,
        child: Center(
          child: IgnorePointer(
            child: Transform.scale(
              scale: 0.5,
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
                value: selected,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<StorageItemModel> _shopItems(MarketTabCubit cubit, bool editMode) {
    final List<StorageItemModel> all = cubit.allItems
        .where((i) => i.cardNumber == _cardNumber)
        .toList();
    if (editMode) return all;
    final Map<String, StorageItemModel> own = {
      for (final StorageItemModel i in _itemsOf(storage!)) i.id: i,
    };
    final Set<String> knownIds = all.map((i) => i.id).toSet();
    return [
      for (final StorageItemModel i in all)
        if (own.containsKey(i.id)) own[i.id]!,
      ...own.values.where((i) => !knownIds.contains(i.id)),
    ];
  }

  List<StorageItemModel> _dialogItems(
      MarketTabCubit? shopCubit,
      String card, {
        StorageModel? source,
        bool editing = false,
      }) {
    final int number = StorageHelper.cardNumberOf(card);
    final List<StorageItemModel> own = (source ?? storage!).items
        .where((i) => i.cardNumber == number)
        .toList();
    if (_isShop) {
      final List<StorageItemModel> all = shopCubit!.allItems
          .where((i) => i.cardNumber == number)
          .toList();
      if (editing) return all;
      final Map<String, StorageItemModel> ownById = {
        for (final StorageItemModel i in own) i.id: i,
      };
      final Set<String> knownIds = all.map((i) => i.id).toSet();
      return [
        for (final StorageItemModel i in all)
          if (ownById.containsKey(i.id)) ownById[i.id]!,
        ...own.where((i) => !knownIds.contains(i.id)),
      ];
    }
    if (deficitOnly) return own.where(StorageCubit.itemHasDeficit).toList();
    return own.where(_hasStock).toList();
  }

  Widget _leftoverRow(
      BuildContext context,
      double grams,
      double factor,
      String label,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 80,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: context.isDark ? ThemingColors.darkGrey : ThemingColors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              width: 1,
              color: ThemingColors.white.withAlpha((0.2 * 255).toInt()),
            ),
          ),
          child: Center(
            child: Text(
              _formatGramNumber(grams, factor),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: grams < 0 ? Colors.redAccent : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 5),
        TransparentButton(
          onTap: () {},
          buttonWidget: SizedBox(
            width: 16,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
          ),
          isCircle: true,
          buttonHorizontalPading: 0,
          verticalPadding: 0,
          horizontalPadding: 0,
          buttonSize: 13,
        ),
      ],
    );
  }

  bool _isGramPack(PackingModel p) => p.biggerUnit.toLowerCase() == 'g';

  String _formatQuantity(
      PackingModel p,
      List<PackingModel> references,
      double factor,
      String label,
      ) {
    if (_isGramPack(p)) {
      return _formatGrams((p.quantity ?? 0).toDouble(), factor, label);
    }
    return StorageHelper.wholePacks(p, references).toString();
  }

  Widget _storageRow(BuildContext context, StorageItemModel item) {
    final bool isAr = context.locale.languageCode == "ar";
    final List<PackingModel> quantities = item.quantity ?? [];
    return GlassCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      otherRadius: 30,
      child: Directionality(
        textDirection: isAr ? .rtl : .ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _itemImage(item, isAr),
            const SizedBox(width: 10),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 35),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        isAr ? item.nameAr : item.nameEn,
                        style: TextStyle(fontSize: isAr ? 12 : 11),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < quantities.length; i++) ...[
                          if (i > 0) const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 80,
                                height: 25,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: context.isDark
                                      ? ThemingColors.darkGrey
                                      : ThemingColors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    width: 1,
                                    color: ThemingColors.white.withAlpha(
                                      (0.2 * 255).toInt(),
                                    ),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    _formatQuantity(
                                      quantities[i],
                                      item.packings,
                                      unitFactor,
                                      unitLabel,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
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
                        if (StorageHelper.leftoverGrams(item) != 0) ...[
                          const SizedBox(height: 4),
                          _leftoverRow(
                            context,
                            StorageHelper.leftoverGrams(item),
                            unitFactor,
                            unitLabel,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shopRow(BuildContext context, StorageItemModel item) {
    final bool isAr = context.locale.languageCode == "ar";
    final List<PackingModel> packings = item.packings;
    return BlocBuilder<MarketTabCubit, MarketTabState>(
      builder: (context, _) {
        final MarketTabCubit cubit = context.read<MarketTabCubit>();
        final bool editMode = cubit.editMode;
        return GlassCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          otherRadius: 30,
          child: Directionality(
            textDirection: isAr ? .rtl : .ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (editMode) ...[
                  _shopSwitch(context, cubit, item),
                  const SizedBox(width: 5),
                ],
                _itemImage(item, isAr),
                const SizedBox(width: 10),
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 35),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            isAr ? item.nameAr : item.nameEn,
                            style: TextStyle(fontSize: isAr ? 12 : 11),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (int i = 0; i < packings.length; i++) ...[
                              if (i > 0) const SizedBox(height: 5),
                              Row(
                                children: [
                                  _shopPriceField(
                                    context: context,
                                    cubit: cubit,
                                    editMode: editMode,
                                    item: item,
                                    index: i,
                                  ),
                                  const SizedBox(width: 5),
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
  }

  @override
  Widget build(BuildContext context) {
    final String imagePath = StorageHelper.getItemImage(itemName);
    final itemPicture = DecorationImage(
      image: AssetImage(imagePath),
      fit: BoxFit.cover,
    );
    final bool isEnough = true;
    final MarketTabCubit? shopCubit = _isShop
        ? context.read<MarketTabCubit>()
        : null;
    final bool shopEditMode = shopCubit?.editMode ?? false;
    final List<StorageItemModel> displayItems = _isShop
        ? _shopItems(shopCubit!, shopEditMode)
        : _items;
    final bool isEmpty = displayItems.isEmpty;
    final bool showSearch = displayItems.length > itemsSearchMinItems;

    void onCardTap() {
      if (addMode) {
        _showAddDialog(context, itemName);
      } else {
        _showInfoDialog(context);
      }
    }

    final Widget card = GlassCard(
      margin: EdgeInsets.symmetric(horizontal: wide ?? false ? 0 : 10),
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
                GlassCard(
                  margin: .symmetric(horizontal: 10, vertical: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  radius: 20,
                  otherRadius: 4,
                  responsive: true,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: Icon(
                      addMode ? Icons.add : Icons.info_outline,
                      size: addMode ? 20 : 18,
                      color: ThemingColors.primaryColor,
                    ),
                  ),
                ),
            ],
          ),
          Expanded(
            child: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => DependencyInjection.getIt<ScrollCubit>(
                    param1: 5,
                    param2: Axis.vertical,
                  ),
                ),
                BlocProvider(
                  create: (_) => DependencyInjection.getIt<SearchCubit>(),
                ),
              ],
              child: Builder(
                builder: (context) {
                  final ScrollCubit scrollCubit = context.read<ScrollCubit>();
                  final SearchCubit searchCubit = context.read<SearchCubit>();
                  final Color arrowBackground = context.isDark
                      ? ThemingColors.black
                      : ThemingColors.white;
                  final bool isAr = context.locale.languageCode == "ar";
                  return BlocBuilder<ScrollCubit, ScrollArrows>(
                    builder: (context, arrows) {
                      return Column(
                        children: [
                          if (showSearch)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 10,
                                left: 25,
                                right: 25,
                              ),
                              child: ItemsSearchBar(
                                controller: searchCubit.controller,
                                onChanged: searchCubit.changed,
                              ),
                            ),
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              margin: EdgeInsets.fromLTRB(
                                10,
                                showSearch ? 6 : 10,
                                10,
                                10,
                              ),
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  bottomRight: Radius.circular(isAr ? 30 : 60),
                                  bottomLeft: Radius.circular(isAr ? 60 : 30),
                                  topRight: const Radius.circular(30),
                                  topLeft: const Radius.circular(30),
                                ),
                                border: Border.all(
                                  width: isEnough ? 1 : 3,
                                  color: isEnough
                                      ? context.isDark
                                      ? ThemingColors.white.withAlpha(
                                    (0.1 * 255).toInt(),
                                  )
                                      : ThemingColors.black.withAlpha(
                                    (0.12 * 255).toInt(),
                                  )
                                      : Colors.red.withAlpha(
                                    (0.2 * 255).toInt(),
                                  ),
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
                                    fontWeight: FontWeight.bold,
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
                                    child: SearchableItemsList(
                                      items: displayItems,
                                      controller: scrollCubit.controller,
                                      cacheExtent: 0,
                                      padding: const EdgeInsets.all(10),
                                      spacing: 6,
                                      emptyFontSize: 11,
                                      floatingBar: false,
                                      itemBuilder: (ctx, item) =>
                                      _isMyStorage
                                          ? _storageRow(ctx, item)
                                          : _shopRow(ctx, item),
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
                            ),
                          ),
                        ],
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

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: shopEditMode ? null : onCardTap,
      child: card,
    );
  }

  Widget _topAction({required bool start, required Widget child}) {
    return PositionedDirectional(
      top: 6,
      start: start ? 20 : null,
      end: start ? null : 20,
      width: 56,
      height: 72,
      child: Center(child: child),
    );
  }

  Widget _editButton(MarketTabCubit cubit) {
    final bool editing = cubit.editMode;
    final bool changed = cubit.storageUpdated;
    return TransparentButton(
      onTap: cubit.isUpdatingStorage
          ? null
          : () => cubit.setEditMode(!cubit.editMode),
      buttonHorizontalPading: 0,
      horizontalPadding: 0,
      isCircle: true,
      buttonWidget: cubit.isUpdatingStorage
          ? LoadingAnimationWidget.staggeredDotsWave(
        color: Colors.green,
        size: 20,
      )
          : Icon(
        editing ? (changed ? Icons.done : Icons.close) : Icons.edit,
        color: editing
            ? (changed ? Colors.green : Colors.redAccent)
            : ThemingColors.primaryColor,
        size: 20,
      ),
    );
  }

  Widget _dialogItemRow(
      BuildContext context,
      StorageItemModel item,
      MarketTabCubit? shopCubit,
      bool isAr,
      bool editing,
      double factor,
      String label,
      ) {
    return GlassCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      otherRadius: 30,
      child: Directionality(
        textDirection: isAr ? .rtl : .ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (_isShop && editing) ...[
              _shopSwitch(context, shopCubit!, item),
              const SizedBox(width: 5),
            ],
            _itemImage(item, isAr),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isAr ? item.nameAr : item.nameEn,
                style: TextStyle(fontSize: isAr ? 12 : 11),
              ),
            ),
            const SizedBox(width: 20),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _isShop
                  ? [
                for (int i = 0; i < item.packings.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _shopPriceField(
                          context: context,
                          cubit: shopCubit!,
                          editMode: editing,
                          item: item,
                          index: i,
                        ),
                        const SizedBox(width: 5),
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
                  ),
              ]
                  : [
                for (final PackingModel p
                in item.quantity ?? <PackingModel>[])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80,
                          height: 25,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                          ),
                          decoration: BoxDecoration(
                            color: context.isDark
                                ? ThemingColors.darkGrey
                                : ThemingColors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              width: 1,
                              color: ThemingColors.white.withAlpha(
                                (0.2 * 255).toInt(),
                              ),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _formatQuantity(
                                p,
                                item.packings,
                                factor,
                                label,
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: (p.quantity ?? 0) < 0
                                    ? Colors.redAccent
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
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
                  ),
                if (StorageHelper.leftoverGrams(item) != 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: _leftoverRow(
                      context,
                      StorageHelper.leftoverGrams(item),
                      factor,
                      label,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    final MarketTabCubit? shopCubit = _isShop
        ? context.read<MarketTabCubit>()
        : null;
    final StorageCubit? storageCubit = _isMyStorage
        ? context.read<StorageCubit>()
        : null;
    final UnitCubit? unitCubit = _isMyStorage
        ? context.read<UnitCubit>()
        : null;
    final WheelPickerController unitController = WheelPickerController(
      itemCount: 3,
      initialIndex: unitIndexFor(unitCubit?.state ?? unitFactor),
    );
    final bool isAr = context.locale.languageCode == "ar";
    final List<String> cards = _isMyStorage
        ? StorageHelper.allItems
        .where((c) => _dialogItems(null, c).isNotEmpty)
        .toList()
        : StorageHelper.allItems;
    final double headerExtra = _isMyStorage ? 66 : 0;
    final ValueNotifier<String> selectedCard = ValueNotifier<String>(
      cards.isEmpty || cards.contains(itemName) ? itemName : cards.first,
    );

    void onUnitChanged(int index) {
      if (index == 0) {
        unitCubit?.gram();
      } else if (index == 1) {
        unitCubit?.kilo();
      } else {
        unitCubit?.pound();
      }
    }

    Widget buildBody(BuildContext dialogContext, double factor) {
      final String label = unitLabelFor(factor);
      return ValueListenableBuilder<String>(
        valueListenable: selectedCard,
        builder: (_, selected, _) {
          final SearchCubit searchCubit = dialogContext.read<SearchCubit>();
          final bool editing = shopCubit?.editMode ?? false;
          final List<StorageItemModel> items = _dialogItems(
            shopCubit,
            selected,
            source: storageCubit?.storage,
            editing: editing,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              SearchableItemsList(
                items: items,
                padding: EdgeInsets.fromLTRB(20, 120 + headerExtra, 20, 30),
                barTop: 96 + headerExtra,
                spacing: 8,
                itemBuilder: (ctx, item) => _dialogItemRow(
                  ctx,
                  item,
                  shopCubit,
                  isAr,
                  editing,
                  factor,
                  label,
                ),
              ),
              if (cards.isNotEmpty)
                Align(
                  alignment: Alignment.topCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isMyStorage)
                        UnitWheel(
                          controller: unitController,
                          onChanged: onUnitChanged,
                        ),
                      _CardSelectorPill(
                        cards: cards,
                        index: cards.indexOf(selected),
                        onSelect: (i) {
                          searchCubit.clear();
                          selectedCard.value = cards[i];
                        },
                      ),
                    ],
                  ),
                ),
              _topAction(
                start: true,
                child: TransparentButton(
                  onTap: () => Navigator.pop(dialogContext),
                  buttonHorizontalPading: 0,
                  horizontalPadding: 0,
                  isCircle: true,
                  buttonWidget: Icon(
                    Icons.arrow_back_ios_new,
                    color: ThemingColors.primaryColor,
                    size: 20,
                  ),
                ),
              ),
              if (_isMyStorage)
                _topAction(
                  start: false,
                  child: TransparentButton(
                    onTap: () => _showAddDialog(context, selected),
                    buttonHorizontalPading: 0,
                    horizontalPadding: 0,
                    isCircle: true,
                    buttonWidget: Icon(
                      Icons.add,
                      color: ThemingColors.primaryColor,
                      size: 20,
                    ),
                  ),
                ),
              if (shopCubit != null)
                _topAction(start: false, child: _editButton(shopCubit)),
            ],
          );
        },
      );
    }

    Widget wrapBody(BuildContext providerContext) {
      if (shopCubit != null) {
        return BlocBuilder<MarketTabCubit, MarketTabState>(
          bloc: shopCubit,
          builder: (_, _) => buildBody(providerContext, unitFactor),
        );
      }
      return BlocBuilder<StorageCubit, StorageState>(
        bloc: storageCubit,
        builder: (_, _) => BlocBuilder<UnitCubit, double>(
          bloc: unitCubit,
          builder: (_, factor) => buildBody(providerContext, factor),
        ),
      );
    }

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      useSafeArea: false,
      builder: (dialogContext) {
        return BlocProvider(
          create: (_) => DependencyInjection.getIt<SearchCubit>(),
          child: Builder(
            builder: (providerContext) {
              return Dialog.fullscreen(
                backgroundColor: Colors.transparent,
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: context.isDark
                        ? ThemingColors.black.withAlpha((0.4 * 255).toInt())
                        : ThemingColors.white.withAlpha((0.4 * 255).toInt()),
                    child: SafeArea(child: wrapBody(providerContext)),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showAddDialog(BuildContext context, String card) {
    final int cardNumber = StorageHelper.cardNumberOf(card);
    final Color statusColor = Colors.greenAccent.withAlpha(
      ((context.isDark ? 0.2 : 0.3) * 255).toInt(),
    );
    final DecorationImage itemPicture = DecorationImage(
      image: AssetImage(StorageHelper.getItemImage(card)),
      fit: BoxFit.cover,
    );
    final StorageCubit storageCubit = context.read<StorageCubit>();

    final List<StorageItemModel> cardItems = storageCubit.allItems
        .where((i) => i.cardNumber == cardNumber)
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
      storageCubit.addToStorage(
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
                                green: true,
                                orange: false,
                                child: Text(
                                  card.tr(),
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
                            width: 350,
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
                                                                  ? 12
                                                                  : 11,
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
                          width: 350,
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

class _CardSelectorPill extends StatelessWidget {
  final List<String> cards;
  final int index;
  final ValueChanged<int> onSelect;

  const _CardSelectorPill({
    required this.cards,
    required this.index,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAr = context.locale.languageCode == "ar";
    final Color panelBorderColor = context.isDark
        ? ThemingColors.white.withAlpha((0.2 * 255).toInt())
        : ThemingColors.black.withAlpha((0.4 * 255).toInt());
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Theme(
        data: Theme.of(context).copyWith(
          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          popupMenuTheme: const PopupMenuThemeData(
            color: Colors.transparent,
            shadowColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
          dividerTheme: DividerThemeData(
            color: panelBorderColor,
            thickness: 0.7,
            indent: 15,
            endIndent: 15,
          ),
        ),
        child: SizedBox(
          width: 140,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return PopupMenuButton<int>(
                position: PopupMenuPosition.under,
                offset: const Offset(0, 4),
                padding: EdgeInsets.zero,
                elevation: 0,
                splashRadius: 0,
                color: Colors.transparent,
                shadowColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                constraints: BoxConstraints(
                  minWidth: constraints.maxWidth,
                  maxWidth: constraints.maxWidth,
                  maxHeight: 260,
                ),
                shape: const RoundedRectangleBorder(),
                menuPadding: EdgeInsets.zero,
                onSelected: onSelect,
                itemBuilder: (_) => [
                  PopupMenuItem<int>(
                    padding: EdgeInsets.zero,
                    height: 37,
                    child: CardSearchMenu(
                      cards: cards,
                      selectedIndex: index,
                      borderColor: panelBorderColor,
                    ),
                  ),
                ],
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: context.isDark
                        ? ThemingColors.darkGrey
                        : ThemingColors.white,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      width: 1,
                      color: context.isDark
                          ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
                          : ThemingColors.black.withAlpha((0.15 * 255).toInt()),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 5),
                      Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(
                              StorageHelper.getItemImage(cards[index]),
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cards[index].tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: isAr ? 10 : 9),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: ThemingColors.primaryColor,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}