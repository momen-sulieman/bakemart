import 'dart:ui';

import 'package:bakemart/core/dependency_injection/dependency_injection.dart';
import 'package:bakemart/core/shared/models/product_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/logic/supabase_image_cubit/supabase_image_cubit.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/ui/supabase_image.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/enums/buckts.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/core/utils/extensions/string_extension.dart';
import 'package:bakemart/features/home/tabs/bakery_tab/tabs/bakery_settings/logic/settings_cubit/settings_cubit.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'product_details_shared.dart';


class ProductRecipeEditView extends StatelessWidget {
  final ProductModel product;

  const ProductRecipeEditView({required this.product, super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final productEditingController = TextEditingController();
    final cubit = context.read<SettingsCubit>();
    Future<void> confirmDeleteProduct({
      required String productId,
      required String branchId,
    }) async {
      final isConfirmed = await showDialog<bool>(
        context: context,
        barrierColor: Colors.transparent,
        builder: (dialogContext) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: AlertDialog(
            titlePadding: .only(left: 15, right: 15, top: 15),
            contentPadding: .symmetric(horizontal: 10, vertical: 50),
            actionsPadding: .only(left: 20, right: 20, bottom: 20),
            shape: RoundedRectangleBorder(
              borderRadius: .circular(20),
              side: BorderSide(
                width: 0.3,
                color: context.isDark
                    ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                    : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
              ),
            ),
            backgroundColor:
                (context.isDark ? ThemingColors.black : ThemingColors.white)
                    .withAlpha((0.8 * 255).toInt()),
            title: Text(
              "deleteProduct".tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text(
              "deleteProductConfirmation".tr(),
              textAlign: TextAlign.center,
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      hoverColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () => Navigator.pop(dialogContext, false),
                      child: GlassCard(
                        margin: .zero,
                        padding: .symmetric(vertical: 2),
                        child: Icon(
                          Icons.arrow_back,
                          size: 18,
                          color: ThemingColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  InkWell(
                    hoverColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onTap: () => Navigator.pop(dialogContext, true),
                    child: GlassCard(
                      margin: .zero,
                      padding: .symmetric(vertical: 2, horizontal: 15),
                      green: true,
                      child: Icon(
                        Icons.delete_forever_outlined,
                        size: 18,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      if (isConfirmed == true && context.mounted) {
        await cubit.deleteProduct(productId: productId, branchId: branchId);
        if (!context.mounted) return;
        Navigator.pop(context);
      }
    }

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final currentProduct = state is SettingsSuccess
            ? state.products.firstWhereOrNull(
                    (p) =>
                        p.productId == product.productId &&
                        p.branchId == product.branchId,
                  ) ??
                  product
            : product;

        void editField({
          required String title,
          required String initialText,
          required bool Function(String) hasChanged,
          required VoidCallback onSave,
          bool textKeypad = false,
        }) {
          productEditingController.text = initialText;
          openValueEditDialog(
            context: context,
            cubit: cubit,
            title: title,
            textKeypad: textKeypad,
            controller: productEditingController,
            hasChanged: hasChanged,
            onSave: onSave,
          );
        }


        return BlocProvider(
          create: (_) => DependencyInjection.getIt<SupabaseImageCubit>(
            param1: Buckets.productsImages,
            param2: currentProduct.productId,
          ),
          child: Builder(
            builder: (imageContext) {
              return Material(
                color: Colors.transparent,
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: context.isDark ? 15 : 20,
                    sigmaY: context.isDark ? 15 : 20,
                  ),
                  child: Center(
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10,top: 100),
                              child: InkWell(
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                splashColor: Colors.transparent,
                                onTap: () => editField(
                                  title: "productName",
                                  textKeypad: true,
                                  initialText: currentProduct.productName,
                                  hasChanged: (text) =>
                                      text != product.productName &&
                                      text.isNotEmpty,
                                  onSave: () => cubit.editProduct(
                                    currentProduct.copyWith(
                                      productName: productEditingController
                                          .text
                                          .capitalize(),
                                    ),
                                  ),
                                ),
                                child: Center(
                                  child: Stack(
                                    children: [
                                      GlassCard(
                                        margin: const EdgeInsets.only(
                                          bottom: 20,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 5,
                                          horizontal: 40,
                                        ),
                                        dark: true,
                                        radius: 0,
                                        otherRadius: 30,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              "${currentProduct.productName} ",
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        right: 0,
                                        child: Icon(
                                          Icons.edit,
                                          size: 20,
                                          color: ThemingColors.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: .symmetric(vertical: 5),
                              child: productAvatarStack(
                                context: context,
                                radius: screenWidth * 0.4,
                                avatarChild: ClipOval(
                                  child:
                                      cubit.pendingProductImages.containsKey(
                                        currentProduct.productId,
                                      )
                                      ? SizedBox.expand(
                                          child: Image.file(
                                            cubit
                                                .pendingProductImages[currentProduct
                                                .productId]!,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : const SupabaseImage(
                                          iconSize: 100,
                                          iconDarkOpacity: 0.1,
                                          iconLightOpacity: 0.1,
                                        ),
                                ),
                                editButton: editImageButton(
                                  context: context,
                                  onTap: () async {
                                    final imageCubit = imageContext
                                        .read<SupabaseImageCubit>();
                                    await imageCubit.pickImage(false);
                                    if (imageCubit.state is ImageLoaded) {
                                      cubit.bumpProductImageVersion(
                                        currentProduct.productId!,
                                      );
                                      cubit.setProductPictureChanged(
                                        currentProduct.productId!,
                                        true,
                                      );
                                    }
                                  },
                                ),
                                priceRight: 0,
                                priceOverlay: SizedBox(
                                  width: screenWidth * 0.35,
                                  child: InkWell(
                                    highlightColor: Colors.transparent,
                                    splashColor: Colors.transparent,
                                    hoverColor: Colors.transparent,
                                    onTap: () => editField(
                                      title: "price",
                                      initialText: currentProduct.productPrice
                                          .toStringAsFixed(2),
                                      hasChanged: (text) {
                                        final input = double.tryParse(text);
                                        return input !=
                                                product.productPrice &&
                                            (input ?? 0) > 0;
                                      },
                                      onSave: () => cubit.editProduct(
                                        currentProduct.copyWith(
                                          productPrice: double.tryParse(
                                            productEditingController.text,
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 3,
                                            horizontal: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.only(
                                                  topRight: Radius.circular(
                                                    30,
                                                  ),
                                                  bottomLeft: Radius.circular(
                                                    30,
                                                  ),
                                                ),
                                            border: Border.all(
                                              width: context.isDark
                                                  ? 0.2
                                                  : 0.4,
                                              color: context.isDark
                                                  ? ThemingColors.white
                                                  : ThemingColors.black,
                                            ),
                                            color: context.isDark
                                                ? ThemingColors.darkGrey
                                                : ThemingColors.lightGrey,
                                          ),

                                          child: Row(
                                            mainAxisAlignment: .center,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  currentProduct.productPrice
                                                      .toStringAsFixed(2),
                                                  textAlign: TextAlign.center,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: context.isDark
                                                        ? Colors.lightGreen
                                                        : Colors.green,
                                                    fontWeight:
                                                        FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Text(" \$"),
                                            ],
                                          ),
                                        ),
                                        Positioned(
                                          right: 0,
                                          child: Icon(
                                            Icons.edit,
                                            size: 16,
                                            color: ThemingColors.primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                weightOverlay: SizedBox(
                                  width: screenWidth * 0.3,
                                  child: InkWell(
                                    hoverColor: Colors.transparent,
                                    highlightColor: Colors.transparent,
                                    splashColor: Colors.transparent,
                                    onTap: () => editField(
                                      title: "weight",
                                      initialText: currentProduct
                                          .productWeight
                                          .toStringAsFixed(0),
                                      hasChanged: (text) => intChanged(
                                        text,
                                        product.productWeight.toInt(),
                                      ),
                                      onSave: () => cubit.editProduct(
                                        currentProduct.copyWith(
                                          productWeight: int.tryParse(
                                            productEditingController.text,
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        GlassCard(
                                          margin: EdgeInsets.zero,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 3,
                                          ),
                                          otherRadius: 30,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                currentProduct.productWeight
                                                    .toStringAsFixed(0),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Padding(
                                                padding: .symmetric(
                                                  horizontal: 5,
                                                ),
                                                child: Text(
                                                  "gram".tr(),
                                                  style: TextStyle(
                                                    color: context.isDark
                                                        ? Colors.amber
                                                        : Colors.orange,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Positioned(
                                          right: 0,
                                          child: Icon(
                                            Icons.edit,
                                            size: 16,
                                            color: ThemingColors.primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        BlocBuilder<SupabaseImageCubit, SupabaseImageState>(
                          bloc: imageContext.read<SupabaseImageCubit>(),
                          builder: (context, imageState) {
                            if (imageState is ImageLoading) {
                              return const SizedBox.shrink();
                            }
                            return Stack(
                              children: [
                                Positioned(
                                  right: 5,
                                  top: 5,
                                  child: InkWell(
                                    highlightColor: Colors.transparent,
                                    splashColor: Colors.transparent,
                                    hoverColor: Colors.transparent,
                                    onTap: () async {
                                      Navigator.pop(context);
                                      await Future.delayed(
                                        const Duration(seconds: 2),
                                      );
                                      cubit.oneProductChanged(false);
                                    },
                                    child: Icon(
                                      cubit.isOneProductChanged ||
                                              cubit.changedProductPictures
                                                  .contains(
                                                    currentProduct.productId,
                                                  )
                                          ? Icons.done
                                          : Icons.close,
                                      size: 30,
                                      color:
                                          cubit.isOneProductChanged ||
                                              cubit.changedProductPictures
                                                  .contains(
                                                    currentProduct.productId,
                                                  )
                                          ? Colors.green
                                          : Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (cubit.editableProducts.length > 1)
                                  Positioned(
                                    top: 5,
                                    left: 5,
                                    child: InkWell(
                                      hoverColor: Colors.transparent,
                                      splashColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () => confirmDeleteProduct(
                                        productId: currentProduct.productId!,
                                        branchId: currentProduct.branchId,
                                      ),
                                      child: const Icon(
                                        Icons.delete_forever_outlined,
                                        size: 30,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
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
  }

}
