import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:bakemart/features/home/tabs/market_tab/ui/widgets/market_screen.dart';
import 'package:bakemart/features/home/tabs/market_tab/ui/widgets/my_shop_screen.dart';
import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../../core/shared/cubits/location_cubit/location_cubit.dart';
import '../../../../../core/shared/widgets/cart/logic/cart_cubit/cart_cubit.dart';
import '../../../../../core/shared/widgets/cart/ui/cart_screen.dart';
import '../../../../../core/shared/widgets/market_filter_popup/market_filter_popup.dart';
import '../../../../../core/shared/widgets/transparent_button/transparent_button.dart';
import '../../../../../core/theming/theming_colors.dart';
import '../../../../../core/utils/extensions/context_extensions.dart';

final GlobalKey _filterButtonKey = GlobalKey();

class MarketTabScreen extends StatelessWidget {
  const MarketTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        extendBody: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leadingWidth: 100,
          leading: TransparentButton(
            onTap: () {
              final cartCubit = context.read<CartCubit>();
              final locationCubit = context.read<LocationCubit>();
              showDialog(
                context: context,
                barrierColor: context.isDark
                    ? ThemingColors.black.withAlpha((0.5 * 255).toInt())
                    : ThemingColors.white.withAlpha((0.3 * 255).toInt()),
                builder: (dialogContext) {
                  return MultiBlocProvider(
                    providers: [
                      BlocProvider.value(value: cartCubit),
                      BlocProvider.value(value: locationCubit),
                    ],
                    child: const CartScreen(),
                  );
                },
              );
            },
            icon: Icons.shopping_cart_outlined,
            size: 25,
          ),
          title: SizedBox(
            width: 170,
            child: Center(
              child: ButtonsTabBar(
                duration: 0,
                buttonMargin: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 4,
                ),
                splashColor: Colors.transparent,
                backgroundColor: Colors.transparent,
                unselectedBackgroundColor: context.isDark
                    ? ThemingColors.lightGrey.withAlpha((0.15 * 255).toInt())
                    : ThemingColors.darkGrey.withAlpha((0.09 * 255).toInt()),
                contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                radius: 50,
                borderWidth: 3,
                borderColor: ThemingColors.primaryColor.withAlpha(
                  (0.3 * 255).toInt(),
                ),
                unselectedBorderColor: Colors.transparent,
                labelStyle: TextStyle(
                  color: ThemingColors.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: context.locale.languageCode == "ar" ? 15 : 13,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: context.locale.languageCode == "ar" ? 15 : 13,
                  color: context.isDark
                      ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                      : ThemingColors.darkGrey.withAlpha((0.5 * 255).toInt()),
                ),
                tabs: [
                  Tab(text: "market".tr()),
                  Tab(text: "myShop".tr()),
                ],
              ),
            ),
          ),
          actions: [
            Builder(
              builder: (leadingContext) {
                final TabController tabController = DefaultTabController.of(
                  leadingContext,
                );
                return AnimatedBuilder(
                  animation: tabController.animation!,
                  builder: (_, _) {
                    if (tabController.animation!.value < 0.5) {
                      return TransparentButton(
                        key: _filterButtonKey,
                        onTap: () => MarketFilterPopup.show(
                          leadingContext,
                          _filterButtonKey,
                        ),
                        icon: Icons.filter_list,
                        size: 25,
                      );
                    }
                    return BlocBuilder<MarketTabCubit, MarketTabState>(
                      builder: (blocContext, _) {
                        final MarketTabCubit cubit =
                        blocContext.read<MarketTabCubit>();
                        final bool editing = cubit.editMode;
                        final bool changed = cubit.storageUpdated;
                        if (cubit.myStorages.isEmpty || cubit.myShopStorage?.verified != true) {
                          return const SizedBox.shrink();
                        }
                        return TransparentButton(
                          onTap: cubit.isUpdatingStorage
                              ? null
                              : () => cubit.setEditMode(!cubit.editMode),
                          buttonWidget: cubit.isUpdatingStorage
                              ? LoadingAnimationWidget.staggeredDotsWave(
                            color: Colors.green,
                            size: 20,
                          )
                              : Icon(
                            editing
                                ? (changed ? Icons.done : Icons.close)
                                : Icons.edit,
                            color: editing
                                ? (changed
                                ? Colors.green
                                : Colors.redAccent)
                                : ThemingColors.primaryColor,
                            size: 25,
                            fontWeight: editing ? FontWeight.bold : null,
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
        body: const TabBarView(children: [MarketScreen(), MyShopScreen()]),
      ),
    );
  }
}