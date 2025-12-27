import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/service_repository.dart';
import 'services_event.dart';
import 'services_state.dart';

class ServicesBloc extends Bloc<ServicesEvent, ServicesState> {
  final ServiceRepository repository;

  ServicesBloc({required this.repository}) : super(ServicesInitial()) {
    on<LoadServices>(_onLoadServices);
    on<LoadMoreServices>(_onLoadMoreServices);
    on<ToggleFavoriteService>(_onToggleFavorite);
  }

  Future<void> _onLoadServices(
    LoadServices event,
    Emitter<ServicesState> emit,
  ) async {
    emit(ServicesLoading());
    try {
      final services = await repository.getServices(limit: 20, skip: 0);
      final favoriteIds = repository.getFavoriteIds();
      emit(
        ServicesLoaded(
          services: services,
          favoriteIds: favoriteIds,
          hasReachedMax: services.length < 20,
        ),
      );
    } catch (e) {
      emit(ServicesError(e.toString()));
    }
  }

  Future<void> _onLoadMoreServices(
    LoadMoreServices event,
    Emitter<ServicesState> emit,
  ) async {
    if (state is ServicesLoaded) {
      final currentState = state as ServicesLoaded;
      if (currentState.hasReachedMax) return;

      try {
        final services = await repository.getServices(
          limit: 20,
          skip: currentState.services.length,
        );

        if (services.isEmpty) {
          emit(currentState.copyWith(hasReachedMax: true));
        } else {
          emit(
            currentState.copyWith(
              services: currentState.services + services,
              hasReachedMax: services.length < 20,
            ),
          );
        }
      } catch (e) {
        debugPrint("error in load more services: ${e.toString()}");
      }
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavoriteService event,
    Emitter<ServicesState> emit,
  ) async {
    if (state is ServicesLoaded) {
      final currentState = state as ServicesLoaded;
      try {
        await repository.toggleFavorite(event.serviceId);

        final updatedFavorites = repository.getFavoriteIds();

        emit(currentState.copyWith(favoriteIds: updatedFavorites));
      } catch (e) {
        debugPrint("error in toggle favorite: ${e.toString()}");
      }
    }
  }
}
