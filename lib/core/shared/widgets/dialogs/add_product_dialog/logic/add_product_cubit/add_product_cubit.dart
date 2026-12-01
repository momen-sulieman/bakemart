import 'dart:io';

import 'package:bakemart/core/dependency_injection/dependency_injection.dart';
import 'package:bakemart/core/shared/models/product_model.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/logic/supabase_image_cubit/supabase_image_cubit.dart';
import 'package:bakemart/core/utils/enums/buckts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../../../utils/extensions/string_extension.dart';

part 'add_product_state.dart';

class AddProductCubit extends Cubit<AddProductState> {
  AddProductCubit({
    required this.bakeryId,
    required this.branchIds,
    required this.onSave,
  }) : imageCubit = DependencyInjection.getIt<SupabaseImageCubit>(
    param1: Buckets.productsImages,
    param2: null,
  ),
        super(AddProductState(isValid: false));

  final String bakeryId;
  final List<String> branchIds;
  final void Function(List<ProductModel> products, File? image) onSave;

  final String generatedId = const Uuid().v4();
  final SupabaseImageCubit imageCubit;

  final productNameController = TextEditingController();
  final productPriceController = TextEditingController();
  final productWeightController = TextEditingController();
  final quantityController = TextEditingController();

  void revalidate() {
    final isValid =
        productNameController.text.isNotEmpty &&
            productPriceController.text.isNotEmpty &&
            productWeightController.text.isNotEmpty &&
            quantityController.text.isNotEmpty;
    if (isValid != state.isValid) {
      emit(AddProductState(isValid: isValid));
    }
  }

  void save() {
    final base = ProductModel(
      bakeryId: bakeryId,
      branchId: "",
      productName: "",
      productWeight: 0,
      productPrice: 0,
      yesterdayProduced: 0,
      yesterdaySold: 0,
      totalProduced: 0,
      totalSold: 0,
      notSoldWaste: 0,
      manufacturingWaste: 0,
      mealsWaste: 0,
      available: 0,
    ).copyWith(
      productId: generatedId,
      bakeryId: bakeryId,
      productName: productNameController.text.capitalize(),
      productPrice: double.tryParse(productPriceController.text.toEnglishDigits()),
      productWeight: int.tryParse(productWeightController.text.toEnglishDigits()),
    );

    final products = branchIds
        .map((branchId) => base.copyWith(branchId: branchId))
        .toList();

    final imageState = imageCubit.state;
    onSave(products, imageState is ImagePicked ? imageState.imageFile : null);
  }

  @override
  Future<void> close() {
    productNameController.dispose();
    productPriceController.dispose();
    productWeightController.dispose();
    quantityController.dispose();
    imageCubit.close();
    return super.close();
  }
}