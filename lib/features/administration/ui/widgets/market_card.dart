import 'dart:ui' as ui;

import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/administration/ui/widgets/verification_buttons.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/cubits/location_cubit/location_cubit.dart';
import '../../../../core/shared/cubits/location_cubit/location_state.dart';
import '../../../../core/shared/widgets/location_picker_map/location_picker_map.dart';
import '../../../../core/shared/widgets/supabase_image/ui/supabase_image.dart';
import '../../../../core/shared/widgets/transparent_button/transparent_button.dart';
import '../../../../core/utils/enums/buckts.dart';
import '../../logic/administration_cubit/administration_cubit.dart';

class MarketCard extends StatelessWidget {
  final StorageModel market;

  const MarketCard({required this.market, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(
          width: 2,
          color: context.isDark
              ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
              : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
        ),
        borderRadius: BorderRadius.circular(40),
        color: context.isDark
            ? ThemingColors.black.withAlpha((0.6 * 255).toInt())
            : ThemingColors.white.withAlpha((0.8 * 255).toInt()),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: ThemingColors.primaryColor.withAlpha(
                    (0.3 * 255).toInt(),
                  ),
                  child: ClipOval(
                    child: SupabaseImageProvider(
                      filePath:Buckets.marketsImages,
                      fileName: market.ownerId,
                      addIconSize: 24,
                      cacheWidth: 75,
                      cacheHeight: 75,
                      iconSize: 18,
                      loadingIconSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      market.storageName??"",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      market.branchName??"",
                      style: TextStyle(
                        fontSize: 11,
                        color: context.isDark
                            ? ThemingColors.white.withAlpha((0.6 * 255).toInt())
                            : ThemingColors.black.withAlpha(
                          (0.5 * 255).toInt(),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                InkWell(
                  splashColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: () {
                    final locationCubit = context.read<LocationCubit>();
                    showDialog(
                      context: context,
                      barrierColor: context.isDark
                          ? ThemingColors.black.withAlpha((0.5 * 255).toInt())
                          : ThemingColors.white.withAlpha((0.3 * 255).toInt()),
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
                                  filter: .blur(sigmaX: 5, sigmaY: 5),
                                  child: Directionality(
                                    textDirection: ui.TextDirection.ltr,
                                    child: Column(
                                      mainAxisAlignment: .center,
                                      children: [
                                        Row(
                                          mainAxisAlignment: .end,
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
                                            child: LocationPickerMap.viewer(
                                              initialLat:
                                              liveLat ?? market.storageLat??0,
                                              initialLng:
                                              liveLng ?? market.storageLng??0,
                                              deviceLat: liveLat,
                                              deviceLng: liveLng,
                                              markers: [
                                                MapMarkerData(
                                                  lat: market.storageLat??0,
                                                  lng: market.storageLng??0,
                                                  icon: Icons.location_pin,
                                                  color: ThemingColors
                                                      .primaryColor,
                                                ),
                                              ],
                                            ),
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
                  child: Column(
                    children: [
                      Icon(
                        Icons.location_pin,
                        size: 30,
                        color: ThemingColors.primaryColor,
                      ),
                      Text(
                        "${market.branchNumber}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              color: context.isDark
                  ? ThemingColors.white.withAlpha((0.1 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.1 * 255).toInt()),
              border: Border(
                top: BorderSide(
                  width: 1,
                  color: context.isDark
                      ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
                      : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: ThemingColors.primaryColor.withAlpha(
                      (0.3 * 255).toInt(),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: .circular(30),
                    child: SupabaseImageProvider(
                      filePath:Buckets.marketConfirmationImages,
                      fileName: market.ownerId,
                      addIconSize: 24,
                      cacheWidth: 75,
                      cacheHeight: 75,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                VerificationButtons(
                  targetId: market.ownerId??"",
                  action: AdministrationAction.market,
                  verifyLabel: "verify".tr(),
                  onReject: () => context.read<AdministrationCubit>().setMarketVerification(
                    marketId: market.ownerId??"",
                    verify: false,
                  ),
                  onVerify: () => context.read<AdministrationCubit>().setMarketVerification(
                    marketId: market.ownerId??"",
                    verify: true,
                  ),
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}