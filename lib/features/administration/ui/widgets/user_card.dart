import 'package:bakemart/core/shared/models/user_model.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/enums/user_statuses.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/administration/ui/widgets/verification_buttons.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/widgets/supabase_image/ui/supabase_image.dart';
import '../../../../core/utils/enums/buckts.dart';
import '../../logic/administration_cubit/administration_cubit.dart';

class UserCard extends StatelessWidget {
  final UserModel user;

  const UserCard({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: .infinity,
      margin: .symmetric(horizontal: 25, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: .circular(40),
        border: .all(
          width: 2,
          color: context.isDark
              ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
              : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
        ),
        color: context.isDark
            ? ThemingColors.black.withAlpha((0.6 * 255).toInt())
            : ThemingColors.white.withAlpha((0.8 * 255).toInt()),
      ),
      child: Column(
        mainAxisSize: .min,
        children: [
          Padding(
            padding: .all(15),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: ThemingColors.primaryColor.withAlpha(
                    (0.3 * 255).toInt(),
                  ),
                  child: ClipOval(
                    child: SupabaseImageProvider(
                      filePath: Buckets.usersImages,
                      fileName: user.id,
                      addIconSize: 24,
                      cacheWidth: 75,
                      cacheHeight: 75,
                      person: true,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 30,
                        decoration: BoxDecoration(
                          color: context.isDark
                              ? ThemingColors.white.withAlpha(
                                  (0.08 * 255).toInt(),
                                )
                              : ThemingColors.black.withAlpha(
                                  (0.04 * 255).toInt(),
                                ),
                          borderRadius: .circular(20),
                          border: .all(
                            width: 1,
                            color: context.isDark
                                ? ThemingColors.white.withAlpha(
                                    (0.15 * 255).toInt(),
                                  )
                                : ThemingColors.black.withAlpha(
                                    (0.2 * 255).toInt(),
                                  ),
                          ),
                        ),
                        alignment: .center,
                        child: Text(
                          user.firstName,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      SizedBox(height: 5),
                      Container(
                        height: 30,
                        decoration: BoxDecoration(
                          color: context.isDark
                              ? ThemingColors.white.withAlpha(
                                  (0.08 * 255).toInt(),
                                )
                              : ThemingColors.black.withAlpha(
                                  (0.04 * 255).toInt(),
                                ),
                          borderRadius: .circular(20),
                          border: .all(
                            width: 1,
                            color: context.isDark
                                ? ThemingColors.white.withAlpha(
                                    (0.15 * 255).toInt(),
                                  )
                                : ThemingColors.black.withAlpha(
                                    (0.2 * 255).toInt(),
                                  ),
                          ),
                        ),
                        alignment: .center,
                        child: Text(
                          user.secondName,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          Container(
            width: .infinity,
            padding: .all(15),
            decoration: BoxDecoration(
              borderRadius: .circular(40),
              color: context.isDark
                  ? ThemingColors.white.withAlpha((0.1 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.1 * 255).toInt()),
              border: Border(
                top: BorderSide(
                  width: 1,
                  color: context.isDark
                      ? ThemingColors.white.withAlpha((0.2 * 255).toInt())
                      : ThemingColors.black.withAlpha((0.4 * 255).toInt()),
                ),
              ),
            ),
            child: Column(
              mainAxisSize: .min,
              children: [
                if (user.status == UserStatuses.verificationPending ||
                    user.status == UserStatuses.picturePending)
                  CircleAvatar(
                    radius: 80,
                    backgroundColor: ThemingColors.primaryColor.withAlpha(
                      (0.3 * 255).toInt(),
                    ),
                    child: ClipOval(
                      child: SupabaseImageProvider(
                        filePath:
                            user.status == UserStatuses.verificationPending
                            ? Buckets.faceImages
                            : Buckets.pendingUsersImages,
                        fileName: user.id,
                        addIconSize: 24,
                        cacheWidth: 75,
                        cacheHeight: 75,
                      ),
                    ),
                  ),
                if (user.status == UserStatuses.namePending) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 30,
                          decoration: BoxDecoration(
                            color: context.isDark
                                ? ThemingColors.white.withAlpha(
                                    (0.08 * 255).toInt(),
                                  )
                                : ThemingColors.black.withAlpha(
                                    (0.04 * 255).toInt(),
                                  ),
                            borderRadius: .circular(20),
                            border: .all(
                              width: 1,
                              color: context.isDark
                                  ? ThemingColors.white.withAlpha(
                                      (0.15 * 255).toInt(),
                                    )
                                  : ThemingColors.black.withAlpha(
                                      (0.2 * 255).toInt(),
                                    ),
                            ),
                          ),
                          alignment: .center,
                          child: Text(
                            user.newFirstName ?? "",
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 30,
                          decoration: BoxDecoration(
                            color: context.isDark
                                ? ThemingColors.white.withAlpha(
                                    (0.08 * 255).toInt(),
                                  )
                                : ThemingColors.black.withAlpha(
                                    (0.04 * 255).toInt(),
                                  ),
                            borderRadius: .circular(20),
                            border: .all(
                              width: 1,
                              color: context.isDark
                                  ? ThemingColors.white.withAlpha(
                                      (0.15 * 255).toInt(),
                                    )
                                  : ThemingColors.black.withAlpha(
                                      (0.2 * 255).toInt(),
                                    ),
                            ),
                          ),
                          alignment: .center,
                          child: Text(
                            user.newSecondName ?? "",
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: 15),
                Container(
                  height: 200,
                  width: .infinity,
                  decoration: BoxDecoration(
                    borderRadius: .circular(30),
                    color: ThemingColors.primaryColor.withAlpha(
                      (0.3 * 255).toInt(),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: .circular(30),
                    child: SupabaseImageProvider(
                      filePath: Buckets.idImages,
                      fileName: user.id,
                      addIconSize: 24,
                      cacheWidth: 75,
                      cacheHeight: 75,
                    ),
                  ),
                ),
                SizedBox(height: 30),
                VerificationButtons(
                  targetId: user.id ?? "",
                  action: AdministrationAction.user,
                  verifyLabel: user.status == UserStatuses.verificationPending
                      ? "verify".tr()
                      : "accept".tr(),
                  onReject: () =>
                      context.read<AdministrationCubit>().setUserVerification(
                        userId: user.id ?? "",
                        verify: false,
                      ),
                  onVerify: () => context
                      .read<AdministrationCubit>()
                      .setUserVerification(userId: user.id ?? "", verify: true),
                ),
                SizedBox(height: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
