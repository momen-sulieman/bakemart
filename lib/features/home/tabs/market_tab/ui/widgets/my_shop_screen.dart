import 'package:bakemart/core/shared/models/storage_helper.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/widgets/branch_pager/branch_pager.dart';
import 'package:bakemart/core/shared/widgets/storage_item_card/storage_item_card.dart';
import 'package:bakemart/core/shared/widgets/transparent_button/transparent_button.dart';
import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:bakemart/features/home/tabs/market_tab/ui/widgets/shop_onboarding_screen.dart';
import 'package:bakemart/features/home/tabs/market_tab/ui/widgets/shop_settings_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../../../core/theming/theming_colors.dart';
import '../../../../../../core/utils/constants/constant_images.dart';
import '../../../../../../core/utils/extensions/context_extensions.dart';

class MyShopScreen extends StatelessWidget {
  const MyShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MarketTabCubit>();
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double cardHeight = ((screenWidth - 30 - 10) / 2) / 0.8+70;
    const double indicatorTop = 215;
    const double indicatorHeight = 60;
    const double indicatorHalfWidth = 90;
    const double indicatorGap = 30;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 0,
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
          preferredSize: const Size.fromHeight(76),
          child: Container(
            height: 76,
            width: double.infinity,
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
          ),
        ),
      ),
      floatingActionButtonLocation: context.locale.languageCode == "ar"
          ? FloatingActionButtonLocation.startFloat
          : FloatingActionButtonLocation.endFloat,
      floatingActionButton: BlocBuilder<MarketTabCubit, MarketTabState>(
        buildWhen: (previous, current) => current is! MarketTabEditUpdated,
        builder: (context, state) {
          if (state is! MarketTabSuccess ||
              cubit.myStorages.isEmpty ||
              cubit.myShopStorage?.verified != true) {
            return const SizedBox.shrink();
          }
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
                onTap: cubit.toggleAllMyShop,
                buttonWidget: Row(
                  textDirection: context.locale.languageCode == "ar"
                      ? .rtl
                      : .ltr,
                  children: [
                    Icon(
                      cubit.myShopAnyExpanded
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
                        cubit.myShopAnyExpanded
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
        child: BlocBuilder<MarketTabCubit, MarketTabState>(
          buildWhen: (previous, current) => current is! MarketTabEditUpdated,
          builder: (context, state) {
            if (state is MarketTabLoading) {
              return Center(
                child: LoadingAnimationWidget.staggeredDotsWave(
                  color: ThemingColors.primaryColor,
                  size: 25,
                ),
              );
            }
            if (state is MarketTabFailure) {
              return const Center(child: Text("Error"));
            }
            if (state is! MarketTabSuccess) {
              return const SizedBox.shrink();
            }
            final StorageModel? storage = cubit.myShopStorage;
            if (storage == null) {
              return const ShopOnboardingScreen();
            }
            if (!storage.verified) {
              return SizedBox(
                height: screenHeight,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.hourglass_top_rounded,
                      size: 100,
                      color: context.isDark
                          ? ThemingColors.white.withAlpha((0.12 * 255).toInt())
                          : ThemingColors.black.withAlpha((0.12 * 255).toInt()),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        "marketPending".tr(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ThemingColors.primaryColor.withAlpha(
                            (0.6 * 255).toInt(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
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
                    await cubit.init();
                  },
                  child: SwipePager(
                    options: [
                      for (final s in cubit.myStorages)
                        (
                        id: s.branchId,
                        label: s.branchName ?? s.storageName ?? '',
                        ),
                    ],
                    selectedId: storage.branchId,
                    onChanged: cubit.myShopBranchChanged,
                    storage: true,
                    expandChild: true,
                    floatingIndicator: true,
                    floatingTopOffset: 210,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(15, 275, 15, 160),
                          sliver: SliverMainAxisGroup(
                            slivers: [
                              for (final group in StorageHelper.groups) ...[
                                SliverToBoxAdapter(
                                  child: _GroupHeader(
                                    title: group.title,
                                    expanded: cubit.isMyShopGroupExpanded(
                                      group.title,
                                    ),
                                    onTap: () =>
                                        cubit.myShopGroupExpansionChanged(
                                          group.title,
                                          !cubit.isMyShopGroupExpanded(
                                            group.title,
                                          ),
                                        ),
                                  ),
                                ),
                                if (cubit.isMyShopGroupExpanded(group.title))
                                  SliverPadding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    sliver: SliverList.separated(
                                      itemCount: group.items.length,
                                      separatorBuilder: (_, _) =>
                                      const SizedBox(height: 20),
                                      itemBuilder: (context, index) {
                                        final String itemName =
                                        group.items[index];
                                        return SizedBox(
                                          key: ValueKey(
                                            '${storage.branchId}|$itemName',
                                          ),
                                          height: cardHeight,
                                          child: StorageItemCard.myShop(
                                            storage: storage,
                                            itemName: itemName,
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
                      onTap: () => ShopSettingsDialog.show(context),
                      buttonHorizontalPading: 0,
                      horizontalPadding: 0,
                      isCircle: true,
                      buttonWidget: Icon(
                        Icons.settings_outlined,
                        color: ThemingColors.primaryColor,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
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
            textDirection: context.locale.languageCode == "ar"
                ? .rtl
                : .ltr,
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
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}