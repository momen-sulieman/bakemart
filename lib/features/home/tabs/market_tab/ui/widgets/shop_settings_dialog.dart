import 'dart:ui';

import 'package:bakemart/core/shared/cubits/location_cubit/location_cubit.dart';
import 'package:bakemart/core/shared/cubits/location_cubit/location_state.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/shared/widgets/location_picker_map/location_picker_map.dart';
import 'package:bakemart/core/shared/widgets/text_form_field/text_form_field.dart';
import 'package:bakemart/core/shared/widgets/transparent_button/transparent_button.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class ShopSettingsDialog extends StatelessWidget {
  const ShopSettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    final MarketTabCubit cubit = context.read<MarketTabCubit>();
    final LocationCubit locationCubit = context.read<LocationCubit>();
    cubit.beginShopSettings();
    return showDialog(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false,
      builder: (_) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: locationCubit),
          ],
          child: const ShopSettingsDialog(),
        );
      },
    );
  }

  void _showAddBranchDialog(BuildContext context, MarketTabCubit cubit) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final locationState = context.read<LocationCubit>().state;
    final double? liveLat = locationState is LocationUpdated
        ? locationState.lat
        : null;
    final double? liveLng = locationState is LocationUpdated
        ? locationState.lng
        : null;
    cubit.beginAddBranch(lat: liveLat, lng: liveLng);

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false,
      builder: (dialogContext) {
        return BlocBuilder<MarketTabCubit, MarketTabState>(
          bloc: cubit,
          builder: (blocContext, _) {
            final bool valid = cubit.addBranchNameValid;
            final bool creating = cubit.isCreatingBranch;
            return BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: blocContext.isDark ? 5 : 7,
                sigmaY: blocContext.isDark ? 5 : 7,
              ),
              child: AlertDialog(
                insetPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 24,
                ),
                titlePadding: const EdgeInsets.only(
                  top: 25,
                  right: 25,
                  left: 25,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 20,
                ),
                actionsPadding: const EdgeInsets.only(
                  bottom: 25,
                  right: 25,
                  left: 25,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    width: 0.2,
                    color: blocContext.isDark
                        ? ThemingColors.white
                        : ThemingColors.black,
                  ),
                ),
                backgroundColor: blocContext.isDark
                    ? ThemingColors.black.withAlpha((0.9 * 255).toInt())
                    : ThemingColors.white.withAlpha((0.7 * 255).toInt()),
                title: Text(
                  "addBranch".tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 65,
                      child: CustomTextFormField(
                        "branchName".tr(),
                        controller: cubit.newBranchNameController,
                        keyBoardType: TextInputType.text,
                        errorText: cubit.addBranchNameExists
                            ? "branchExists".tr()
                            : null,
                        onChanged: cubit.newBranchNameEdited,
                      ),
                    ),
                    Flexible(
                      child: SizedBox(
                        width: double.maxFinite,
                        child: Container(
                          height: screenHeight * 0.4,
                          width: double.infinity,
                          margin: const EdgeInsets.only(top: 20, bottom: 20),
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            color: ThemingColors.primaryColor.withAlpha(
                              (0.2 * 255).toInt(),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: LocationPickerMap.setter(
                            initialLat: cubit.newBranchInitialLat,
                            initialLng: cubit.newBranchInitialLng,
                            deviceLat: liveLat,
                            deviceLng: liveLng,
                            alwaysShow: false,
                            alwaysShowPin: true,
                            independentButtons: true,
                            onSet: (lat, lng) {
                              cubit.setNewBranchLocation(lat: lat, lng: lng);
                            },
                          ),
                        ),
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: "${"note".tr()}: ",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: blocContext.isDark
                                  ? Colors.amber
                                  : Colors.orange,
                            ),
                          ),
                          TextSpan(
                            text: "newBranchNote".tr(),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  Row(
                    children: [
                      valid
                          ? InkWell(
                        hoverColor: Colors.transparent,
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onTap: () {
                          if (creating) return;
                          Navigator.pop(dialogContext);
                        },
                        child: GlassCard(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 6,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 2,
                            horizontal: 10,
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            size: 18,
                            color: ThemingColors.primaryColor,
                          ),
                        ),
                      )
                          : Expanded(
                        child: InkWell(
                          hoverColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () {
                            if (creating) return;
                            Navigator.pop(dialogContext);
                          },
                          child: GlassCard(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 6,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 2,
                            ),
                            child: Icon(
                              Icons.arrow_back,
                              size: 18,
                              color: ThemingColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                      if (valid)
                        Expanded(
                          child: InkWell(
                            hoverColor: Colors.transparent,
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () async {
                              final bool ok = await cubit.addShopBranch();
                              if (ok && dialogContext.mounted) {
                                Navigator.pop(dialogContext);
                              }
                            },
                            child: GlassCard(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: creating
                                  ? SizedBox(
                                height: 18,
                                width: 18,
                                child: Center(
                                  child: SizedBox(
                                    height: 14,
                                    width: 14,
                                    child:
                                    LoadingAnimationWidget.staggeredDotsWave(
                                      size: 18,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                              )
                                  : const Icon(
                                Icons.done,
                                size: 18,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLocationDialog(
      BuildContext context,
      MarketTabCubit cubit,
      String branchId,
      ) {
    final StorageModel? branch = cubit.myStorages
        .where((s) => s.branchId == branchId)
        .firstOrNull;
    if (branch == null) return;
    final locationState = context.read<LocationCubit>().state;
    final double? liveLat = locationState is LocationUpdated
        ? locationState.lat
        : null;
    final double? liveLng = locationState is LocationUpdated
        ? locationState.lng
        : null;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double lat = branch.storageLat ?? 0;
    final double lng = branch.storageLng ?? 0;
    final String title = branch.branchName ?? branch.storageName ?? '';
    cubit.beginBranchLocation();

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 5),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: GoogleFonts.audiowide(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemingColors.primaryColor,
                  ),
                ),
                BlocBuilder<MarketTabCubit, MarketTabState>(
                  bloc: cubit,
                  builder: (_, _) {
                    final bool editing = cubit.isBranchLocationEditing;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: screenHeight * 0.6,
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(vertical: 30),
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            color: ThemingColors.primaryColor.withAlpha(
                              (0.2 * 255).toInt(),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: editing
                              ? LocationPickerMap.setter(
                            key: ValueKey(editing),
                            initialLat: lat,
                            initialLng: lng,
                            deviceLat: liveLat,
                            deviceLng: liveLng,
                            resetLat: lat,
                            resetLng: lng,
                            resetMarkerIcon: Icons.location_on_outlined,
                            alwaysShow: false,
                            hideWhenRecenter: false,
                            onSet: (newLat, newLng) {
                              cubit.updateShopBranchLocation(
                                branchId: branchId,
                                lat: newLat,
                                lng: newLng,
                              );
                              Navigator.pop(dialogContext);
                            },
                          )
                              : LocationPickerMap.viewer(
                            key: ValueKey(editing),
                            initialLat: lat,
                            initialLng: lng,
                            deviceLat: liveLat,
                            deviceLng: liveLng,
                            markers: [
                              MapMarkerData(
                                lat: lat,
                                lng: lng,
                                icon: Icons.location_on_outlined,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TransparentButton(
                              isCircle: true,
                              icon: Icons.arrow_back,
                              size: 25,
                              buttonSize: 35,
                              onTap: () => Navigator.pop(dialogContext),
                            ),
                            const SizedBox(width: 20),
                            TransparentButton(
                              isCircle: true,
                              icon: editing
                                  ? Icons.edit_off_outlined
                                  : Icons.edit_outlined,
                              size: 25,
                              buttonSize: 35,
                              color: editing
                                  ? Colors.redAccent
                                  : ThemingColors.primaryColor,
                              onTap: () =>
                                  cubit.branchLocationEditingMode(!editing),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _backButton(
      BuildContext context,
      MarketTabCubit cubit, {
        required EdgeInsetsGeometry margin,
        required EdgeInsetsGeometry padding,
      }) {
    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () {
        if (cubit.isSavingSettings) return;
        Navigator.pop(context);
      },
      child: GlassCard(
        margin: margin,
        padding: padding,
        child: Icon(
          Icons.arrow_back,
          size: 18,
          color: ThemingColors.primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MarketTabCubit cubit = context.read<MarketTabCubit>();
    final double screenHeight = MediaQuery.of(context).size.height;
    return BlocBuilder<MarketTabCubit, MarketTabState>(
      bloc: cubit,
      builder: (blocContext, _) {
        final List<StorageModel> branches = cubit.settingsBranches;
        final bool showDone = cubit.canSaveShopSettings;
        final bool saving = cubit.isSavingSettings;
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: blocContext.isDark ? 5 : 7,
            sigmaY: blocContext.isDark ? 5 : 7,
          ),
          child: AlertDialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 24,
            ),
            titlePadding: const EdgeInsets.only(top: 25, right: 25, left: 25),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 20,
            ),
            actionsPadding: const EdgeInsets.only(
              bottom: 25,
              right: 25,
              left: 25,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                width: 0.2,
                color: blocContext.isDark
                    ? ThemingColors.white
                    : ThemingColors.black,
              ),
            ),
            backgroundColor: blocContext.isDark
                ? ThemingColors.black.withAlpha((0.9 * 255).toInt())
                : ThemingColors.white.withAlpha((0.7 * 255).toInt()),
            title: Text(
              "manageBranches".tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
            ),
            content: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: screenHeight * 0.5),
              child: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < branches.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            border: i == branches.length - 1
                                ? null
                                : Border(
                              bottom: BorderSide(
                                width: 0.5,
                                color: ThemingColors.primaryColor
                                    .withAlpha((0.2 * 255).toInt()),
                              ),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 10,
                                child: Center(
                                  child: Text(
                                    (branches[i].branchNumber ?? i + 1)
                                        .toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: SizedBox(
                                  height:
                                  cubit.isSettingsNameDuplicate(
                                    branches[i].branchId,
                                  )
                                      ? 60
                                      : 35,
                                  child: CustomTextFormField(
                                    (branches[i].branchNumber ?? i + 1) == 1
                                        ? "main".tr()
                                        : "",
                                    controller: cubit.shopSettingsController(
                                      branches[i].branchId,
                                    ),
                                    keyBoardType: TextInputType.text,
                                    errorText:
                                    cubit.isSettingsNameDuplicate(
                                      branches[i].branchId,
                                    )
                                        ? "branchExists".tr()
                                        : null,
                                    onChanged: (_) =>
                                        cubit.shopSettingsNameEdited(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              InkWell(
                                hoverColor: Colors.transparent,
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () => _showLocationDialog(
                                  blocContext,
                                  cubit,
                                  branches[i].branchId,
                                ),
                                child: GlassCard(
                                  margin: EdgeInsets.zero,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  otherRadius: 30,
                                  dark: true,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        color: ThemingColors.primaryColor,
                                        size: 18,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                        ),
                                        child: Text(
                                          "location".tr(),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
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
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: InkWell(
                      hoverColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () {
                        if (saving) return;
                        _showAddBranchDialog(blocContext, cubit);
                      },
                      child: GlassCard(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Icon(
                          Icons.add,
                          size: 18,
                          color: ThemingColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      if (showDone)
                        _backButton(
                          blocContext,
                          cubit,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          padding: const EdgeInsets.symmetric(
                            vertical: 2,
                            horizontal: 10,
                          ),
                        )
                      else
                        Expanded(
                          child: _backButton(
                            blocContext,
                            cubit,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            padding: const EdgeInsets.symmetric(vertical: 2),
                          ),
                        ),
                      if (showDone)
                        Expanded(
                          child: InkWell(
                            hoverColor: Colors.transparent,
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () async {
                              FocusManager.instance.primaryFocus?.unfocus();
                              final bool ok = await cubit.saveShopSettings();
                              if (ok && blocContext.mounted) {
                                Navigator.pop(blocContext);
                              }
                            },
                            child: GlassCard(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: saving
                                  ? SizedBox(
                                height: 18,
                                width: 18,
                                child: Center(
                                  child: SizedBox(
                                    height: 14,
                                    width: 14,
                                    child:
                                    LoadingAnimationWidget.staggeredDotsWave(
                                      size: 18,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                              )
                                  : const Icon(
                                Icons.done,
                                size: 18,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}