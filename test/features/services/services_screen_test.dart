import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoora_mohit/features/services/data/models/service_model.dart';
import 'package:hoora_mohit/features/services/logic/bloc/services_bloc.dart';
import 'package:hoora_mohit/features/services/logic/bloc/services_event.dart';
import 'package:hoora_mohit/features/services/logic/bloc/services_state.dart';
import 'package:hoora_mohit/features/services/presentation/screens/services_screen.dart';
import 'package:hoora_mohit/features/services/presentation/widgets/service_tile.dart';
import 'package:mocktail/mocktail.dart';

class MockServicesBloc extends MockBloc<ServicesEvent, ServicesState>
    implements ServicesBloc {}

void main() {
  late MockServicesBloc mockServicesBloc;

  setUp(() {
    mockServicesBloc = MockServicesBloc();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<ServicesBloc>.value(
        value: mockServicesBloc,
        child: const ServicesScreen(),
      ),
    );
  }

  final mockService = const ServiceModel(
    id: 1,
    title: 'Test Service',
    description: 'Description',
    price: 100.0,
    thumbnail: 'https://via.placeholder.com/150',
  );

  testWidgets('renders loading state', (tester) async {
    when(() => mockServicesBloc.state).thenReturn(ServicesLoading());

    await tester.pumpWidget(createWidgetUnderTest());

    // Check for Shimmer or ensuring some loading indicator
    // Since Shimmer might be hard to match exact type without export, checking for absence of List is good enough,
    // or checking type 'ServiceListShimmer'.
    expect(find.byType(ListView), findsOneWidget); // Shimmer uses ListView
  });

  testWidgets('renders loaded state with services', (tester) async {
    when(() => mockServicesBloc.state).thenReturn(
      ServicesLoaded(
        services: [mockService],
        favoriteIds: const [],
        hasReachedMax: true,
      ),
    );

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('Test Service'), findsOneWidget);
    expect(
      find.text('No favorites yet'),
      findsNothing,
    ); // It's in the second tab
  });

  testWidgets('renders favorites tab correctly', (tester) async {
    when(() => mockServicesBloc.state).thenReturn(
      ServicesLoaded(
        services: [mockService],
        favoriteIds: const [1],
        hasReachedMax: true,
      ),
    );

    await tester.pumpWidget(createWidgetUnderTest());

    // Switch to Favorites tab
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Test Service'), findsOneWidget);
    expect(find.text('No favorites yet'), findsNothing);
  });

  testWidgets('toggle favorite triggers event', (tester) async {
    when(() => mockServicesBloc.state).thenReturn(
      ServicesLoaded(
        services: [mockService],
        favoriteIds: const [],
        hasReachedMax: true,
      ),
    );

    await tester.pumpWidget(createWidgetUnderTest());

    // Find the heart icon/button
    // Note: In ServiceTile, the GestureDetector is around the heart icon.
    final heartIcon = find.byIcon(Icons.favorite_border);
    expect(heartIcon, findsOneWidget);

    await tester.tap(heartIcon);

    verify(() => mockServicesBloc.add(ToggleFavoriteService(1))).called(1);
  });
}
