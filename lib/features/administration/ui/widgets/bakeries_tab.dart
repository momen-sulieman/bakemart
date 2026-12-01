import 'package:bakemart/features/administration/ui/widgets/bakery_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../../core/utils/constants/constant_images.dart';
import '../../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/theming/theming_colors.dart';
import '../../../../core/utils/constants/constant_icons.dart';
import '../../logic/administration_cubit/administration_cubit.dart';

class BakeriesTab extends StatelessWidget {
  const BakeriesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final cubit = context.read<AdministrationCubit>();
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Container(
        height: screenHeight + 100,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              context.isDark
                  ? ConstantImages.darkBackground
                  : ConstantImages.lightBackground,
            ),
            fit: BoxFit.cover,
            opacity: context.isDark ? 0.35 : 0.25,
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: BlocBuilder<AdministrationCubit, AdministrationState>(
          builder: (context, state) {
            if (state is AdministrationInitial ||
                state is AdministrationLoading) {
              return Center(
                child: LoadingAnimationWidget.staggeredDotsWave(
                  color: ThemingColors.primaryColor,
                  size: 25,
                ),
              );
            }
            if (state is AdministrationFailure) {
              return Center(child: Text(state.error));
            }
            return cubit.pendingBakeries.isEmpty
                ? SizedBox(
              height: screenHeight,
              width: .infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    ConstantIcons.bakeryOutlined,
                    width: 100,
                    height: 100,
                    colorFilter: ColorFilter.mode(
                      context.isDark
                          ? ThemingColors.white.withAlpha(
                        (0.12 * 255).toInt(),
                      )
                          : ThemingColors.black.withAlpha(
                        (0.12 * 255).toInt(),
                      ),
                      BlendMode.srcIn,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      "No pending bakeries",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ThemingColors.primaryColor.withAlpha(
                          (0.6 * 255).toInt(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.only(top: 200, bottom: 130),
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (_, index) {
                final bakery = cubit.pendingBakeries[index];
                return BakeryCard(bakery: bakery);
              },
              separatorBuilder: (_, _) => const SizedBox(),
              itemCount: cubit.pendingBakeries.length,
            );
          },
        ),
      ),
    );
  }
}
