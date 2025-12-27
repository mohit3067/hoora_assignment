import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoora_mohit/main.dart';
import 'package:hoora_mohit/features/services/data/repositories/service_repository.dart';
import 'package:hoora_mohit/features/services/data/models/service_model.dart';
import 'package:mocktail/mocktail.dart';

class MockServiceRepository extends Mock implements ServiceRepository {}

void main() {
  late MockServiceRepository mockRepository;

  setUp(() {
    mockRepository = MockServiceRepository();
    // Stub the repository calls to return empty list or defaults so Bloc doesn't crash
    when(
      () => mockRepository.getServices(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer((_) async => []);
    when(() => mockRepository.getFavoriteIds()).thenReturn([]);
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(repository: mockRepository));

    // Verify Initial Splash Screen UI
    expect(find.textContaining('Hoora Assignment'), findsOneWidget);

    // Wait for the Splash Screen delay (2 seconds) and animation to complete
    // We pump for a duration longer than the delay to ensure the timer executes
    await tester.pump(const Duration(seconds: 3));

    // Settle any remaining animations (navigation transition)
    await tester.pumpAndSettle();

    // Verify that we have navigated to the Main Screen
    expect(find.text('Favorite Services'), findsOneWidget);
  });
}
