import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/features/administration/logic/administration_cubit/administration_cubit.dart';
import 'package:bakemart/features/administration/ui/widgets/item_card.dart';
import 'package:bakemart/features/administration/ui/widgets/updated_items_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../../core/utils/constants/constant_images.dart';
import '../../../../../core/utils/extensions/context_extensions.dart';

class GoodsTab extends StatefulWidget {
  const GoodsTab({super.key});

  @override
  State<GoodsTab> createState() => _GoodsTabState();
}

class _GoodsTabState extends State<GoodsTab> {
  static const double _defaultTopPadding = 220;
  static const double _indicatorTop = 200;
  static const double _indicatorGap = 10;

  final ScrollOffsetController _offsetController = ScrollOffsetController();
  double? _lastPadding;

  double _paddingFor(int updatedCount) {
    if (updatedCount == 0) return _defaultTopPadding;
    return _indicatorTop +
        UpdatedItemsIndicator.heightFor(updatedCount) +
        _indicatorGap;
  }

  void _compensate(AdministrationCubit cubit) {
    final double padding = _paddingFor(cubit.updatedItems.length);
    final double? last = _lastPadding;
    _lastPadding = padding;
    if (last == null || last == padding) return;
    _offsetController.animateScroll(
      offset: padding - last,
      duration: Duration.zero,
    );
  }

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
        child: BlocConsumer<AdministrationCubit, AdministrationState>(
          listener: (context, state) => _compensate(cubit),
          buildWhen: (previous, current) => current is! AdministrationInitial,
          builder: (context, state) {
            if (state is AdministrationLoading) {
              _lastPadding = null;
              return Center(
                child: LoadingAnimationWidget.staggeredDotsWave(
                  color: ThemingColors.primaryColor,
                  size: 25,
                ),
              );
            }
            if (state is AdministrationFailure) {
              _lastPadding = null;
              return Center(child: Text(state.error));
            }
            final double topPadding = _paddingFor(cubit.updatedItems.length);
            _lastPadding ??= topPadding;
            return Stack(
              children: [
                ScrollablePositionedList.builder(
                  itemScrollController: cubit.itemScrollController,
                  scrollOffsetController: _offsetController,
                  padding: EdgeInsets.only(top: topPadding, bottom: 230),
                  physics: const BouncingScrollPhysics(),
                  itemCount: cubit.editableAllItems.length,
                  itemBuilder: (_, index) {
                    final item = cubit.editableAllItems[index];
                    return ItemCard(
                      key: ValueKey(item.id),
                      item: item,
                      englishController: cubit.nameControllerFor(
                        item,
                        english: true,
                      ),
                      arabicController: cubit.nameControllerFor(
                        item,
                        english: false,
                      ),
                    );
                  },
                ),
                const UpdatedItemsIndicator(topOffset: _indicatorTop),
              ],
            );
          },
        ),
      ),
    );
  }
}