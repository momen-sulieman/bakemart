part of 'market_tab_cubit.dart';

abstract class MarketTabState {}

final class MarketTabInitial extends MarketTabState {}
final class MarketTabLoading extends MarketTabState {}
final class MarketTabSuccess extends MarketTabState {}
final class MarketTabEditUpdated extends MarketTabSuccess {}
final class MarketTabFailure extends MarketTabState {
  final String error;
  MarketTabFailure(this.error);
}