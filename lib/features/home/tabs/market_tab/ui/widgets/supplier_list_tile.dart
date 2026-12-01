import 'dart:ui' as ui;

import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../../core/dependency_injection/dependency_injection.dart';
import '../../../../../../core/shared/cubits/location_cubit/location_cubit.dart';
import '../../../../../../core/shared/cubits/location_cubit/location_state.dart';
import '../../../../../../core/shared/cubits/scroll_cubit/scroll_cubit.dart';
import '../../../../../../core/shared/models/storage_helper.dart';
import '../../../../../../core/shared/widgets/branch_pager/branch_pager.dart';
import '../../../../../../core/shared/widgets/glass_card/glass_card.dart';
import '../../../../../../core/shared/widgets/location_picker_map/location_picker_map.dart';
import '../../../../../../core/shared/widgets/supabase_image/ui/supabase_image.dart';
import '../../../../../../core/shared/widgets/transparent_button/transparent_button.dart';
import '../../../../../../core/theming/theming_colors.dart';
import '../../../../../../core/utils/constants/constant_icons.dart';
import '../../../../../../core/utils/enums/buckts.dart';
import '../../../../../../core/utils/extensions/context_extensions.dart';
import '../../../home_tab/ui/widgets/scroll_arrow.dart';
import '../../logic/supplier_division_cubit/supplier_division_cubit.dart';

class SupplierListTile extends StatelessWidget {
  final StorageModel supplier;
  final int? numberOfBranches;
  final VoidCallback? onTap;
  final List<StorageModel> branches;

  const SupplierListTile({
    required this.supplier,
    this.numberOfBranches,
    this.onTap,
    this.branches = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: onTap ?? () {},
      child: GlassCard(
        margin: .symmetric(horizontal: 25, vertical: 5),
        padding: .only(top: 10, left: 10, right: 5),
        radius: 50,
        otherRadius: numberOfBranches == null ? 10 : 50,
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: .start,
                children: [
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Container(
                        width: 90,
                        height: 75,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: .only(
                            topLeft: .circular(35),
                            topRight: .circular(
                              numberOfBranches == null ? 5 : 35,
                            ),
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
                          filePath: Buckets.marketsImages,
                          fileName: supplier.ownerId,
                          addIconSize: 24,
                          cacheWidth: 75,
                          cacheHeight: 75,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Padding(
                          padding: .only(left: 15,bottom: 4),
                          child: Text(
                            supplier.storageName ?? "",
                            style: TextStyle(fontSize: 15, fontWeight: .bold),
                          ),
                        ),
                        Padding(
                          padding: .only(left: 15),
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
                                          supplier.branchName ?? "",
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
                                    lat: branch.storageLat!,
                                    lng: branch.storageLng!,
                                    icon: Icons.location_pin,
                                    color: ThemingColors.black,
                                  ),
                                )
                                .toList()
                          : [
                              MapMarkerData(
                                lat: supplier.storageLat!,
                                lng: supplier.storageLng!,
                                icon: Icons.location_pin,
                                color: ThemingColors.black,
                              ),
                            ];
                      showDialog(
                        context: context,
                        barrierColor: context.isDark
                            ? ThemingColors.black.withAlpha((0.5 * 255).toInt())
                            : ThemingColors.white.withAlpha(
                                (0.3 * 255).toInt(),
                              ),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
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
                                              child: SizedBox(),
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
              if (numberOfBranches == null)
                BlocBuilder<SupplierDivisionCubit, String>(
                  builder: (context, divisionId) {
                    final Iterable<String> pool =
                        divisionId == StorageHelper.allDivision
                        ? StorageHelper.allItems
                        : StorageHelper.groups
                              .where((group) => group.title == divisionId)
                              .expand((group) => group.items);
                    final List<String> itemNames = pool
                        .where(
                          (name) =>
                              StorageHelper.getItemModel(supplier, name) !=
                              null,
                        )
                        .toList();
                    final List<PagerOption> options = [
                      for (final id in StorageHelper.divisions)
                        (id: id, label: id.tr()),
                    ];
                    return SwipePager(
                      options: options,
                      selectedId: divisionId,
                      onChanged: context.read<SupplierDivisionCubit>().select,
                      child: BlocProvider(
                        key: ValueKey(
                          '${supplier.ownerId}_${supplier.branchId}_$divisionId',
                        ),
                        create: (_) => DependencyInjection.getIt<ScrollCubit>(
                          param1: itemNames.length,
                          param2: Axis.vertical,
                        ),
                        child: Builder(
                          builder: (context) {
                            final cubit = context.read<ScrollCubit>();
                            final Color arrowBackground = context.isDark
                                ? ThemingColors.black
                                : ThemingColors.white;
                            return BlocBuilder<ScrollCubit, ScrollArrows>(
                              builder: (context, arrows) {
                                return Container(
                                  width: .infinity,
                                  height: 145,
                                  margin: .only(top: 10,left: 10,right: 10),
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    borderRadius: .circular(20),
                                    border: .all(
                                      width: 1,
                                      color: context.isDark
                                          ? ThemingColors.white.withAlpha(
                                              (0.1 * 255).toInt(),
                                            )
                                          : ThemingColors.black.withAlpha(
                                              (0.12 * 255).toInt(),
                                            ),
                                    ),
                                    color: context.isDark
                                        ? ThemingColors.black.withAlpha(
                                      (0.3 * 255).toInt(),
                                    )
                                        : ThemingColors.white.withAlpha(
                                      (0.5 * 255).toInt(),
                                    ),
                                  ),
                                  child: itemNames.isEmpty
                                      ? Center(
                                          child: Text(
                                            "noData".tr(),
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        )
                                      : Stack(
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
                                                  vertical: 10,
                                                  horizontal: 10,
                                                ),
                                                child: ListView.separated(
                                                  controller: cubit.controller,
                                                  scrollDirection:
                                                      Axis.vertical,
                                                  padding: .zero,
                                                  physics:
                                                      const BouncingScrollPhysics(),
                                                  itemCount: itemNames.length,
                                                  separatorBuilder: (_, _) =>
                                                      SizedBox(height: 5),
                                                  itemBuilder: (context, index) {
                                                    final String itemName =
                                                        itemNames[index];
                                                    final double price =0;
                                                    final bool isArabic =
                                                        context
                                                            .locale
                                                            .languageCode ==
                                                        "ar";
                                                    final bool isFlour =
                                                        StorageHelper.isFlour(
                                                          itemName,
                                                        );
                                                    return GlassCard(
                                                      margin: .zero,
                                                      padding: .symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),
                                                      otherRadius: 30,
                                                      child: Row(
                                                        textDirection: isArabic
                                                            ? .rtl
                                                            : .ltr,
                                                        children: [
                                                          Container(
                                                            height: isFlour
                                                                ? 45
                                                                : 20,
                                                            width: 35,
                                                            clipBehavior:
                                                                Clip.antiAlias,
                                                            margin: isArabic
                                                                ? .only(left: 8)
                                                                : .only(
                                                                    right: 8,
                                                                  ),
                                                            decoration: BoxDecoration(
                                                              color: ThemingColors
                                                                  .primaryColor
                                                                  .withAlpha(
                                                                    (0.2 * 255)
                                                                        .toInt(),
                                                                  ),
                                                              borderRadius:
                                                                  isArabic
                                                                  ? .only(
                                                                      topRight: .circular(
                                                                        isFlour
                                                                            ? 20
                                                                            : 10,
                                                                      ),
                                                                      bottomRight: .circular(
                                                                        isFlour
                                                                            ? 20
                                                                            : 10,
                                                                      ),
                                                                    )
                                                                  : .only(
                                                                      topLeft: .circular(
                                                                        isFlour
                                                                            ? 20
                                                                            : 10,
                                                                      ),
                                                                      bottomLeft: .circular(
                                                                        isFlour
                                                                            ? 20
                                                                            : 10,
                                                                      ),
                                                                    ),
                                                            ),
                                                            child: Image.asset(
                                                              StorageHelper.getItemImage(
                                                                itemName,
                                                              ),
                                                              fit: BoxFit.cover,
                                                            ),
                                                          ),
                                                          Text(
                                                            itemName.tr(),
                                                            style: TextStyle(
                                                              fontSize: isArabic
                                                                  ? 12
                                                                  : 11,
                                                            ),
                                                          ),
                                                          Spacer(),
                                                          Padding(
                                                            padding: .symmetric(
                                                              horizontal: 10,
                                                            ),
                                                            child: Column(
                                                              children: [
                                                                if (isFlour)
                                                                  Row(
                                                                    textDirection:
                                                                        context.locale.languageCode ==
                                                                            "ar"
                                                                        ? .rtl
                                                                        : .ltr,
                                                                    children: [
                                                                      Row(
                                                                        children: [
                                                                          Text(
                                                                            price.toStringAsFixed(
                                                                              2,
                                                                            ),
                                                                            style: TextStyle(
                                                                              fontSize: 12,
                                                                              color: Colors.green,
                                                                              fontWeight: .bold,
                                                                            ),
                                                                          ),
                                                                          SizedBox(
                                                                            width:
                                                                                3,
                                                                          ),
                                                                          Text(
                                                                            "\$",
                                                                            style: TextStyle(
                                                                              fontSize: 12,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      Padding(
                                                                        padding:
                                                                            context.locale.languageCode ==
                                                                                "ar"
                                                                            ? .only(
                                                                                right: 10,
                                                                              )
                                                                            : .only(
                                                                                left: 10,
                                                                              ),
                                                                        child: TransparentButton(
                                                                          onTap:
                                                                              () {},
                                                                          isCircle:
                                                                              true,
                                                                          buttonSize:
                                                                              12,
                                                                          buttonHorizontalPading:
                                                                              0,
                                                                          verticalPadding:
                                                                              0,
                                                                          horizontalPadding:
                                                                              0,
                                                                          buttonWidget: SvgPicture.asset(
                                                                            ConstantIcons.sack,
                                                                            width:
                                                                                11,
                                                                            height:
                                                                                11,
                                                                            colorFilter: ColorFilter.mode(
                                                                              context.isDark
                                                                                  ? Colors.cyanAccent
                                                                                  : Colors.teal,
                                                                              BlendMode.srcIn,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                if (isFlour)
                                                                  SizedBox(
                                                                    height: 5,
                                                                  ),
                                                                Row(
                                                                  textDirection:
                                                                      context
                                                                              .locale
                                                                              .languageCode ==
                                                                          "ar"
                                                                      ? .rtl
                                                                      : .ltr,
                                                                  children: [
                                                                    Row(
                                                                      textDirection:
                                                                          .ltr,
                                                                      children: [
                                                                        Text(
                                                                          price.toStringAsFixed(
                                                                            2,
                                                                          ),
                                                                          style: TextStyle(
                                                                            fontSize:
                                                                                12,
                                                                            color:
                                                                                Colors.green,
                                                                            fontWeight:
                                                                                .bold,
                                                                          ),
                                                                        ),
                                                                        SizedBox(
                                                                          width:
                                                                              3,
                                                                        ),
                                                                        Text(
                                                                          "\$",
                                                                          style: TextStyle(
                                                                            fontSize:
                                                                                12,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Padding(
                                                                      padding:
                                                                      context.locale.languageCode ==
                                                                          "ar"
                                                                          ? .only(
                                                                        right: 10,
                                                                      )
                                                                          : .only(
                                                                        left: 10,
                                                                      ),
                                                                      child: TransparentButton(
                                                                        onTap:
                                                                            () {},
                                                                        isCircle:
                                                                        true,
                                                                        buttonSize:
                                                                        12,
                                                                        buttonHorizontalPading:
                                                                        0,
                                                                        verticalPadding:
                                                                        0,
                                                                        horizontalPadding:
                                                                        0,
                                                                        buttonWidget: Text(
                                                                          "storageKilogramUnit".tr(),
                                                                          style: TextStyle(
                                                                            fontSize:
                                                                            context.locale.languageCode ==
                                                                                "ar"
                                                                                ? 9
                                                                                : 10,
                                                                            fontWeight: .bold,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ),
                                            Align(
                                              alignment: Alignment.topCenter,
                                              child: ScrollArrow(
                                                visible: arrows.start,
                                                icon: Icons.keyboard_arrow_up,
                                                onTap: cubit.scrollBackward,
                                                backgroundColor:
                                                    arrowBackground,
                                              ),
                                            ),
                                            Align(
                                              alignment: Alignment.bottomCenter,
                                              child: ScrollArrow(
                                                visible: arrows.end,
                                                icon: Icons.keyboard_arrow_down,
                                                onTap: cubit.scrollForward,
                                                backgroundColor:
                                                    arrowBackground,
                                              ),
                                            ),
                                          ],
                                        ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
