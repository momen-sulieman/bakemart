import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/features/administration/logic/administration_cubit/administration_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdministrationSnackbarListener extends StatelessWidget {
  final Widget child;

  const AdministrationSnackbarListener({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdministrationCubit, AdministrationState>(
      listenWhen: (previous, current) =>
      current is AdministrationActionSuccess ||
          current is AdministrationActionFailure,
      listener: (context, state) {
        final bool failed = state is AdministrationActionFailure;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
              content: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GlassCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.symmetric(
                      vertical: 7,
                      horizontal: 20,
                    ),
                    otherRadius: 30,
                    green: !failed,
                    orange: failed,
                    child: Text(
                      failed ? "failed".tr() : "done".tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: context.isDark
                            ? ThemingColors.white
                            : ThemingColors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
      },
      child: child,
    );
  }
}