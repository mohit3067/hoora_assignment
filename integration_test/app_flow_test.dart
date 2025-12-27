import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hoora_mohit/main.dart';
import 'package:hoora_mohit/core/api/api_client.dart';
import 'package:hoora_mohit/features/services/data/repositories/service_repository.dart';
import 'package:hoora_mohit/features/services/presentation/widgets/service_tile.dart';
import 'package:http/http.dart' as http;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    // Mock PathProvider is usually NOT needed for integration tests on real devices
    // as we want to use the real file system.
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets('App start and favorites persistence flow - Integration', (
    tester,
  ) async {
    // 1. Setup
    // Initialize Hive for real.
    await Hive.initFlutter();
    final favoritesBox = await Hive.openBox<int>('favorites_integration_test');

    // Clear box to start fresh
    await favoritesBox.clear();

    final apiClient = ApiClient(client: http.Client());
    final repository = ServiceRepository(
      apiClient: apiClient,
      favoritesBox: favoritesBox,
    );

    // 2. Start App
    await tester.pumpWidget(MyApp(repository: repository));

    // Initial pump
    await tester.pumpAndSettle();

    // 3. Wait for Splash if any
    // Depending on network, this might take time.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    // 4. Verify List Loading/Loaded
    if (find.byType(CircularProgressIndicator).evaluate().isNotEmpty) {
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    // Check if we are at main screen
    expect(find.text('All Services'), findsOneWidget);

    // 5. Interaction
    final tiles = find.byType(ServiceTile);
    expect(tiles, findsWidgets);

    if (tiles.evaluate().isNotEmpty) {
      // Find the first heart icon
      final firstTile = tiles.first;
      final heartIcon = find.descendant(
        of: firstTile,
        matching: find.byIcon(Icons.favorite_border),
      );

      // It might be already favorited from previous run if we didn't clear box?
      // We cleared box. So it should be border.
      if (heartIcon.evaluate().isNotEmpty) {
        await tester.tap(heartIcon.first);
        await tester.pumpAndSettle();

        // Verify it turned into favorite
        expect(find.byIcon(Icons.favorite), findsWidgets);
      }

      // Navigate to Favorites Tab
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      // Should see at least one tile
      expect(find.byType(ServiceTile), findsWidgets);
    }
  });
}
