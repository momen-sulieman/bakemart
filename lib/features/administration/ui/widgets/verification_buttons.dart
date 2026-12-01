import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/features/administration/logic/administration_cubit/administration_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class VerificationButtons extends StatelessWidget {
  final String targetId;
  final AdministrationAction action;
  final String verifyLabel;
  final VoidCallback onReject;
  final VoidCallback onVerify;

  const VerificationButtons({
    required this.targetId,
    required this.action,
    required this.verifyLabel,
    required this.onReject,
    required this.onVerify,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdministrationCubit, AdministrationState>(
      buildWhen: (previous, current) =>
      current is AdministrationActionLoading ||
          previous is AdministrationActionLoading,
      builder: (context, state) {
        final bool cardLoading =
            state is AdministrationActionLoading &&
                state.action == action &&
                state.targetId == targetId;
        final bool rejectLoading =
            cardLoading && !(state).verify;
        final bool verifyLoading =
            cardLoading && (state).verify;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Row(
            children: [
              InkWell(
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: cardLoading ? null : onReject,
                child: SizedBox(
                  height: 25,
                  child: GlassCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    orange: true,
                    child: SizedBox(
                      width: 18,
                      child: Center(
                        child: rejectLoading
                            ? LoadingAnimationWidget.staggeredDotsWave(
                          color: Colors.redAccent,
                          size: 16,
                        )
                            : const Icon(
                          Icons.close,
                          size: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: InkWell(
                  hoverColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: cardLoading ? null : onVerify,
                  child: SizedBox(
                    height: 25,
                    child: GlassCard(
                      margin: EdgeInsets.zero,
                      padding: EdgeInsets.zero,
                      green: true,
                      child: Center(
                        child: verifyLoading
                            ? LoadingAnimationWidget.staggeredDotsWave(
                          color: Colors.green,
                          size: 16,
                        )
                            : Text(
                          verifyLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}