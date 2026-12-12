import 'dart:io';
import 'dart:ui';

import 'package:bakemart/core/dependency_injection/dependency_injection.dart';
import 'package:bakemart/core/shared/cubits/location_cubit/location_cubit.dart';
import 'package:bakemart/core/shared/cubits/location_cubit/location_state.dart';
import 'package:bakemart/core/shared/models/storage_helper.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/shared/widgets/location_picker_map/location_picker_map.dart';
import 'package:bakemart/core/shared/widgets/storage_item_card/storage_item_card.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/logic/supabase_image_cubit/supabase_image_cubit.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/ui/supabase_image.dart';
import 'package:bakemart/core/shared/widgets/text_form_field/text_form_field.dart';
import 'package:bakemart/core/shared/widgets/transparent_button/transparent_button.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/enums/buckts.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class CreateShopScreen extends StatelessWidget {
  const CreateShopScreen({super.key});

  static Future<void> show(BuildContext context) {
    final MarketTabCubit cubit = context.read<MarketTabCubit>();
    final LocationCubit locationCubit =
    DependencyInjection.getIt<LocationCubit>();
    final locationState = locationCubit.state;
    cubit.beginShopCreation(
      lat: locationState is LocationUpdated ? locationState.lat : null,
      lng: locationState is LocationUpdated ? locationState.lng : null,
    );
    return showDialog(
      barrierColor: Colors.transparent,
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: locationCubit),
        ],
        child: const CreateShopScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final MarketTabCubit cubit = context.read<MarketTabCubit>();
    final bool isAr = context.locale.languageCode == "ar";

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) cubit.endShopCreation();
      },
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: context.isDark ? 10 : 15,
          sigmaY: context.isDark ? 10 : 15,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 30,horizontal: 15),
          child: Material(
            color: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.only(
                    top: 10,
                    bottom: 10,
                    left: isAr ? 0 : 20,
                    right: isAr ? 20 : 0,
                  ),
                  dark: true,
                  responsive: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "createYourShop".tr(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TransparentButton(
                        onTap: () => Navigator.pop(context),
                        icon: Icons.close,
                        isCircle: true,
                        size: 20,
                        color: Colors.redAccent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                BlocProvider(
                  create: (_) => DependencyInjection.getIt<SupabaseImageCubit>(
                    param1: Buckets.marketsImages,
                    param2: null,
                  ),
                  child: Builder(
                    builder: (imageContext) {
                      return Center(
                        child: Stack(
                          children: [
                            Container(
                              width: screenWidth * 0.32,
                              height: screenWidth * 0.32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: context.isDark
                                    ? ThemingColors.darkGrey
                                    : Colors.grey,
                              ),
                              child: const ClipOval(
                                child: SupabaseImage(addIconSize: 40),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 5,
                              child: InkWell(
                                hoverColor: Colors.transparent,
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () {
                                  imageContext
                                      .read<SupabaseImageCubit>()
                                      .pickImage(false);
                                },
                                child: Container(
                                  height: 30,
                                  width: 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: ThemingColors.primaryColor
                                        .withAlpha((0.3 * 255).toInt()),
                                  ),
                                  child: const Icon(Icons.add, size: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GlassCard(
                        margin: EdgeInsets.zero,
                        padding: const EdgeInsets.all(10),
                        radius: 15,
                        otherRadius: 15,
                        child: Text(
                          "locationNote".tr(),
                          style: TextStyle(fontSize: isAr ? 14 : 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 35,
                        child: CustomTextFormField(
                          "shopName".tr(),
                          controller: cubit.shopNameController,
                          onChanged: cubit.onShopNameSet,
                        ),
                      ),
                    ),
                    InkWell(
                      hoverColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () {
                        cubit.shopLocationEditingMode(
                          !cubit.isShopLocationEditing,
                        );
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        margin: isAr
                            ? const EdgeInsets.only(right: 10)
                            : const EdgeInsets.only(left: 10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.isDark
                              ? ThemingColors.black.withAlpha(
                            (0.8 * 255).toInt(),
                          )
                              : ThemingColors.white.withAlpha(
                            (0.7 * 255).toInt(),
                          ),
                          border: Border.all(
                            color: context.isDark
                                ? ThemingColors.white.withAlpha(
                              (0.2 * 255).toInt(),
                            )
                                : ThemingColors.black.withAlpha(
                              (0.2 * 255).toInt(),
                            ),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 23,
                          color: ThemingColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                BlocBuilder<MarketTabCubit, MarketTabState>(
                  builder: (context, state) {
                    if (!cubit.isShopLocationEditing) {
                      return const SizedBox();
                    }
                    final locationState = context.read<LocationCubit>().state;
                    final double? liveLat = locationState is LocationUpdated
                        ? locationState.lat
                        : null;
                    final double? liveLng = locationState is LocationUpdated
                        ? locationState.lng
                        : null;
                    return Container(
                      height: screenHeight * 0.5,
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 10),
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(
                        color: ThemingColors.primaryColor.withAlpha(
                          (0.2 * 255).toInt(),
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: LocationPickerMap.setter(
                        initialLat: cubit.shopLat,
                        initialLng: cubit.shopLng,
                        deviceLat: liveLat,
                        deviceLng: liveLng,
                        alwaysShow: true,
                        onPositionChanged: (lat, lng) {
                          cubit.updatePendingShopLocation(lat: lat, lng: lng);
                        },
                        onSet: (lat, lng) {
                          cubit.updatePendingShopLocation(lat: lat, lng: lng);
                          cubit.shopLocationEditingMode(false);
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GlassCard(
                        margin: EdgeInsets.zero,
                        padding: const EdgeInsets.all(10),
                        radius: 15,
                        otherRadius: 15,
                        child: Text(
                          "branchNameNote".tr(),
                          style: TextStyle(fontSize: isAr ? 14 : 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 35,
                  child: CustomTextFormField(
                    "branchName".tr(),
                    controller: cubit.shopBranchNameController,
                    onChanged: cubit.onShopBranchNameSet,
                  ),
                ),
                const SizedBox(height: 10),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "${"note".tr()}: ",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: context.isDark ? Colors.amber : Colors.orange,
                        ),
                      ),
                      TextSpan(
                        text: "mainBranchNote".tr(),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                BlocBuilder<MarketTabCubit, MarketTabState>(
                  builder: (context, state) {
                    final bool captured =
                        cubit.pendingShopCertificateImage != null;
                    return GlassCard(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 5,
                      ),
                      orange: !captured,
                      green: captured,
                      responsive: true,
                      child: SizedBox(
                        width: (screenWidth * 0.5) - 60,
                        child: Text(
                          "photographicConfirmation".tr(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isAr ? 18 : 16,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                BlocBuilder<MarketTabCubit, MarketTabState>(
                  builder: (context, state) {
                    final bool captured =
                        cubit.pendingShopCertificateImage != null;
                    return InkWell(
                      hoverColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () async {
                        final XFile? picked = await ImagePicker().pickImage(
                          source: ImageSource.camera,
                          preferredCameraDevice: CameraDevice.rear,
                          imageQuality: 85,
                        );
                        if (picked == null) return;
                        cubit.setShopCertificateImage(File(picked.path));
                      },
                      child: GlassCard(
                        margin: EdgeInsets.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        radius: 20,
                        otherRadius: 20,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 15,
                                bottom: 5,
                              ),
                              child: Text(
                                "pictureShop".tr(),
                                style: TextStyle(fontSize: isAr ? 14 : 12),
                              ),
                            ),
                            GlassCard(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              padding: EdgeInsets.zero,
                              otherRadius: 25,
                              orange: !captured,
                              green: captured,
                              child: SizedBox(
                                height: 30,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.linked_camera,
                                      color: ThemingColors.primaryColor,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      captured
                                          ? "recapture".tr()
                                          : "captureShop".tr(),
                                      style: TextStyle(
                                        fontSize: isAr ? 14 : 12,
                                        fontWeight: FontWeight.bold,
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
                ),
                BlocBuilder<MarketTabCubit, MarketTabState>(
                  builder: (context, state) {
                    final StorageModel storage = cubit.shopCreationStorage;
                    final bool valid = cubit.shopItemsValidity;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GlassCard(
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 5,
                          ),
                          orange: !valid,
                          green: valid,
                          responsive: true,
                          child: SizedBox(
                            width: (screenWidth * 0.5) - 60,
                            child: Text(
                              "shopItems".tr(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: isAr ? 18 : 16,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: screenHeight * 0.6,
                          child: Directionality(
                            textDirection: isAr
                                ? .rtl
                                : .ltr,
                            child: PageView.builder(
                              controller: cubit.shopItemsPageController,
                              itemCount: StorageHelper.allItems.length,
                              onPageChanged: cubit.onShopItemsPageChanged,
                              itemBuilder: (context, index) {
                                final String itemName =
                                StorageHelper.allItems[index];
                                return StorageItemCard.myShop(
                                  key: ValueKey('${storage.branchId}|$itemName'),
                                  storage: storage,
                                  itemName: itemName,
                                  wide: true,
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Directionality(
                            textDirection: isAr ? .rtl : .ltr,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TransparentButton(
                                  onTap: cubit.goToFirstShopItem,
                                  buttonHorizontalPading: 0,
                                  verticalPadding: 0,
                                  horizontalPadding: 0,
                                  buttonSize: 22,
                                  icon: Icons.first_page,
                                  size: 20,
                                  isCircle: true,
                                  color: ThemingColors.primaryColor,
                                ),
                                const SizedBox(width: 30),
                                TransparentButton(
                                  onTap: cubit.previousShopItem,
                                  buttonHorizontalPading: 0,
                                  verticalPadding: 0,
                                  horizontalPadding: 0,
                                  buttonSize: 12,
                                  icon: Icons.chevron_left,
                                  size: 16,
                                  isCircle: true,
                                  color: ThemingColors.primaryColor,
                                ),
                                const SizedBox(width: 20),
                                Text(
                                  "${cubit.shopItemsPage + 1} / ${StorageHelper.allItems.length}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueGrey,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                TransparentButton(
                                  onTap: cubit.nextShopItem,
                                  buttonHorizontalPading: 0,
                                  verticalPadding: 0,
                                  horizontalPadding: 0,
                                  buttonSize: 12,
                                  icon: Icons.chevron_right,
                                  size: 16,
                                  isCircle: true,
                                  color: ThemingColors.primaryColor,
                                ),
                                const SizedBox(width: 30),
                                TransparentButton(
                                  onTap: cubit.goToLastShopItem,
                                  buttonHorizontalPading: 0,
                                  verticalPadding: 0,
                                  horizontalPadding: 0,
                                  buttonSize: 22,
                                  icon: Icons.last_page,
                                  size: 20,
                                  isCircle: true,
                                  color: ThemingColors.primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 25),
                  child: Directionality(
                    textDirection: isAr ? .rtl : .ltr,
                    child: BlocBuilder<MarketTabCubit, MarketTabState>(
                      builder: (context, state) {
                        final bool valid = cubit.shopFormValidity;
                        return Row(
                          children: [
                            InkWell(
                              splashColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              onTap: () => Navigator.pop(context),
                              child: GlassCard(
                                margin: isAr
                                    ? const EdgeInsets.only(left: 10)
                                    : const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 5,
                                ),
                                dark: true,
                                child: const Icon(Icons.arrow_back, size: 18),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                splashColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () {
                                  if (!valid) return;
                                  cubit.createShop();
                                  Navigator.pop(context);
                                },
                                child: GlassCard(
                                  margin: EdgeInsets.zero,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                  ),
                                  dark: !valid,
                                  green: valid,
                                  child: Text(
                                    "createYourShop".tr(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}