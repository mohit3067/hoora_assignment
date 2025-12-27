import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hoora_mohit/features/services/data/repositories/service_repository.dart';
import 'package:hoora_mohit/features/services/data/models/service_model.dart';
import 'package:hoora_mohit/features/services/logic/bloc/services_bloc.dart';
import 'package:hoora_mohit/features/services/logic/bloc/services_event.dart';
import 'package:hoora_mohit/features/services/logic/bloc/services_state.dart';

class MockServiceRepository extends Mock implements ServiceRepository {}

void main() {
  late ServicesBloc servicesBloc;
  late MockServiceRepository mockRepository;

  setUp(() {
    mockRepository = MockServiceRepository();
    servicesBloc = ServicesBloc(repository: mockRepository);
  });

  tearDown(() {
    servicesBloc.close();
  });

  group('ServicesBloc', () {
    const tServiceModel = ServiceModel(
      id: 1,
      title: 'Test Service',
      description: 'Test Description',
      price: 100,
      thumbnail: 'url',
    );
    final tServicesList = [tServiceModel];
    final tFavoriteIds = [1];

    test('initial state is ServicesInitial', () {
      expect(servicesBloc.state, isA<ServicesInitial>());
    });

    blocTest<ServicesBloc, ServicesState>(
      'emits [ServicesLoading, ServicesLoaded] when LoadServices is added and success',
      build: () {
        when(
          () => mockRepository.getServices(limit: 20, skip: 0),
        ).thenAnswer((_) async => tServicesList);
        when(() => mockRepository.getFavoriteIds()).thenReturn(tFavoriteIds);
        return servicesBloc;
      },
      act: (bloc) => bloc.add(LoadServices()),
      expect: () => [
        isA<ServicesLoading>(),
        isA<ServicesLoaded>()
            .having((s) => s.services, 'services', tServicesList)
            .having((s) => s.favoriteIds, 'favoriteIds', tFavoriteIds)
            .having((s) => s.hasReachedMax, 'hasReachedMax', true),
      ],
    );

    blocTest<ServicesBloc, ServicesState>(
      'emits [ServicesLoading, ServicesError] when LoadServices fails',
      build: () {
        when(
          () => mockRepository.getServices(
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),
        ).thenThrow(Exception('Failed to load'));
        return servicesBloc;
      },
      act: (bloc) => bloc.add(LoadServices()),
      expect: () => [
        isA<ServicesLoading>(),
        isA<ServicesError>().having(
          (s) => s.message,
          'message',
          'Exception: Failed to load',
        ),
      ],
    );

    group('LoadMoreServices', () {
      final tLoadedState = ServicesLoaded(
        services: tServicesList,
        favoriteIds: const [],
        hasReachedMax: false,
      );

      blocTest<ServicesBloc, ServicesState>(
        'emits nothing if hasReachedMax is true',
        build: () => servicesBloc,
        seed: () => tLoadedState.copyWith(hasReachedMax: true),
        act: (bloc) => bloc.add(LoadMoreServices()),
        expect: () => [],
      );

      blocTest<ServicesBloc, ServicesState>(
        'emits updated ServicesLoaded when more services are fetched',
        build: () {
          when(
            () => mockRepository.getServices(limit: 20, skip: 1),
          ).thenAnswer((_) async => [tServiceModel]);
          return servicesBloc;
        },
        seed: () => tLoadedState,
        act: (bloc) => bloc.add(LoadMoreServices()),
        expect: () => [
          isA<ServicesLoaded>()
              .having((s) => s.services.length, 'services count', 2)
              .having(
                (s) => s.hasReachedMax,
                'hasReachedMax',
                true,
              ), // fetching 1 more, < 20
        ],
      );
    });

    group('ToggleFavoriteService', () {
      final tLoadedState = ServicesLoaded(
        services: tServicesList,
        favoriteIds: const [],
        hasReachedMax: false,
      );

      blocTest<ServicesBloc, ServicesState>(
        'emits updated favoriteIds when ToggleFavoriteService is added',
        build: () {
          when(() => mockRepository.toggleFavorite(1)).thenAnswer((_) async {});
          when(() => mockRepository.getFavoriteIds()).thenReturn([1]);
          return servicesBloc;
        },
        seed: () => tLoadedState,
        act: (bloc) => bloc.add(ToggleFavoriteService(1)),
        expect: () => [
          isA<ServicesLoaded>().having((s) => s.favoriteIds, 'favoriteIds', [
            1,
          ]),
        ],
      );
    });
  });
}
