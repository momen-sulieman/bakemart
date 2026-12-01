import 'dart:io';
import 'dart:ui';

import 'package:bakemart/core/dependency_injection/dependency_injection.dart';
import 'package:bakemart/core/shared/models/product_model.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/logic/supabase_image_cubit/supabase_image_cubit.dart';
import 'package:bakemart/core/shared/widgets/text_form_field/text_form_field.dart';
import 'package:bakemart/core/utils/enums/buckts.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'product_details_shared.dart';

class ProductInlineEditForm extends StatelessWidget {
  final ProductModel product;
  final File? pendingImage;
  final void Function(File file) onPickImage;
  final void Function(ProductModel Function(ProductModel) update) onUpdate;

  const ProductInlineEditForm({
    required this.product,
    required this.pendingImage,
    required this.onPickImage,
    required this.onUpdate,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    final nameController = TextEditingController(text: product.productName);
    final priceController = TextEditingController(
      text: product.productPrice.toStringAsFixed(2),
    );
    final weightController = TextEditingController(
      text: product.productWeight.toStringAsFixed(0),
    );

    return Material(
      color: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: context.isDark ? 2 : 5,
          sigmaY: context.isDark ? 2 : 5,
        ),
        child: Center(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: SizedBox(
                        height: 35,
                        width: 250,
                        child: CustomTextFormField(
                          "productName".tr(),
                          controller: nameController,
                          onChanged: (text) {
                            if (text.isNotEmpty) {
                              onUpdate((p) => p.copyWith(productName: text));
                            }
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: BlocProvider(
                        create: (_) =>
                            DependencyInjection.getIt<SupabaseImageCubit>(
                              param1: Buckets.productsImages,
                              param2: null,
                            ),
                        child: Builder(
                          builder: (imageContext) => productAvatarStack(
                            context: context,
                            radius: screenWidth * 0.4,
                            avatarChild: pendingImage != null
                                ? ClipOval(
                              child: SizedBox.expand(
                                child: Image.file(
                                  pendingImage!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                                : null,
                            editButton: editImageButton(
                              context: context,
                              onTap: () async {
                                final imageCubit = imageContext
                                    .read<SupabaseImageCubit>();
                                await imageCubit.pickImage(false);
                                final imageState = imageCubit.state;
                                if (imageState is ImagePicked) {
                                  onPickImage(imageState.imageFile);
                                }
                              },
                            ),
                            priceRight: 10,
                            priceOverlay: SizedBox(
                              height: 35,
                              width: 100,
                              child: CustomTextFormField(
                                "price".tr(),
                                controller: priceController,
                                onChanged: (text) {
                                  final input = double.tryParse(text);
                                  if (input != null && input > 0) {
                                    onUpdate(
                                          (p) => p.copyWith(productPrice: input),
                                    );
                                  }
                                },
                              ),
                            ),
                            weightOverlay: SizedBox(
                              width: screenWidth * 0.3,
                              child: SizedBox(
                                height: 35,
                                width: 150,
                                child: CustomTextFormField(
                                  "weight".tr(),
                                  controller: weightController,
                                  onChanged: (text) {
                                    final input = int.tryParse(text);
                                    if (input != null && input > 0) {
                                      onUpdate(
                                            (p) => p.copyWith(productWeight: input),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
              Positioned(
                right: 5,
                top: 10,
                child: InkWell(
                  highlightColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  onTap: () async {
                    Navigator.pop(context);
                    await Future.delayed(const Duration(seconds: 2));
                  },
                  child: const Icon(
                    Icons.close,
                    size: 30,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}