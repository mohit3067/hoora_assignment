import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoora_mohit/features/services/data/models/service_model.dart';
import 'package:hoora_mohit/features/services/presentation/widgets/service_tile.dart';
import 'package:mocktail/mocktail.dart';

// Helper to mock network images
class TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _createMockImageHttpClient(context);
  }
}

HttpClient _createMockImageHttpClient(SecurityContext? _) {
  return MockHttpClient();
}

class MockHttpClient extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return MockHttpClientRequest();
  }
}

class MockHttpClientRequest extends Fake implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() async {
    return MockHttpClientResponse();
  }
}

class MockHttpClientResponse extends Fake
    with Stream<List<int>>
    implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => 1;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final List<int> imageBytes = [
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      0x00,
      0x00,
      0x00,
      0x0D,
      0x49,
      0x48,
      0x44,
      0x52,
      0x00,
      0x00,
      0x00,
      0x01,
      0x00,
      0x00,
      0x00,
      0x01,
      0x08,
      0x06,
      0x00,
      0x00,
      0x00,
      0x1F,
      0x15,
      0xC4,
      0x89,
      0x00,
      0x00,
      0x00,
      0x0A,
      0x49,
      0x44,
      0x41,
      0x54,
      0x78,
      0x9C,
      0x63,
      0x00,
      0x01,
      0x00,
      0x00,
      0x05,
      0x00,
      0x01,
      0x0D,
      0x0A,
      0x2D,
      0xB4,
      0x00,
      0x00,
      0x00,
      0x00,
      0x49,
      0x45,
      0x4E,
      0x44,
      0xAE,
      0x42,
      0x60,
      0x82,
    ];
    return Stream.value(imageBytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = TestHttpOverrides();
  });

  group('ServiceTile Widget Test', () {
    const tService = ServiceModel(
      id: 1,
      title: 'Cleaning Service',
      description: 'Best cleaning service',
      price: 50,
      thumbnail: 'https://example.com/image.png',
    );

    testWidgets('renders service information correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServiceTile(
              service: tService,
              isFavorite: false,
              onToggleFavorite: () {},
            ),
          ),
        ),
      );

      expect(find.text('Cleaning Service'), findsOneWidget);
      expect(find.text('\$50.0'), findsOneWidget);
      expect(find.text('Best cleaning service'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('shows filled heart when isFavorite is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServiceTile(
              service: tService,
              isFavorite: true, // true
              onToggleFavorite: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('calls onToggleFavorite when heart icon is tapped', (
      tester,
    ) async {
      bool detailsPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServiceTile(
              service: tService,
              isFavorite: false,
              onToggleFavorite: () {
                detailsPressed = true;
              },
            ),
          ),
        ),
      );

      final heartIcon = find.byIcon(Icons.favorite_border);
      await tester.tap(heartIcon);
      await tester.pump();

      expect(detailsPressed, true);
    });
  });
}
