import 'package:bakemart/core/shared/models/storage_helper.dart';
import 'package:bakemart/core/shared/widgets/storage_item_card/storage_item_card.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/features/home/tabs/market_tab/logic/market_tab_cubit/market_tab_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductsViewScreen extends StatelessWidget {
  const ProductsViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final marketCubit = context.read<MarketTabCubit>();
    final double screenWidth = MediaQuery.of(context).size.width;
    final double cardHeight = ((screenWidth - 30 - 10) / 2) / 0.8;
    return RefreshIndicator(
      edgeOffset: 190,
      strokeWidth: 2,
      displacement: 0,
      elevation: 0,
      color: ThemingColors.primaryColor,
      backgroundColor: Colors.transparent,
      onRefresh: () async {
        await marketCubit.init();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: .only(bottom: 160, top: 210, left: 15, right: 15),
        child: Column(
          children: [
            for (final group in StorageHelper.groups)
              ExpansionTile(
                controller: marketCubit.controllerFor(group.title),
                initiallyExpanded: marketCubit.isGroupExpanded(group.title),
                onExpansionChanged: (expanded) =>
                    marketCubit.groupExpansionChanged(group.title, expanded),
                splashColor: Colors.transparent,
                iconColor: ThemingColors.primaryColor,
                collapsedIconColor: ThemingColors.primaryColor,
                shape: RoundedRectangleBorder(side: .none),
                controlAffinity: context.locale.languageCode == "ar"
                    ? ListTileControlAffinity.trailing
                    : ListTileControlAffinity.leading,
                title: SizedBox(
                  height: 53,
                  child: Row(
                    textDirection: context.locale.languageCode == "ar"
                        ? .rtl
                        : .ltr,
                    mainAxisAlignment: .start,
                    children: [
                      Text(
                        group.title.tr(),
                        style: TextStyle(fontWeight: .bold, fontSize: 18),
                      ),
                    ],
                  ),
                ),
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: .only(bottom: 10),
                    itemCount: group.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 20),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        height: cardHeight,
                        child: StorageItemCard.market(
                          storages: marketCubit.allStorages,
                          itemName: group.items[index],
                        ),
                      );
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}