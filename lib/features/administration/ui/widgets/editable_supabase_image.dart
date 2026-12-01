import 'package:bakemart/core/shared/widgets/supabase_image/logic/supabase_image_cubit/supabase_image_cubit.dart';
import 'package:bakemart/core/shared/widgets/supabase_image/ui/supabase_image.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_menu/popup_menu.dart';

class EditableSupabaseImage extends StatelessWidget {
  final String bucket;
  final String id;
  final bool hasImage;
  final double size;
  final double buttonSize;
  final bool person;
  final Future<void> Function() onUploaded;
  final Future<bool> Function() onRemove;

  const EditableSupabaseImage({
    super.key,
    required this.bucket,
    required this.id,
    required this.hasImage,
    required this.onUploaded,
    required this.onRemove,
    this.size = 60,
    this.buttonSize = 22,
    this.person = false,
  });

  Future<void> _pick(SupabaseImageCubit imageCubit) async {
    final bool uploaded = await imageCubit.pickImage(false);
    if (uploaded) await onUploaded();
  }

  void _showMenu(BuildContext anchorContext, SupabaseImageCubit imageCubit) {
    final RenderBox box = anchorContext.findRenderObject() as RenderBox;
    final Rect rect = box.localToGlobal(Offset.zero) & box.size;
    final bool arabic = anchorContext.locale.languageCode == "ar";
    final PopupMenu menu = PopupMenu(
      context: anchorContext,
      config: MenuConfig(
        backgroundColor: anchorContext.isDark
            ? ThemingColors.black
            : ThemingColors.white,
        arrowHeight: 15,
        itemWidth: arabic ? 130 : 160,
        itemHeight: 40,
        type: MenuType.list,
      ),
      items: [
        MenuItem(
          title: 'changePic'.tr(),
          textStyle: TextStyle(fontSize: arabic ? 13 : 11),
          image: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Icon(Icons.edit, size: 16, color: ThemingColors.white),
          ),
          userInfo: 1,
        ),
        MenuItem(
          title: 'removePic'.tr(),
          textStyle: TextStyle(fontSize: arabic ? 13 : 11),
          image: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 5),
            child: Icon(
              Icons.delete_sweep_outlined,
              size: 16,
              color: Colors.redAccent,
            ),
          ),
          userInfo: 2,
        ),
      ],
      onClickMenu: (MenuItemProvider item) async {
        if (item.menuUserInfo == 1) {
          await _pick(imageCubit);
        } else if (item.menuUserInfo == 2) {
          imageCubit.showLoading();
          final bool removed = await onRemove();
          if (removed) {
            imageCubit.clear();
          } else {
            imageCubit.loadImage();
          }
        }
      },
    );
    menu.show(rect: rect);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey('$bucket/$id'),
      create: (_) => SupabaseImageCubit(bucket, id, skipInitialFetch: !hasImage),
      child: Builder(
        builder: (imageContext) {
          final SupabaseImageCubit imageCubit = imageContext
              .read<SupabaseImageCubit>();
          return InkWell(
            customBorder: const CircleBorder(),
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            onTap: () {
              if (hasImage) {
                _showMenu(imageContext, imageCubit);
              } else {
                _pick(imageCubit);
              }
            },
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipOval(
                    child: Container(
                      width: size,
                      height: size,
                      color: ThemingColors.primaryColor.withAlpha(
                        (0.3 * 255).toInt(),
                      ),
                      child: SupabaseImage(
                        person: person,
                        iconSize: 18,
                        addIconSize: 24,
                        loadingIconSize: 18,
                        cacheWidth: 150,
                        cacheHeight: 150,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      height: buttonSize,
                      width: buttonSize,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: ThemingColors.primaryColor.withAlpha(
                          ((imageContext.isDark ? 0.5 : 0.7) * 255).toInt(),
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.edit,
                        size: (buttonSize / 2) + 2,
                        color: ThemingColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}