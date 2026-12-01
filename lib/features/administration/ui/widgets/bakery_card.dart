import 'dart:ui' as ui;

import 'package:bakemart/core/shared/models/bakery_model.dart';
import 'package:bakemart/core/shared/models/product_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/administration/logic/administration_cubit/administration_cubit.dart';
import 'package:bakemart/features/administration/ui/widgets/verification_buttons.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/cubits/location_cubit/location_cubit.dart';
import '../../../../core/shared/cubits/location_cubit/location_state.dart';
import '../../../../core/shared/widgets/location_picker_map/location_picker_map.dart';
import '../../../../core/shared/widgets/product_details_screen/product_details_screen.dart';
import '../../../../core/shared/widgets/supabase_image/ui/supabase_image.dart';
import '../../../../core/shared/widgets/table_cells/product_cell.dart';
import '../../../../core/shared/widgets/transparent_button/transparent_button.dart';
import '../../../../core/utils/enums/buckts.dart';

class BakeryCard extends StatelessWidget {
  final BakeryModel bakery;

  const BakeryCard({required this.bakery, super.key});

  @override
  Widget build(BuildContext context) {
    final AdministrationCubit cubit = context.read<AdministrationCubit>();
    final List<ProductModel> products = cubit.bakeriesProducts
        .where(
          (product) =>
              product.bakeryId == bakery.bakeryId &&
              product.branchId == bakery.branchId,
        )
        .toList();
    final Color dimColor = context.isDark
        ? ThemingColors.white.withAlpha((0.3 * 255).toInt())
        : ThemingColors.black.withAlpha((0.3 * 255).toInt());
    final Color lineColor = ThemingColors.primaryColor.withAlpha(
      (0.2 * 255).toInt(),
    );
    final Color panelBorderColor = context.isDark
        ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
        : ThemingColors.black.withAlpha((0.2 * 255).toInt());

    Widget headerCell(String text) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
        child: Center(
          child: Text(
            text,
            style: TextStyle(fontWeight: FontWeight.bold, color: dimColor),
          ),
        ),
      );
    }

    Widget valueCell({
      required String value,
      required String unit,
      required Color unitColor,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                unit,
                style: TextStyle(fontSize: 13, color: unitColor),
              ),
            ),
          ],
        ),
      );
    }

    Widget emptyCell() {
      return TableCell(
        verticalAlignment: TableCellVerticalAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.assignment_late_outlined, size: 16, color: dimColor),
              Text(
                "noData".tr(),
                style: TextStyle(color: dimColor, fontSize: 11),
              ),
            ],
          ),
        ),
      );
    }

    TableRow productRow(int index, ProductModel product) {
      return TableRow(
        children: [
          TableCell(
            verticalAlignment: TableCellVerticalAlignment.middle,
            child: InkWell(
              hoverColor: Colors.transparent,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onTap: () {
                showDialog(
                  context: context,
                  barrierColor: Colors.transparent,
                  builder: (context) {
                    return ProductDetailsScreen(product: product);
                  },
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 7,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        "${index + 1}",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ProductCell(
                        key: ValueKey('bakery_product_${product.productId}'),
                        productName: product.productName,
                        productId: product.productId!,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          TableCell(
            verticalAlignment: TableCellVerticalAlignment.middle,
            child: valueCell(
              value: "${product.productWeight}",
              unit: "g".tr(),
              unitColor: context.isDark ? Colors.amber : Colors.orange,
            ),
          ),
          TableCell(
            verticalAlignment: TableCellVerticalAlignment.middle,
            child: valueCell(
              value: product.productPrice.toStringAsFixed(2),
              unit: "\$",
              unitColor: Colors.green,
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(width: 2, color: panelBorderColor),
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
                      filePath:Buckets.bakeriesImages,
                      fileName: bakery.bakeryId,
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
                      bakery.bakeryName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      bakery.branchName,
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
                                                  liveLat ?? bakery.bakeryLat,
                                              initialLng:
                                                  liveLng ?? bakery.bakeryLng,
                                              deviceLat: liveLat,
                                              deviceLng: liveLng,
                                              markers: [
                                                MapMarkerData(
                                                  lat: bakery.bakeryLat,
                                                  lng: bakery.bakeryLng,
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
                        "${bakery.branchNumber}",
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
                top: BorderSide(width: 1, color: panelBorderColor),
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
                      filePath:Buckets.bakeryConfirmationImages,
                      fileName: bakery.bakeryId,
                      addIconSize: 24,
                      cacheWidth: 75,
                      cacheHeight: 75,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                GlassCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  radius: 20,
                  otherRadius: 20,
                  child: Table(
                    border: TableBorder(
                      horizontalInside: BorderSide(
                        width: 0.5,
                        color: lineColor,
                      ),
                      verticalInside: BorderSide(width: 2, color: lineColor),
                    ),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(1),
                      2: FlexColumnWidth(1),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              width: 2,
                              color: ThemingColors.primaryColor.withAlpha(
                                (0.4 * 255).toInt(),
                              ),
                            ),
                          ),
                        ),
                        children: [
                          headerCell("product".tr()),
                          headerCell("weight".tr()),
                          headerCell("price".tr()),
                        ],
                      ),
                      if (products.isEmpty)
                        TableRow(
                          children: [emptyCell(), emptyCell(), emptyCell()],
                        )
                      else
                        for (int i = 0; i < products.length; i++)
                          productRow(i, products[i]),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                VerificationButtons(
                  targetId: bakery.bakeryId,
                  action: AdministrationAction.bakery,
                  verifyLabel: "verify".tr(),
                  onReject: () => cubit.setBakeryVerification(
                    bakeryId: bakery.bakeryId,
                    verify: false,
                  ),
                  onVerify: () => cubit.setBakeryVerification(
                    bakeryId: bakery.bakeryId,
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
