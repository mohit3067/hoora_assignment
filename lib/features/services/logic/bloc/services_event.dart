import 'package:equatable/equatable.dart';

abstract class ServicesEvent extends Equatable {
  const ServicesEvent();

  @override
  List<Object> get props => [];
}

class LoadServices extends ServicesEvent {}

class LoadMoreServices extends ServicesEvent {}

class ToggleFavoriteService extends ServicesEvent {
  final int serviceId;

  const ToggleFavoriteService(this.serviceId);

  @override
  List<Object> get props => [serviceId];
}
