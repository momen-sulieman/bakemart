import 'dart:ui' as ui;

import 'package:bakemart/core/shared/models/home_screen_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/ui/supabase_image.dart';
import 'package:bakemart/core/shared/widgets/transparent_button/transparent_button.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/home/tabs/home_tab/ui/widgets/scroll_arrow.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../core/dependency_injection/dependency_injection.dart';
import '../../../../../../core/routing/app_routes.dart';
import '../../../../../../core/shared/cubits/location_cubit/location_cubit.dart';
import '../../../../../../core/shared/cubits/location_cubit/location_state.dart';
import '../../../../../../core/shared/cubits/scroll_cubit/scroll_cubit.dart';
import '../../../../../../core/shared/models/bakery_model.dart';
import '../../../../../../core/shared/widgets/location_picker_map/location_picker_map.dart';
import '../../../../../../core/theming/theming_colors.dart';
import '../../../../../../core/utils/enums/buckts.dart';

class BakeryListTile extends StatelessWidget {
  final int? numberOfBranches;
  final HomeDataBakeriesModel bakery;
  final VoidCallback? onTap;
  final List<BakeryModel> branches;

  const BakeryListTile({
    required this.bakery,
    this.numberOfBranches,
    this.onTap,
    this.branches = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double avatarRadius = 17;
    final double avatarDiameter = avatarRadius * 2;
    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap:
          onTap ??
          () {
            Navigator.pushNamed(
              context,
              AppRoutes.bakeryDetails.route,
              arguments: bakery,
            );
          },
      child: GlassCard(
        margin: .symmetric(horizontal: 25, vertical: 5),
        padding: .only(top: 10, bottom: 10, left: 15, right: 5),
        radius: 40,
        otherRadius: numberOfBranches == null ? 10 : 50,
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: .start,
                children: [
                  Container(
                    height: 75,
                    width: 90,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: .only(
                        topLeft: .circular(35),
                        topRight: .circular(numberOfBranches == null ? 5 : 35),
                        bottomRight: .circular(35),
                        bottomLeft: .circular(
                          numberOfBranches == null ? 5 : 35,
                        ),
                      ),
                      color: ThemingColors.primaryColor.withAlpha(
                        (0.2 * 255).toInt(),
                      ),
                    ),
                    child: SupabaseImageProvider(
                      filePath: Buckets.bakeriesImages,
                      fileName: bakery.bakeryModel.bakeryId,
                      addIconSize: 24,
                      cacheWidth: 75,
                      cacheHeight: 75,
                    ),
                  ),
                  Padding(
                    padding: .only(top: 7),
                    child: Row(
                      children: [
                        Text(
                          bakery.bakeryRate.toString(),
                          style: TextStyle(fontSize: 11,fontWeight: .bold),
                        ),
                        SizedBox(width: 5),
                        ...List.generate(5, (starIndex) {
                          final double rate = bakery.bakeryRate;
                          final double starValue = rate - starIndex;

                          if (starValue >= 0.95) {
                            return Icon(
                              Icons.star,
                              color: context.isDark
                                  ? Colors.amber
                                  : Colors.orange,
                              size: 11,
                            );
                          } else if (starValue >= 0.05) {
                            return Icon(
                              Icons.star_half,
                              color: context.isDark
                                  ? Colors.amber
                                  : Colors.orange,
                              size: 11,
                            );
                          } else {
                            return Icon(
                              Icons.star_border,
                              color: context.isDark
                                  ? Colors.amber
                                  : Colors.orange,
                              size: 11,
                            );
                          }
                        }),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Padding(
                      padding: .only(left: 10, bottom: 2),
                      child: Text(
                        bakery.bakeryModel.bakeryName,
                        style: TextStyle(fontSize: 15, fontWeight: .bold),
                      ),
                    ),
                    Padding(
                      padding: .only(left: 10),
                      child: Row(
                        children: [
                          Text(
                            numberOfBranches == null
                                ? "branch".tr()
                                : "branches".tr(),
                            style: TextStyle(
                              fontSize: 10,
                              color: context.isDark
                                  ? ThemingColors.white.withAlpha(
                                      (0.5 * 255).toInt(),
                                    )
                                  : ThemingColors.black.withAlpha(
                                      (0.4 * 255).toInt(),
                                    ),
                            ),
                          ),
                          Text(
                            ":",
                            style: TextStyle(
                              fontSize: 10,
                              color: context.isDark
                                  ? ThemingColors.white.withAlpha(
                                      (0.5 * 255).toInt(),
                                    )
                                  : ThemingColors.black.withAlpha(
                                      (0.4 * 255).toInt(),
                                    ),
                            ),
                          ),
                          SizedBox(width: 5),
                          numberOfBranches == null
                              ? Flexible(
                                  child: Padding(
                                    padding: .only(right: 10),
                                    child: Text(
                                      bakery.bakeryModel.branchName,
                                      overflow: .ellipsis,
                                      maxLines: 1,
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  ),
                                )
                              : Text("$numberOfBranches"),
                        ],
                      ),
                    ),
                    if (numberOfBranches == null)
                      BlocProvider(
                        key: ValueKey(
                          '${bakery.bakeryModel.bakeryId}_${bakery.productModelList.length}',
                        ),
                        create: (_) => DependencyInjection.getIt<ScrollCubit>(
                          param1: bakery.productModelList.length,
                          param2: Axis.horizontal,
                        ),
                        child: Builder(
                          builder: (context) {
                            final cubit = context.read<ScrollCubit>();
                            final Color arrowBackground = context.isDark
                                ? ThemingColors.black
                                : ThemingColors.white;
                            return Padding(
                              padding: .only(top: 15,left: 10),
                              child: BlocBuilder<ScrollCubit, ScrollArrows>(
                                builder: (context, arrows) {
                                  return Row(
                                    children: [
                                      Flexible(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: .circular(50),
                                            border: .all(
                                              width: 1,
                                              color: context.isDark
                                                  ? ThemingColors.white
                                                        .withAlpha(
                                                          (0.1 * 255).toInt(),
                                                        )
                                                  : ThemingColors.black
                                                        .withAlpha(
                                                          (0.12 * 255).toInt(),
                                                        ),
                                            ),
                                            color: context.isDark
                                                ? ThemingColors.black.withAlpha(
                                                    (0.4 * 255).toInt(),
                                                  )
                                                : ThemingColors.white.withAlpha(
                                                    (0.5 * 255).toInt(),
                                                  ),
                                          ),
                                          height: avatarDiameter + 20,
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              NotificationListener<
                                                ScrollMetricsNotification
                                              >(
                                                onNotification: (notification) {
                                                  cubit.updateFromMetrics(
                                                    notification.metrics,
                                                  );
                                                  return false;
                                                },
                                                child: Padding(
                                                  padding: .symmetric(
                                                    horizontal: 15,
                                                  ),
                                                  child: ListView.separated(
                                                    controller:
                                                        cubit.controller,
                                                    scrollDirection:
                                                        Axis.horizontal,
                                                    padding: .zero,
                                                    physics:
                                                        const BouncingScrollPhysics(),
                                                    itemCount: bakery
                                                        .productModelList
                                                        .length,
                                                    separatorBuilder: (_, _) =>
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                    itemBuilder: (context, index) {
                                                      final product = bakery
                                                          .productModelList[index];
                                                      return CircleAvatar(
                                                        key: ValueKey(
                                                          product.productId,
                                                        ),
                                                        radius: avatarRadius,
                                                        backgroundColor:
                                                            ThemingColors
                                                                .primaryColor
                                                                .withAlpha(
                                                                  (0.2 * 255)
                                                                      .toInt(),
                                                                ),
                                                        child: ClipOval(
                                                          child: SizedBox.square(
                                                            dimension:
                                                                avatarDiameter,
                                                            child: SupabaseImageProvider(
                                                              filePath: Buckets
                                                                  .productsImages,
                                                              fileName: product
                                                                  .productId,
                                                              iconSize:
                                                                  avatarRadius *
                                                                  0.8,
                                                              loadingIconSize:
                                                                  avatarRadius *
                                                                  0.8,
                                                              iconLightOpacity:
                                                                  0.1,
                                                              iconDarkOpacity:
                                                                  0.2,
                                                              cacheWidth: 75,
                                                              cacheHeight: 75,
                                                            ),
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: ScrollArrow(
                                                  visible: arrows.start,
                                                  icon: Icons.chevron_left,
                                                  onTap: cubit.scrollBackward,
                                                  backgroundColor:
                                                      arrowBackground,
                                                ),
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: ScrollArrow(
                                                  visible: arrows.end,
                                                  icon: Icons.chevron_right,
                                                  onTap: cubit.scrollForward,
                                                  backgroundColor:
                                                      arrowBackground,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      GlassCard(
                                        margin: .only(left: 5),
                                        padding: .symmetric(
                                          horizontal: 6,
                                          vertical: 1,
                                        ),
                                        otherRadius: 30,
                                        dark: true,
                                        child: Text(
                                          bakery.productModelList.length
                                              .toString(),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: .bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              InkWell(
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () {
                  final locationCubit = context.read<LocationCubit>();
                  final bool isMulti =
                      numberOfBranches != null && branches.isNotEmpty;
                  final List<MapMarkerData> mapMarkers = isMulti
                      ? branches
                            .map(
                              (branch) => MapMarkerData(
                                lat: branch.bakeryLat,
                                lng: branch.bakeryLng,
                                icon: Icons.location_pin,
                                color: ThemingColors.black,
                              ),
                            )
                            .toList()
                      : [
                          MapMarkerData(
                            lat: bakery.bakeryModel.bakeryLat,
                            lng: bakery.bakeryModel.bakeryLng,
                            icon: Icons.location_pin,
                            color: ThemingColors.black,
                          ),
                        ];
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
                                filter: ui.ImageFilter.blur(
                                  sigmaX: 5,
                                  sigmaY: 5,
                                ),
                                child: Directionality(
                                  textDirection: ui.TextDirection.ltr,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TransparentButton(
                                            onTap: () => Navigator.pop(context),
                                            icon: Icons.close,
                                            color: Colors.redAccent,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                      Dialog(
                                        insetPadding: const EdgeInsets.all(20),
                                        backgroundColor: Colors.transparent,
                                        child: SizedBox(
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height *
                                              0.6,
                                          child: LocationPickerMap.viewer(
                                            initialLat: isMulti
                                                ? bakery.bakeryModel.bakeryLat
                                                : liveLat ??
                                                      bakery
                                                          .bakeryModel
                                                          .bakeryLat,
                                            initialLng: isMulti
                                                ? bakery.bakeryModel.bakeryLng
                                                : liveLng ??
                                                      bakery
                                                          .bakeryModel
                                                          .bakeryLng,
                                            deviceLat: liveLat,
                                            deviceLng: liveLng,
                                            markers: mapMarkers,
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
                child: Icon(
                  numberOfBranches == null
                      ? Icons.location_pin
                      : Icons.map_outlined,
                  color: ThemingColors.primaryColor,
                  size: numberOfBranches == null ? 33 : 25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
