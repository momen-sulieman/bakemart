import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/ui/supabase_image.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/enums/buckts.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/administration/logic/administration_cubit/administration_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'update_actions_pill.dart';

class UpdatedItemsIndicator extends StatelessWidget {
  final double topOffset;

  const UpdatedItemsIndicator({this.topOffset = 0, super.key});

  static const double _tileExtent = 40;
  static const double _buttonSize = 40;
  static const double _verticalPadding = 15;
  static const double _sidePadding = 30;

  static double heightFor(int count) {
    if (count == 0) return 0;
    final double visibleTiles = count >= 3 ? 2.5 : count.toDouble();
    return visibleTiles * _tileExtent + _verticalPadding * 2;
  }

  static Widget _circleButton({
    required Color color,
    required IconData icon,
    required VoidCallback? onTap,
    bool loading = false,
  }) {
    return InkWell(
      customBorder: const CircleBorder(),
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: onTap,
      child: Container(
        width: _buttonSize,
        height: _buttonSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            width: 1,
            color: color.withAlpha((0.5 * 255).toInt()),
          ),
        ),
        child: Center(
          child: loading
              ? LoadingAnimationWidget.staggeredDotsWave(color: color, size: 13)
              : Column(
            mainAxisAlignment: .end,
                children: [
                  Icon(icon, size: 16, color: color),
                  Text("all".tr(),style: TextStyle(fontSize: 10),),
                  SizedBox(height: 2,)
                ],
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AdministrationCubit cubit = context.read<AdministrationCubit>();
    return BlocBuilder<AdministrationCubit, AdministrationState>(
      builder: (context, state) {
        final List<StorageItemModel> items = cubit.updatedItems;
        if (items.isEmpty) return const SizedBox.shrink();
        final bool arabic = context.locale.languageCode == 'ar';
        final bool saving = cubit.isSaving;
        final bool showAllButtons = items.length >= 2;

        final Widget cancelAll = _circleButton(
          color: Colors.redAccent,
          icon: Icons.close,
          onTap: saving ? null : cubit.cancelAll,
        );
        final Widget saveAll = _circleButton(
          color: Colors.green,
          icon: Icons.done_all,
          loading: saving,
          onTap: saving ? null : cubit.saveAll,
        );
        final Widget leftButton = arabic ? saveAll : cancelAll;
        final Widget rightButton = arabic ? cancelAll : saveAll;

        return Positioned(
          top: topOffset,
          left: 0,
          right: 0,
          child: Align(
            alignment: Alignment.topCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: MediaQuery.of(context).size.width * 0.87 + _buttonSize,
              height: heightFor(items.length),
              child: Stack(
                children: [
                  Positioned(
                    left: _buttonSize / 2,
                    right: _buttonSize / 2,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _sidePadding,
                        vertical: _verticalPadding,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: context.isDark
                            ? ThemingColors.black
                            : ThemingColors.white,
                        border: Border.all(
                          width: 1,
                          color: Colors.blueGrey.withAlpha(
                            ((context.isDark ? 0.4 : 0.8) * 255).toInt(),
                          ),
                        ),
                      ),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemExtent: _tileExtent,
                        itemCount: items.length,
                        itemBuilder: (_, index) => _UpdatedTile(
                          key: ValueKey(items[index].id),
                          item: items[index],
                          cubit: cubit,
                          arabic: arabic,
                        ),
                      ),
                    ),
                  ),
                  if (showAllButtons)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: Center(child: leftButton),
                    ),
                  if (showAllButtons)
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: Center(child: rightButton),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _UpdatedTile extends StatelessWidget {
  final StorageItemModel item;
  final AdministrationCubit cubit;
  final bool arabic;

  const _UpdatedTile({
    required this.item,
    required this.cubit,
    required this.arabic,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String name = arabic
        ? (item.nameAr.isNotEmpty ? item.nameAr : item.nameEn)
        : (item.nameEn.isNotEmpty ? item.nameEn : item.nameAr);
    final bool saving = cubit.savingItemIds.contains(item.id);

    return GlassCard(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      otherRadius: 30,
      child: Directionality(
        textDirection: arabic ? .rtl : .ltr,
        child: Row(
          children: [
            InkWell(
              customBorder: const CircleBorder(),
              hoverColor: Colors.transparent,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onTap: () => cubit.scrollToItem(item.id),
              child: CircleAvatar(
                radius: 12,
                backgroundColor: ThemingColors.primaryColor.withAlpha(
                  (0.2 * 255).toInt(),
                ),
                child: ClipOval(
                  child: SupabaseImageProvider(
                    key: ValueKey('${item.id}-${cubit.imageRevision}'),
                    filePath: Buckets.itemsImages,
                    fileName: item.id,
                    iconSize: 12,
                    addIconSize: 12,
                    loadingIconSize: 12,
                    cacheWidth: 75,
                    cacheHeight: 75,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () => cubit.scrollToItem(item.id),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: arabic ? 12 : 11),
                ),
              ),
            ),
            const SizedBox(width: 8),
            UpdateActionsPill(
              compact: true,
              saving: saving,
              onCancel: () => cubit.cancelItem(item.id),
              onSave: () => cubit.saveItem(item.id),
            ),
          ],
        ),
      ),
    );
  }
}