import 'package:bakemart/core/shared/models/storage_helper.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/shared/widgets/item_image/item_image.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/enums/buckts.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const double _rowHeight = 44;
const double _subRowHeight = 40;
const double _subMenuHeight = 260;
const double _menuRadius = 25;
const double _menuSplit = 1;
const double _cheapestLabelWidth = 62;
const double _menuInset = 15 + 18 + 10 + _cheapestLabelWidth + 10;
const double _pointerWidth = 15;
const double _pointerHeight = 15;
const double _popupSideMargin = 15;
const double _pointerEdgeGap = 24;

String _itemName(StorageItemModel item, bool ar) =>
    ar ? item.nameAr : item.nameEn;

Color _lineColor(bool dark) => dark
    ? ThemingColors.white.withAlpha(51)
    : ThemingColors.black.withAlpha(102);

class MarketFilterPopup extends StatelessWidget {
  final double anchorX;

  const MarketFilterPopup({super.key, required this.anchorX});

  static void show(BuildContext context, GlobalKey anchorKey) {
    final MarketTabCubit cubit = context.read<MarketTabCubit>();
    final RenderBox? box =
    anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final Offset origin = box.localToGlobal(Offset.zero);
    final double top = origin.dy + box.size.height + 2;
    final double anchorX = origin.dx + box.size.width / 2;
    cubit.resetSortMenu();
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'filter',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (_, _, _) => BlocProvider.value(
        value: cubit,
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned(
                top: top,
                left: _popupSideMargin,
                right: _popupSideMargin,
                child: MarketFilterPopup(anchorX: anchorX),
              ),
            ],
          ),
        ),
      ),
      transitionBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool ar = context.locale.languageCode == 'ar';
    final bool dark = context.isDark;
    final Color menuColor = dark ? ThemingColors.darkGrey : ThemingColors.white;
    final Color borderColor = dark
        ? ThemingColors.white.withAlpha((0.2 * 255).toInt())
        : ThemingColors.black.withAlpha((0.3 * 255).toInt());
    return Directionality(
      textDirection: ar ? .rtl : .ltr,
      child: BlocBuilder<MarketTabCubit, MarketTabState>(
        builder: (context, _) {
          final MarketTabCubit cubit = context.read<MarketTabCubit>();
          return LayoutBuilder(
            builder: (context, constraints) {
              final double maxLeft =
                  constraints.maxWidth - _pointerEdgeGap - _pointerWidth;
              final double pointerLeft =
              (anchorX - _popupSideMargin - _pointerWidth / 2).clamp(
                _pointerEdgeGap,
                maxLeft < _pointerEdgeGap ? _pointerEdgeGap : maxLeft,
              );
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: _pointerHeight - 1),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: menuColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(width: 1, color: borderColor),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(40),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _DistanceRow(cubit: cubit),
                              _CheapestRow(cubit: cubit, ar: ar),
                            ],
                          ),
                        ),
                        if (cubit.sortDropdownOpen)
                          Transform.translate(
                            offset: const Offset(0, -6),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: _menuInset,
                              ),
                              child: _SubMenus(cubit: cubit, ar: ar),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: pointerLeft,
                    child: CustomPaint(
                      size: const Size(_pointerWidth, _pointerHeight),
                      painter: _PointerPainter(
                        fill: menuColor,
                        border: borderColor,
                      ),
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

class _PointerPainter extends CustomPainter {
  final Color fill;
  final Color border;

  const _PointerPainter({required this.fill, required this.border});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path fillPath = Path()
      ..moveTo(0, h)
      ..lineTo(w / 2, 0)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(fillPath, Paint()..color = fill);
    final Path linePath = Path()
      ..moveTo(0, h - 1)
      ..lineTo(w / 2, 0)
      ..lineTo(w, h - 1);
    canvas.drawPath(
      linePath,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PointerPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.border != border;
}

class _DistanceRow extends StatelessWidget {
  final MarketTabCubit cubit;

  const _DistanceRow({required this.cubit});

  @override
  Widget build(BuildContext context) {
    final bool selected = cubit.sortMode == MarketSortMode.distance;
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      onTap: () {
        cubit.selectSortDistance();
        Navigator.pop(context);
      },
      child: Container(
        height: _rowHeight,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 18,
              color: ThemingColors.primaryColor,
            ),
            const SizedBox(width: 10),
            Text(
              'distance'.tr(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheapestRow extends StatelessWidget {
  final MarketTabCubit cubit;
  final bool ar;

  const _CheapestRow({required this.cubit, required this.ar});

  @override
  Widget build(BuildContext context) {
    final StorageItemModel? item = cubit.sortItem;
    final bool selected = cubit.sortMode == MarketSortMode.cheapest;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      child: Row(
        children: [
          Icon(
            Icons.attach_money,
            size: 18,
            color: ThemingColors.primaryColor,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: _cheapestLabelWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'cheapest'.tr(),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              onTap: cubit.toggleSortDropdown,
              child: GlassCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                radius: 15,
                otherRadius: 15,
                child: Row(
                  children: [
                    Expanded(
                      child: item == null
                          ? Text(
                        'overall'.tr(),
                        style: const TextStyle(fontSize: 13),
                      )
                          : Row(
                        children: [
                          _ItemImage(item: item, size: 22),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _itemName(item, ar),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      cubit.sortDropdownOpen
                          ? Icons.arrow_drop_up
                          : Icons.arrow_drop_down,
                      size: 22,
                      color: ThemingColors.primaryColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubMenus extends StatelessWidget {
  final MarketTabCubit cubit;
  final bool ar;

  const _SubMenus({required this.cubit, required this.ar});

  @override
  Widget build(BuildContext context) {
    final bool dark = context.isDark;
    final Color panelColor = dark
        ? ThemingColors.darkGrey
        : ThemingColors.white;
    final Color selectedColor = Color.alphaBlend(
      dark ? Colors.white.withAlpha(32) : Colors.black.withAlpha(22),
      panelColor,
    );
    final Color line = _lineColor(dark);
    final String? expanded = cubit.sortExpandedCard;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double usable = constraints.maxWidth - _menuSplit;
        final double leftWidth = usable * (1.3 / 3);
        final double rightWidth = usable * (1.7 / 3);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: leftWidth,
              child: _Panel(
                color: panelColor,
                dark: dark,
                child: _CardsList(
                  cubit: cubit,
                  selectedColor: selectedColor,
                  line: line,
                ),
              ),
            ),
            if (expanded != null) ...[
              const SizedBox(width: _menuSplit),
              SizedBox(
                width: rightWidth,
                child: _Panel(
                  color: selectedColor,
                  dark: dark,
                  child: _ItemsList(
                    cubit: cubit,
                    card: expanded,
                    line: line,
                    ar: ar,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Panel extends StatelessWidget {
  final Color color;
  final bool dark;
  final Widget child;

  const _Panel({required this.color, required this.dark, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _subMenuHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(_menuRadius),
        border: Border.all(
          width: 1,
          color: dark
              ? ThemingColors.white.withAlpha(38)
              : ThemingColors.black.withAlpha(38),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(40), blurRadius: 20),
        ],
      ),
      child: child,
    );
  }
}

class _CardsList extends StatelessWidget {
  final MarketTabCubit cubit;
  final Color selectedColor;
  final Color line;

  const _CardsList({
    required this.cubit,
    required this.selectedColor,
    required this.line,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> cards = StorageHelper.allItems;
    final String? expanded = cubit.sortExpandedCard;
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemExtent: _subRowHeight,
      itemCount: cards.length + 1,
      itemBuilder: (_, index) {
        if (index == 0) {
          return _MenuRow(
            selected: cubit.sortIsOverall,
            selectedColor: selectedColor,
            line: line,
            onTap: () {
              cubit.selectSortOverall();
              Navigator.pop(context);
            },
            child: Text(
              'overall'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: cubit.sortIsOverall
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          );
        }
        final String card = cards[index - 1];
        return _MenuRow(
          selected: expanded == card,
          selectedColor: selectedColor,
          line: line,
          onTap: () => cubit.sortCardTapped(card),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  card.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: ThemingColors.primaryColor,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ItemsList extends StatelessWidget {
  final MarketTabCubit cubit;
  final String card;
  final Color line;
  final bool ar;

  const _ItemsList({
    required this.cubit,
    required this.card,
    required this.line,
    required this.ar,
  });

  @override
  Widget build(BuildContext context) {
    final List<StorageItemModel> items = cubit.sortCardItems(card);
    return ListView.builder(
      key: ValueKey(card),
      padding: EdgeInsets.zero,
      itemExtent: _subRowHeight,
      itemCount: items.length,
      itemBuilder: (_, index) {
        final StorageItemModel item = items[index];
        final bool picked =
            cubit.sortItemId == item.id &&
                cubit.sortMode == MarketSortMode.cheapest;
        return _MenuRow(
          selected: false,
          selectedColor: Colors.transparent,
          line: line,
          onTap: () {
            cubit.selectSortItem(item);
            Navigator.pop(context);
          },
          child: Row(
            children: [
              _ItemImage(item: item, size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _itemName(item, ar),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: picked ? FontWeight.bold : FontWeight.normal,
                    color: picked ? ThemingColors.primaryColor : null,
                  ),
                ),
              ),
              if (picked)
                Icon(
                  Icons.check,
                  size: 15,
                  color: ThemingColors.primaryColor,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MenuRow extends StatelessWidget {
  final bool selected;
  final Color selectedColor;
  final Color line;
  final VoidCallback onTap;
  final Widget child;

  const _MenuRow({
    required this.selected,
    required this.selectedColor,
    required this.line,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Container(
              color: selected ? selectedColor : Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: AlignmentDirectional.centerStart,
              child: child,
            ),
          ),
          Divider(
            height: 0.7,
            thickness: 0.7,
            indent: 15,
            endIndent: 15,
            color: line,
          ),
        ],
      ),
    );
  }
}

class _ItemImage extends StatelessWidget {
  final StorageItemModel item;
  final double size;

  const _ItemImage({required this.item, required this.size});

  @override
  Widget build(BuildContext context) {
    final bool isAr = context.locale.languageCode == 'ar';
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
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
        iconSize: size * 0.45,
      ),
    );
  }
}