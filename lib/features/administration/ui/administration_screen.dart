import 'dart:ui' as ui;

import 'package:bakemart/features/administration/logic/administration_cubit/administration_cubit.dart';
import 'package:bakemart/features/administration/logic/administration_screen_cubit/administration_screen_cubit.dart';
import 'package:bakemart/features/administration/ui/widgets/administration_snackbar_listener.dart';
import 'package:bakemart/features/administration/ui/widgets/bakeries_tab.dart';
import 'package:bakemart/features/administration/ui/widgets/goods_tab.dart';
import 'package:bakemart/features/administration/ui/widgets/markets_tab.dart';
import 'package:bakemart/features/administration/ui/widgets/users_tab.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:floating_modern_navbar/floating_modern_navbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/dependency_injection/dependency_injection.dart';
import '../../../core/shared/widgets/transparent_button/transparent_button.dart';
import '../../../core/theming/app_icons.dart';
import '../../../core/theming/theming_colors.dart';
import '../../../core/utils/extensions/context_extensions.dart';

class AdministrationScreen extends StatelessWidget {
  const AdministrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdministrationScreenCubit>();
    final List<FloatingNavBarItem> bottomNavBarItems = [
      FloatingNavBarItem(
        icon: AppIcons.verificationOutlined,
        label: "users".tr(),
        activeIcon: AppIcons.verification,
      ),
      FloatingNavBarItem(
        icon: AppIcons.bakeryOutlined,
        label: "bakeries".tr(),
        activeIcon: AppIcons.bakery,
      ),
      FloatingNavBarItem(
        icon: AppIcons.marketOutlined,
        label: "market".tr(),
        activeIcon: AppIcons.market,
      ),
      FloatingNavBarItem(
        icon: AppIcons.itemsOutlined,
        label: "goods".tr(),
        activeIcon: AppIcons.items,
      ),
    ];
    final List<Widget> tabs = [
      const UsersTab(),
      const BakeriesTab(),
      const MarketsTab(),
      const GoodsTab(),
    ];
    return BlocProvider(
      create: (_) => DependencyInjection.getIt<AdministrationCubit>(),
      child: BlocBuilder<AdministrationScreenCubit, int>(
        builder: (context, selctedIndex) {
          return Scaffold(
            extendBody: true,
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: context.isDark
                  ? ThemingColors.black.withAlpha((0.7 * 255).toInt())
                  : ThemingColors.white.withAlpha((0.8 * 255).toInt()),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
              ),
              titleSpacing: 0,
              leadingWidth: 100,
              centerTitle: true,
              leading: TransparentButton(
                onTap: () {
                  Navigator.pop(context);
                },
                icon: Icons.arrow_back_ios,
                size: 22,
              ),
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(76),
                child: Container(
                  width: double.infinity,
                  height: 76,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: ThemingColors.primaryColor.withAlpha(
                          (0.3 * 255).toInt(),
                        ),
                        width: 5,
                      ),
                    ),
                    borderRadius: .only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                ),
              ),
            ),
            bottomNavigationBar: FloatingModernNavBar(
              height: 80,
              iconSize: 35,
              unselectedLabelStyle: TextStyle(fontSize: 15),
              selectedLabelStyle: TextStyle(fontSize: 15),
              selectedIconScale: 1,
              itemBorderRadius: 50,
              borderRadius: 50,
              elevation: 0,
              shadowColor: Colors.transparent,
              variant: FloatingNavBarVariant.modern,
              backgroundColor: context.isDark
                  ? ThemingColors.black.withAlpha((0.5 * 255).toInt())
                  : ThemingColors.white.withAlpha((0.5 * 255).toInt()),
              borderWidth: 2,
              borderColor: context.isDark
                  ? ThemingColors.white.withAlpha((0.1 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.15 * 255).toInt()),
              selectedItemColor: Colors.transparent,
              selectedLabelColor: ThemingColors.primaryColor,
              splashColor: Colors.transparent,
              currentIndex: selctedIndex,
              onTap: (index) => cubit.changeTab(index),
              items: bottomNavBarItems,
            ),
            body: AdministrationSnackbarListener(
              child: Directionality(
                textDirection: ui.TextDirection.ltr,
                child: IndexedStack(index: selctedIndex, children: tabs),
              ),
            ),
          );
        },
      ),
    );
  }
}