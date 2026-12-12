import 'package:bakemart/core/shared/models/onboarding_model.dart';
import 'package:bakemart/core/utils/constants/constant_images.dart';
import 'package:easy_localization/easy_localization.dart';

List<OnboardingModel> get shopOnboardingPages => [
  OnboardingModel(
    darkImage: ConstantImages.fineWheat,
    lightImage: ConstantImages.fineWheat,
    title: "myShop".tr(),
    description: "shopCreationA".tr(),
  ),
  OnboardingModel(
    darkImage: ConstantImages.fineWheat,
    lightImage: ConstantImages.fineWheat,
    title: "myShop".tr(),
    description: "shopCreationB".tr(),
  ),
  OnboardingModel(
    darkImage: ConstantImages.fineWheat,
    lightImage: ConstantImages.fineWheat,
    title: "myShop".tr(),
    description: "shopCreationC".tr(),
  ),
];