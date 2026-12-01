import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/widgets/transparent_button/transparent_button.dart';
import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:bakemart/features/home/tabs/market_tab/ui/widgets/products_view_screen.dart';
import 'package:bakemart/features/home/tabs/market_tab/ui/widgets/supplier_list_tile.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:wheel_picker/wheel_picker.dart';

import '../../../../../../core/theming/theming_colors.dart';
import '../../../../../../core/utils/constants/constant_images.dart';
import '../../../../../../core/utils/extensions/context_extensions.dart';
import '../../logic/supplier_division_cubit/supplier_division_cubit.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MarketTabCubit>();
    final double screenHeight = MediaQuery.of(context).size.height;
    final filterItems = ["viewSuppliers", "viewProducts"];
    return BlocProvider(
      create: (_) => SupplierDivisionCubit(),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: context.isDark
              ? ThemingColors.black.withAlpha((0.7 * 255).toInt())
              : ThemingColors.white.withAlpha((0.8 * 255).toInt()),
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50),
              bottomRight: Radius.circular(50),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(20),
            child: Container(
              height: 75,
              width: .infinity,
              padding: .only(bottom: 10),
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
              child: Row(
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
                      border: .all(
                        width: 0.3,
                        color: ThemingColors.primaryColor,
                      ),
                    ),
                    child: SizedBox(
                      height: 60,
                      width: context.locale.languageCode == "ar" ? 90 : 100,
                      child: WheelPicker(
                        looping: false,
                        controller: WheelPickerController(
                          itemCount: 2,
                          initialIndex: cubit.viewSuppliers ? 0 : 1,
                        ),
                        style: WheelPickerStyle(
                          itemExtent: 19,
                          surroundingOpacity: context.isDark ? 0.5 : 0.3,
                          diameterRatio: 20,
                        ),
                        onIndexChanged: (index, _) {
                          cubit.switchView(index);
                        },
                        builder: (context, index) => Center(
                          child: Text(
                            filterItems[index].tr(),
                            style: TextStyle(
                              fontSize: context.locale.languageCode == "ar"
                                  ? 12
                                  : 11,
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
              ),
            ),
          ),
        ),
        floatingActionButtonLocation: context.locale.languageCode == "ar"
            ? .startFloat
            : .endFloat,
        floatingActionButton: BlocBuilder<MarketTabCubit, MarketTabState>(
          builder: (context, state) {
            if (state is! MarketTabSuccess || cubit.viewSuppliers) {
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
                  onTap: cubit.toggleAll,
                  buttonWidget: Row(
                    textDirection: context.locale.languageCode == "ar"
                        ? .rtl
                        : .ltr,
                    children: [
                      Icon(
                        cubit.anyExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: ThemingColors.primaryColor,
                        fontWeight: .bold,
                        size: 20,
                      ),
                      SizedBox(width: 5),
                      SizedBox(
                        width: 65,
                        child: Text(
                          cubit.anyExpanded
                              ? "shrinkAll".tr()
                              : "expandAll".tr(),
                          textAlign: .center,
                          style: TextStyle(
                            fontSize: context.locale.languageCode == "ar"
                                ? 13
                                : 12,
                            fontWeight: .bold,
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
                return Center(child: Text("Something went wrong"));
              }
              if (!cubit.viewSuppliers) {
                return const ProductsViewScreen();
              }
              if (cubit.allStorages.isEmpty) {
                return Center(child: Text("No suppliers"));
              }
              return SingleChildScrollView(
                padding: .zero,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (_, index) {
                    final StorageModel supplier = cubit.allStorages[index];
                    return SupplierListTile(supplier: supplier);
                  },
                  separatorBuilder: (_, _) {
                    return SizedBox();
                  },
                  itemCount: cubit.allStorages.length,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}