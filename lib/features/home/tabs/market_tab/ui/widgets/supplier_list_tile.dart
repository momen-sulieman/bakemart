import 'dart:ui' as ui;

import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/widgets/item_image/item_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/dependency_injection/dependency_injection.dart';
import '../../../../../../core/shared/cubits/location_cubit/location_cubit.dart';
import '../../../../../../core/shared/cubits/location_cubit/location_state.dart';
import '../../../../../../core/shared/cubits/scroll_cubit/scroll_cubit.dart';
import '../../../../../../core/shared/cubits/search_cubit/search_cubit.dart';
import '../../../../../../core/shared/models/storage_helper.dart';
import '../../../../../../core/shared/widgets/branch_pager/branch_pager.dart';
import '../../../../../../core/shared/widgets/card_search_menu/card_search_menu.dart';
import '../../../../../../core/shared/widgets/glass_card/glass_card.dart';
import '../../../../../../core/shared/widgets/items_search/items_search.dart';
import '../../../../../../core/shared/widgets/location_picker_map/location_picker_map.dart';
import '../../../../../../core/shared/widgets/supabase_image/ui/supabase_image.dart';
import '../../../../../../core/shared/widgets/transparent_button/transparent_button.dart';
import '../../../../../../core/theming/theming_colors.dart';
import '../../../../../../core/utils/enums/buckts.dart';
import '../../../../../../core/utils/extensions/context_extensions.dart';
import '../../../home_tab/ui/widgets/scroll_arrow.dart';
import '../../logic/supplier_division_cubit/supplier_division_cubit.dart';

class SupplierListTile extends StatelessWidget {
  final StorageModel supplier;
  final int? numberOfBranches;
  final VoidCallback? onTap;
  final List<StorageModel> branches;

  const SupplierListTile({
    required this.supplier,
    this.numberOfBranches,
    this.onTap,
    this.branches = const [],
    super.key,
  });

  void _showItemsDialog(BuildContext context) {
    final SupplierDivisionCubit divisionCubit = context
        .read<SupplierDivisionCubit>();
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      useSafeArea: false,
      builder: (dialogContext) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: divisionCubit),
            BlocProvider(
              create: (_) => DependencyInjection.getIt<SearchCubit>(),
            ),
          ],
          child: _SupplierItemsDialog(supplier: supplier),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      focusColor: Colors.transparent,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      onTap:
      onTap ??
          (numberOfBranches == null
              ? () => _showItemsDialog(context)
              : () {}),
      child: GlassCard(
        margin: .symmetric(horizontal: 25, vertical: 5),
        padding: .only(top: 10, left: 10, right: 5),
        radius: 50,
        otherRadius: numberOfBranches == null ? 10 : 50,
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: .start,
                children: [
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Container(
                        width: 90,
                        height: 75,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: .only(
                            topLeft: .circular(35),
                            topRight: .circular(
                              numberOfBranches == null ? 5 : 35,
                            ),
                            bottomRight: .circular(35),
                            bottomLeft: .circular(
                              numberOfBranches == null ? 5 : 35,
                            ),
                          ),
                          color: ThemingColors.primaryColor.withAlpha(
                            (0.2 * 255).toInt(),
                          ),
                        ),
                        child: SupabaseImageProvider(
                          filePath: Buckets.marketsImages,
                          fileName: supplier.ownerId,
                          addIconSize: 24,
                          cacheWidth: 75,
                          cacheHeight: 75,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Padding(
                          padding: .only(left: 15, bottom: 4),
                          child: Text(
                            supplier.storageName ?? "",
                            style: TextStyle(fontSize: 15, fontWeight: .bold),
                          ),
                        ),
                        Padding(
                          padding: .only(left: 15),
                          child: Row(
                            children: [
                              Text(
                                numberOfBranches == null
                                    ? "branch".tr()
                                    : "branches".tr(),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: context.isDark
                                      ? ThemingColors.white.withAlpha(
                                    (0.5 * 255).toInt(),
                                  )
                                      : ThemingColors.black.withAlpha(
                                    (0.4 * 255).toInt(),
                                  ),
                                ),
                              ),
                              Text(
                                ":",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: context.isDark
                                      ? ThemingColors.white.withAlpha(
                                    (0.5 * 255).toInt(),
                                  )
                                      : ThemingColors.black.withAlpha(
                                    (0.4 * 255).toInt(),
                                  ),
                                ),
                              ),
                              SizedBox(width: 5),
                              numberOfBranches == null
                                  ? Flexible(
                                child: Padding(
                                  padding: .only(right: 10),
                                  child: Text(
                                    supplier.branchName ?? "",
                                    overflow: .ellipsis,
                                    maxLines: 1,
                                    style: TextStyle(fontSize: 10),
                                  ),
                                ),
                              )
                                  : Text("$numberOfBranches"),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    hoverColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onTap: () {
                      final locationCubit = context.read<LocationCubit>();
                      final bool isMulti =
                          numberOfBranches != null && branches.isNotEmpty;
                      final List<MapMarkerData> mapMarkers = isMulti
                          ? branches
                          .map(
                            (branch) => MapMarkerData(
                          lat: branch.storageLat!,
                          lng: branch.storageLng!,
                          icon: Icons.location_pin,
                          color: ThemingColors.black,
                        ),
                      )
                          .toList()
                          : [
                        MapMarkerData(
                          lat: supplier.storageLat!,
                          lng: supplier.storageLng!,
                          icon: Icons.location_pin,
                          color: ThemingColors.black,
                        ),
                      ];
                      showDialog(
                        context: context,
                        barrierColor: context.isDark
                            ? ThemingColors.black.withAlpha((0.5 * 255).toInt())
                            : ThemingColors.white.withAlpha(
                          (0.3 * 255).toInt(),
                        ),
                        builder: (dialogContext) {
                          return BlocProvider.value(
                            value: locationCubit,
                            child: BlocBuilder<LocationCubit, LocationState>(
                              builder: (context, locationState) {
                                final double? liveLat =
                                locationState is LocationUpdated
                                    ? locationState.lat
                                    : null;
                                final double? liveLng =
                                locationState is LocationUpdated
                                    ? locationState.lng
                                    : null;
                                return Material(
                                  color: Colors.transparent,
                                  child: BackdropFilter(
                                    filter: ui.ImageFilter.blur(
                                      sigmaX: 5,
                                      sigmaY: 5,
                                    ),
                                    child: Directionality(
                                      textDirection: ui.TextDirection.ltr,
                                      child: Column(
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.end,
                                            children: [
                                              TransparentButton(
                                                onTap: () =>
                                                    Navigator.pop(context),
                                                icon: Icons.close,
                                                color: Colors.redAccent,
                                                size: 20,
                                              ),
                                            ],
                                          ),
                                          Dialog(
                                            insetPadding: const EdgeInsets.all(
                                              20,
                                            ),
                                            backgroundColor: Colors.transparent,
                                            child: SizedBox(
                                              height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height *
                                                  0.6,
                                              child: SizedBox(),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                    child: Icon(
                      numberOfBranches == null
                          ? Icons.location_pin
                          : Icons.map_outlined,
                      color: ThemingColors.primaryColor,
                      size: numberOfBranches == null ? 33 : 25,
                    ),
                  ),
                ],
              ),
              if (numberOfBranches == null)
                BlocBuilder<SupplierDivisionCubit, String>(
                  builder: (context, selectedCard) {
                    final List<String> cards = StorageHelper.allItems;
                    final String selected = cards.contains(selectedCard)
                        ? selectedCard
                        : cards.first;
                    final int cardNumber = StorageHelper.cardNumberOf(selected);
                    final List<StorageItemModel> items = supplier.items
                        .where((item) => item.cardNumber == cardNumber)
                        .toList();
                    return SwipePager(
                      options: [
                        for (final name in cards) (id: name, label: name.tr()),
                      ],
                      selectedId: selected,
                      onChanged: context.read<SupplierDivisionCubit>().select,
                      showArrows: false,
                      showDots: false,
                      titleBuilder: (context, index, onSelect) => _CardTitle(
                        cards: cards,
                        index: index,
                        onSelect: onSelect,
                      ),
                      child: _CardItemsList(
                        key: ValueKey(
                          '${supplier.ownerId}_${supplier.branchId}_$selected',
                        ),
                        items: items,
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _panelDecoration(BuildContext context) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(30),
    border: Border.all(
      width: 1,
      color: context.isDark
          ? ThemingColors.white.withAlpha((0.1 * 255).toInt())
          : ThemingColors.black.withAlpha((0.12 * 255).toInt()),
    ),
    color: context.isDark
        ? ThemingColors.black.withAlpha((0.3 * 255).toInt())
        : ThemingColors.white.withAlpha((0.5 * 255).toInt()),
  );
}

class _SupplierItemsDialog extends StatelessWidget {
  final StorageModel supplier;

  const _SupplierItemsDialog({required this.supplier});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupplierDivisionCubit, String>(
      builder: (context, selectedCard) {
        final List<String> cards = StorageHelper.allItems;
        final String selected = cards.contains(selectedCard)
            ? selectedCard
            : cards.first;
        final int cardNumber = StorageHelper.cardNumberOf(selected);
        final List<StorageItemModel> items = supplier.items
            .where((item) => item.cardNumber == cardNumber)
            .toList();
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
              child: SafeArea(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SearchableItemsList(
                      items: items,
                      padding: const EdgeInsets.fromLTRB(20, 120, 20, 30),
                      barTop: 96,
                      spacing: 8,
                      itemBuilder: (_, item) => _SupplierItemRow(item: item),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: _CardTitle(
                        cards: cards,
                        index: cards.indexOf(selected),
                        onSelect: (i) {
                          context.read<SearchCubit>().clear();
                          context.read<SupplierDivisionCubit>().select(
                            cards[i],
                          );
                        },
                      ),
                    ),
                    PositionedDirectional(
                      top: 6,
                      start: 20,
                      width: 56,
                      height: 72,
                      child: Center(
                        child: TransparentButton(
                          onTap: () => Navigator.pop(context),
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
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CardTitle extends StatelessWidget {
  final List<String> cards;
  final int index;
  final ValueChanged<int> onSelect;

  const _CardTitle({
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
                  width: .infinity,
                  decoration: BoxDecoration(
                    color: context.isDark
                        ? ThemingColors.darkGrey
                        : ThemingColors.white,
                    borderRadius: .circular(50),
                    border: .all(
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
                        style: TextStyle(
                            fontSize: isAr ? 10 : 9
                        ),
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

class _CardItemsList extends StatelessWidget {
  final List<StorageItemModel> items;

  const _CardItemsList({required this.items, super.key});

  @override
  Widget build(BuildContext context) {
    final Color arrowBackground = context.isDark
        ? ThemingColors.black
        : ThemingColors.white;
    final bool showSearch = items.length > itemsSearchMinItems;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => DependencyInjection.getIt<ScrollCubit>(
            param1: items.length,
            param2: Axis.vertical,
          ),
        ),
        BlocProvider(create: (_) => DependencyInjection.getIt<SearchCubit>()),
      ],
      child: Builder(
        builder: (context) {
          final ScrollCubit cubit = context.read<ScrollCubit>();
          final SearchCubit searchCubit = context.read<SearchCubit>();
          return BlocBuilder<ScrollCubit, ScrollArrows>(
            builder: (context, arrows) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showSearch)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 15,
                        left: 20,
                        right: 20,
                      ),
                      child: ItemsSearchBar(
                        controller: searchCubit.controller,
                        onChanged: searchCubit.changed,
                      ),
                    ),
                  Container(
                    width: double.infinity,
                    height: 160,
                    margin: EdgeInsets.only(
                      top: showSearch ? 6 : 15,
                      left: 10,
                      right: 10,
                      bottom: 10,
                    ),
                    clipBehavior: Clip.antiAlias,
                    decoration: _panelDecoration(context),
                    child: items.isEmpty
                        ? Center(
                      child: Text(
                        "noData".tr(),
                        style: const TextStyle(fontSize: 12),
                      ),
                    )
                        : Stack(
                      fit: StackFit.expand,
                      children: [
                        NotificationListener<ScrollMetricsNotification>(
                          onNotification: (notification) {
                            cubit.updateFromMetrics(notification.metrics);
                            return false;
                          },
                          child: SearchableItemsList(
                            items: items,
                            controller: cubit.controller,
                            padding: const EdgeInsets.all(10),
                            spacing: 6,
                            floatingBar: false,
                            itemBuilder: (_, item) =>
                                _SupplierItemRow(item: item),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topCenter,
                          child: ScrollArrow(
                            visible: arrows.start,
                            icon: Icons.keyboard_arrow_up,
                            onTap: cubit.scrollBackward,
                            backgroundColor: arrowBackground,
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: ScrollArrow(
                            visible: arrows.end,
                            icon: Icons.keyboard_arrow_down,
                            onTap: cubit.scrollForward,
                            backgroundColor: arrowBackground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _SupplierItemRow extends StatelessWidget {
  final StorageItemModel item;

  const _SupplierItemRow({required this.item});

  String _priceText(num? price) {
    if (price == null) return '-';
    return price % 1 == 0 ? price.toInt().toString() : price.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = context.locale.languageCode == "ar";
    return GlassCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      otherRadius: 30,
      child: Directionality(
        textDirection: isAr ? .rtl : .ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 35,
              height: 35,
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
              child: ItemImage(
                bucket: Buckets.itemsImages,
                id: item.id,
                iconSize: 15,
              ),
            ),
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
                    Padding(
                      padding: .symmetric(vertical: 5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (int i = 0; i < item.packings.length; i++) ...[
                            if (i > 0) const SizedBox(height: 5),
                            Row(
                              children: [
                                Container(
                                  width: 70,
                                  height: 25,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.isDark
                                        ? ThemingColors.black.withAlpha(
                                      (0.5 * 255).toInt(),
                                    )
                                        : ThemingColors.white.withAlpha(
                                      (0.5 * 255).toInt(),
                                    ),
                                    borderRadius: BorderRadius.circular(50),
                                    border: Border.all(
                                      width: 1,
                                      color: context.isDark
                                          ? ThemingColors.white.withAlpha(
                                        (0.25 * 255).toInt(),
                                      )
                                          : ThemingColors.black.withAlpha(
                                        (0.25 * 255).toInt(),
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    _priceText(item.packings[i].price),
                                    textDirection: .ltr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                TransparentButton(
                                  onTap: () {},
                                  buttonWidget: Icon(Icons.all_inbox, size: 12),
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
  }
}