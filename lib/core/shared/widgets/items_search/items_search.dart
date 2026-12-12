import 'package:bakemart/core/shared/cubits/search_cubit/search_cubit.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const int itemsSearchMinItems = 3;
const double itemsSearchBarHeight = 36;
const double _barGap = 8;

List<StorageItemModel> filterItemsByQuery(
    List<StorageItemModel> items,
    String query,
    ) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return items;
  return items
      .where(
        (i) =>
    i.nameEn.toLowerCase().contains(q) ||
        i.nameAr.toLowerCase().contains(q),
  )
      .toList();
}

class ItemsSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const ItemsSearchBar({
    required this.controller,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color hintColor = context.isDark
        ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
        : ThemingColors.black.withAlpha((0.4 * 255).toInt());
    return Container(
      height: itemsSearchBarHeight,
      decoration: BoxDecoration(
        color: context.isDark ? ThemingColors.darkGrey : ThemingColors.white,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          width: 1,
          color: context.isDark
              ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
              : ThemingColors.black.withAlpha((0.15 * 255).toInt()),
        ),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        cursorHeight: 12,
        cursorColor: hintColor,
        style: const TextStyle(fontSize: 12),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: "search".tr(),
          hintStyle: TextStyle(fontSize: 12, color: hintColor),
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          prefixIcon: Icon(
            Icons.search,
            size: 14,
            color: ThemingColors.primaryColor,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 34,
            minHeight: itemsSearchBarHeight,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                controller.clear();
                onChanged('');
              },
              child: Icon(Icons.close, size: 14, color: Colors.redAccent),
            ),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 34,
            minHeight: itemsSearchBarHeight,
          ),
        ),
      ),
    );
  }
}

class SearchableItemsList extends StatelessWidget {
  final List<StorageItemModel> items;
  final Widget Function(BuildContext context, StorageItemModel item)
  itemBuilder;
  final EdgeInsets padding;
  final double barTop;
  final double spacing;
  final ScrollController? controller;
  final double? cacheExtent;
  final double emptyFontSize;
  final bool floatingBar;

  const SearchableItemsList({
    required this.items,
    required this.itemBuilder,
    required this.padding,
    this.barTop = 0,
    this.spacing = 8,
    this.controller,
    this.cacheExtent,
    this.emptyFontSize = 12,
    this.floatingBar = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool showSearch = items.length > itemsSearchMinItems;
    final bool floating = showSearch && floatingBar;
    final SearchCubit searchCubit = context.read<SearchCubit>();
    final double listTop = barTop + itemsSearchBarHeight + _barGap;
    return BlocBuilder<SearchCubit, String>(
      builder: (context, query) {
        final List<StorageItemModel> visible = showSearch
            ? filterItemsByQuery(items, query)
            : items;
        return Stack(
          fit: StackFit.expand,
          children: [
            ListView.separated(
              controller: controller,
              physics: const BouncingScrollPhysics(),
              cacheExtent: cacheExtent,
              padding: floating ? padding.copyWith(top: listTop) : padding,
              itemCount: visible.length,
              separatorBuilder: (_, _) => SizedBox(height: spacing),
              itemBuilder: (context, index) =>
                  itemBuilder(context, visible[index]),
            ),
            if (visible.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: floating ? listTop : 0),
                child: Center(
                  child: Text(
                    "noData".tr(),
                    style: TextStyle(
                      fontSize: emptyFontSize,
                      fontWeight: FontWeight.bold,
                      color: context.isDark
                          ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                          : ThemingColors.black.withAlpha((0.4 * 255).toInt()),
                    ),
                  ),
                ),
              ),
            if (floating)
              Positioned(
                top: barTop,
                left: padding.left,
                right: padding.right,
                child: ItemsSearchBar(
                  controller: searchCubit.controller,
                  onChanged: searchCubit.changed,
                ),
              ),
          ],
        );
      },
    );
  }
}