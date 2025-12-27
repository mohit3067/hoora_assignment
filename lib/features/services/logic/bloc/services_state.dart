import 'package:equatable/equatable.dart';
import '../../data/models/service_model.dart';

abstract class ServicesState extends Equatable {
  const ServicesState();

  @override
  List<Object> get props => [];
}

class ServicesInitial extends ServicesState {}

class ServicesLoading extends ServicesState {}

class ServicesLoaded extends ServicesState {
  final List<ServiceModel> services;
  final List<int> favoriteIds;
  final bool hasReachedMax;

  const ServicesLoaded({
    required this.services,
    required this.favoriteIds,
    this.hasReachedMax = false,
  });

  @override
  List<Object> get props => [services, favoriteIds, hasReachedMax];

  ServicesLoaded copyWith({
    List<ServiceModel>? services,
    List<int>? favoriteIds,
    bool? hasReachedMax,
  }) {
    return ServicesLoaded(
      services: services ?? this.services,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

class ServicesError extends ServicesState {
  final String message;

  const ServicesError(this.message);

  @override
  List<Object> get props => [message];
}
