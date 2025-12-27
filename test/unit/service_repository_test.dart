import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hive/hive.dart';
import 'package:hoora_mohit/core/api/api_client.dart';
import 'package:hoora_mohit/features/services/data/repositories/service_repository.dart';
import 'package:hoora_mohit/features/services/data/models/service_model.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockBox extends Mock implements Box<int> {}

void main() {
  late ServiceRepository repository;
  late MockApiClient mockApiClient;
  late MockBox mockBox;

  setUp(() {
    mockApiClient = MockApiClient();
    mockBox = MockBox();
    repository = ServiceRepository(
      apiClient: mockApiClient,
      favoritesBox: mockBox,
    );
  });

  group('ServiceRepository', () {
    const tServiceModel = ServiceModel(
      id: 1,
      title: 'Test Service',
      description: 'Test Description',
      price: 100,
      thumbnail: 'https://example.com/image.jpg',
    );
    final tServicesList = [tServiceModel];

    test('getServices calls apiClient.fetchServices', () async {
      // Arrange
      when(
        () => mockApiClient.fetchServices(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
        ),
      ).thenAnswer((_) async => tServicesList);

      // Act
      final result = await repository.getServices(limit: 10, skip: 0);

      // Assert
      verify(() => mockApiClient.fetchServices(limit: 10, skip: 0)).called(1);
      expect(result, tServicesList);
    });

    test('getFavoriteIds returns list from box values', () {
      // Arrange
      when(() => mockBox.values).thenReturn([1, 2, 3]);

      // Act
      final result = repository.getFavoriteIds();

      // Assert
      expect(result, [1, 2, 3]);
    });

    test('toggleFavorite adds item if not in box', () async {
      // Arrange
      when(() => mockBox.containsKey(1)).thenReturn(false);
      when(() => mockBox.put(1, 1)).thenAnswer((_) async {});

      // Act
      await repository.toggleFavorite(1);

      // Assert
      verify(() => mockBox.put(1, 1)).called(1);
      verifyNever(() => mockBox.delete(1));
    });

    test('toggleFavorite deletes item if already in box', () async {
      // Arrange
      when(() => mockBox.containsKey(1)).thenReturn(true);
      when(() => mockBox.delete(1)).thenAnswer((_) async {});

      // Act
      await repository.toggleFavorite(1);

      // Assert
      verify(() => mockBox.delete(1)).called(1);
      verifyNever(() => mockBox.put(1, 1));
    });

    test('isFavorite returns true if box contains key', () {
      // Arrange
      when(() => mockBox.containsKey(1)).thenReturn(true);

      // Act
      final result = repository.isFavorite(1);

      // Assert
      expect(result, true);
    });
  });
}
