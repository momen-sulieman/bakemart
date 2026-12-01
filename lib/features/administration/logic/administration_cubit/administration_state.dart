part of 'administration_cubit.dart';

enum AdministrationAction { user, bakery, market }

abstract class AdministrationState {}

final class AdministrationInitial extends AdministrationState {}

final class AdministrationLoading extends AdministrationState {}

final class AdministrationSuccess extends AdministrationState {}

final class AdministrationFailure extends AdministrationState {
  String error;
  AdministrationFailure(this.error);
}

final class AdministrationActionLoading extends AdministrationSuccess {
  final String targetId;
  final AdministrationAction action;
  final bool verify;

  AdministrationActionLoading({
    required this.targetId,
    required this.action,
    required this.verify,
  });
}

final class AdministrationActionSuccess extends AdministrationSuccess {}

final class AdministrationActionFailure extends AdministrationSuccess {}