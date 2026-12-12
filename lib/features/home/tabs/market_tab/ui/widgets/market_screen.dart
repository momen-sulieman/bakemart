import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:bakemart/features/home/tabs/market_tab/ui/widgets/supplier_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../../../core/theming/theming_colors.dart';
import '../../../../../../core/utils/constants/constant_images.dart';
import '../../../../../../core/utils/extensions/context_extensions.dart';
import '../../logic/supplier_division_cubit/supplier_division_cubit.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MarketTabCubit>();
    final double screenHeight = MediaQuery.of(context).size.height;
    return BlocProvider(
      create: (_) => SupplierDivisionCubit(),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: context.isDark
              ? ThemingColors.black.withAlpha((0.7 * 255).toInt())
              : ThemingColors.white.withAlpha((0.8 * 255).toInt()),
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50),
              bottomRight: Radius.circular(50),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(20),
            child: Container(
              height: 75,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: ThemingColors.primaryColor.withAlpha(
                      (0.3 * 255).toInt(),
                    ),
                    width: 5,
                  ),
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
              ),
            ),
          ),
        ),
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
          child: BlocBuilder<MarketTabCubit, MarketTabState>(
            builder: (context, state) {
              if (state is MarketTabLoading) {
                return Center(
                  child: LoadingAnimationWidget.staggeredDotsWave(
                    color: ThemingColors.primaryColor,
                    size: 25,
                  ),
                );
              }
              if (state is MarketTabFailure) {
                return const Center(child: Text("Something went wrong"));
              }
              if (cubit.allStorages.isEmpty) {
                return const Center(child: Text("No suppliers"));
              }
              final List<StorageModel> suppliers = cubit.sortedStorages;
              return SingleChildScrollView(
                padding: EdgeInsets.zero,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (_, index) => SupplierListTile(supplier: suppliers[index]),
                  separatorBuilder: (_, _) => const SizedBox(),
                  itemCount: suppliers.length,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}