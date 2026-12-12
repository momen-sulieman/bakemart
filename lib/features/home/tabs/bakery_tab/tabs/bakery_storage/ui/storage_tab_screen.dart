import 'package:bakemart/core/shared/widgets/branch_pager/branch_pager.dart';
import 'package:bakemart/core/shared/widgets/transparent_button/transparent_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:wheel_picker/wheel_picker.dart';

import '../../../../../../../core/dependency_injection/dependency_injection.dart';
import '../../../../../../../core/shared/models/storage_helper.dart';
import '../../../../../../../core/theming/theming_colors.dart';
import '../../../../../../../core/utils/constants/constant_images.dart';
import '../../../../../../../core/utils/extensions/context_extensions.dart';
import '../../../logic/bakery_tab_cubit/bakery_tab_cubit.dart';
import '../logic/storage_cubit/storage_cubit.dart';
import '../logic/unit_cubit/unit_cubit.dart';
import '../../../../../../../core/shared/widgets/storage_item_card/storage_item_card.dart';

class StorageTabScreen extends StatelessWidget {
  const StorageTabScreen({super.key});

  String _unitLabelFor(double unitFactor) {
    if (unitFactor == 1) return "storageGramUnit".tr();
    if (unitFactor == 453.59237) return "storagePoundsUnit".tr();
    return "storageKilogramUnit".tr();
  }

  int _unitIndexFor(double unitFactor) {
    if (unitFactor == 1) return 0;
    if (unitFactor == 453.59237) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double cardHeight = ((screenWidth - 30 - 10) / 2) / 0.8+70;
    const double indicatorTop = 215;
    const double indicatorHeight = 60;
    const double indicatorHalfWidth = 90;
    const double indicatorGap = 30;
    final List<String> units = [
      "storageGram".tr(),
      "storageKilogram".tr(),
      "storagePounds".tr(),
      "deficit".tr(),
    ];
    return BlocProvider(
      create: (_) => DependencyInjection.getIt<UnitCubit>(),
      child: BlocBuilder<UnitCubit, double>(
        builder: (context, unitFactor) {
          final unitCubit = context.read<UnitCubit>();
          final unit = _unitLabelFor(unitFactor);
          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: context.isDark
                  ? ThemingColors.black.withAlpha((0.7 * 255).toInt())
                  : ThemingColors.white.withAlpha((0.8 * 255).toInt()),
              elevation: 0,
              scrolledUnderElevation: 0,
              surfaceTintColor: Colors.transparent,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(20),
                child: Container(
                  height: 75,
                  width: double.infinity,
                  padding: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: ThemingColors.primaryColor.withAlpha(
                          (0.3 * 255).toInt(),
                        ),
                        width: 5,
                      ),
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                  child: BlocBuilder<StorageCubit, StorageState>(
                    builder: (context, _) {
                      final storageCubit = context.read<StorageCubit>();
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_right,
                            size: 20,
                            color: ThemingColors.primaryColor,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: context.isDark
                                  ? ThemingColors.darkGrey
                                  : ThemingColors.lightGrey,
                              border: Border.all(
                                width: 0.3,
                                color: storageCubit.deficitOnly
                                    ? Colors.redAccent
                                    : ThemingColors.primaryColor,
                              ),
                            ),
                            child: SizedBox(
                              height: 60,
                              width: context.locale.languageCode == "ar" ? 65 : 75,
                              child: WheelPicker(
                                looping: false,
                                controller: WheelPickerController(
                                  itemCount: 4,
                                  initialIndex: storageCubit.deficitOnly
                                      ? 3
                                      : _unitIndexFor(unitFactor),
                                ),
                                style: WheelPickerStyle(
                                  itemExtent: 19,
                                  surroundingOpacity: context.isDark ? 0.5 : 0.3,
                                  diameterRatio: 20,
                                ),
                                onIndexChanged: (index, _) {
                                  if (index == 3) {
                                    storageCubit.setDeficit(true);
                                    return;
                                  }
                                  storageCubit.setDeficit(false);
                                  if (index == 1) {
                                    unitCubit.kilo();
                                  } else if (index == 0) {
                                    unitCubit.gram();
                                  } else {
                                    unitCubit.pound();
                                  }
                                },
                                builder: (context, index) => Center(
                                  child: Text(
                                    units[index],
                                    style: TextStyle(
                                      fontSize: context.locale.languageCode == "ar" ? 12 : 11,
                                      color: index == 3 ? Colors.redAccent : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_left,
                            size: 20,
                            color: ThemingColors.primaryColor,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            floatingActionButtonLocation: context.locale.languageCode == "ar"
                ? FloatingActionButtonLocation.startFloat
                : FloatingActionButtonLocation.endFloat,
            floatingActionButton: BlocBuilder<StorageCubit, StorageState>(
              builder: (context, state) {
                if (state is! StorageSucces) return const SizedBox.shrink();
                final storageCubit = context.read<StorageCubit>();
                return Padding(
                  padding: EdgeInsets.only(
                    bottom:
                    kBottomNavigationBarHeight +
                        MediaQuery.of(context).padding.bottom +
                        55,
                    left: 30,
                    right: 30,
                  ),
                  child: UnconstrainedBox(
                    child: TransparentButton(
                      onTap: storageCubit.toggleAll,
                      buttonWidget: Row(
                        textDirection: context.locale.languageCode == "ar"
                            ? .rtl
                            : .ltr,
                        children: [
                          Icon(
                            storageCubit.anyExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: ThemingColors.primaryColor,
                            fontWeight: FontWeight.bold,
                            size: 20,
                          ),
                          const SizedBox(width: 5),
                          SizedBox(
                            width: 65,
                            child: Text(
                              storageCubit.anyExpanded
                                  ? "shrinkAll".tr()
                                  : "expandAll".tr(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: context.locale.languageCode == "ar"
                                    ? 13
                                    : 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      horizontalPadding: 10,
                      verticalPadding: 5,
                      buttonHorizontalPading: 0,
                      sigmaX: 10,
                      sigmaY: 10,
                    ),
                  ),
                );
              },
            ),
            body: Container(
              height: screenHeight + 100,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    context.isDark
                        ? ConstantImages.darkBackground
                        : ConstantImages.lightBackground,
                  ),
                  fit: BoxFit.cover,
                  opacity: context.isDark ? 0.35 : 0.25,
                ),
              ),
              clipBehavior: Clip.hardEdge,
              child: BlocBuilder<StorageCubit, StorageState>(
                builder: (context, storageState) {
                  if (storageState is StorageLoading) {
                    return Center(
                      child: LoadingAnimationWidget.staggeredDotsWave(
                        color: ThemingColors.primaryColor,
                        size: 25,
                      ),
                    );
                  } else if (storageState is StorageSucces) {
                    final storageCubit = context.read<StorageCubit>();
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        RefreshIndicator(
                          edgeOffset: 190,
                          strokeWidth: 2,
                          displacement: 0,
                          elevation: 0,
                          color: ThemingColors.primaryColor,
                          backgroundColor: Colors.transparent,
                          onRefresh: () async {
                            await context.read<BakeryTabCubit>().loadAll();
                          },
                          child: BranchPager(
                            branches: storageCubit.branches,
                            storage: true,
                            expandChild: true,
                            floatingIndicator: true,
                            floatingTopOffset: 210,
                            selectedBranchId: storageCubit.storageViewedBranch,
                            showIndicator: true,
                            onBranchChanged: storageCubit.storageBranchChanged,
                            child: CustomScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              slivers: [
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    15,
                                    275,
                                    15,
                                    160,
                                  ),
                                  sliver: SliverMainAxisGroup(
                                    slivers: [
                                      for (final group in StorageHelper.groups.where(
                                            (g) => storageCubit.groupHasVisible(g.items),
                                      )) ...[
                                        SliverToBoxAdapter(
                                          child: _GroupHeader(
                                            title: group.title,
                                            expanded: storageCubit.isGroupExpanded(
                                              group.title,
                                            ),
                                            onTap: () =>
                                                storageCubit.groupExpansionChanged(
                                                  group.title,
                                                  !storageCubit.isGroupExpanded(
                                                    group.title,
                                                  ),
                                                ),
                                          ),
                                        ),
                                        if (storageCubit.isGroupExpanded(
                                          group.title,
                                        ))
                                          SliverPadding(
                                            padding: const EdgeInsets.only(
                                              bottom: 10,
                                            ),
                                            sliver: SliverList.separated(
                                              itemCount: storageCubit
                                                  .visibleItems(group.items)
                                                  .length,
                                              separatorBuilder: (_, _) =>
                                              const SizedBox(height: 10),
                                              itemBuilder: (context, index) {
                                                final String itemName =
                                                storageCubit.visibleItems(
                                                  group.items,
                                                )[index];
                                                return SizedBox(
                                                  key: ValueKey(
                                                    '${storageCubit.storageViewedBranch}|$itemName',
                                                  ),
                                                  width: double.infinity,
                                                  height: cardHeight,
                                                  child: StorageItemCard.myStorage(
                                                    storage: storageCubit.storage,
                                                    itemName: itemName,
                                                    unitFactor: unitFactor,
                                                    unitLabel: unit,
                                                    deficitOnly: storageCubit.deficitOnly,
                                                    addMode: storageCubit.addMode,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          top: indicatorTop,
                          start: screenWidth / 2 + indicatorHalfWidth + indicatorGap,
                          height: indicatorHeight,
                          child: Center(
                            child: TransparentButton(
                              onTap: () => storageCubit.setAddMode(!storageCubit.addMode),
                              buttonHorizontalPading: 0,
                              horizontalPadding: 0,
                              isCircle: true,
                              buttonWidget: Icon(
                                storageCubit.addMode ? Icons.done : Icons.add,
                                color: storageCubit.addMode
                                    ? Colors.green
                                    : ThemingColors.primaryColor,
                                size: 20,
                                fontWeight: storageCubit.addMode ? FontWeight.bold : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  } else if (storageState is StorageFailure) {
                    return const Center(child: Text("Error"));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String title;
  final bool expanded;
  final VoidCallback onTap;

  const _GroupHeader({
    required this.title,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: SizedBox(
        height: 50,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            textDirection: context.locale.languageCode == "ar" ? .rtl : .ltr,
            children: [
              Icon(
                expanded ? Icons.expand_less : Icons.expand_more,
                color: ThemingColors.primaryColor,
              ),
              const SizedBox(width: 16),
              Text(
                title.tr(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}