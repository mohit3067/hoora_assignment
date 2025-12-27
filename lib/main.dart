import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

import 'core/constants/theme.dart';
import 'core/api/api_client.dart';
import 'core/logic/theme_cubit.dart';
import 'features/services/data/repositories/service_repository.dart';
import 'features/services/logic/bloc/services_bloc.dart';
import 'features/services/logic/bloc/services_event.dart';
import 'features/services/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Init Hive
  await Hive.initFlutter();
  final favoritesBox = await Hive.openBox<int>('favorites');

  // 2. Dependencies
  final apiClient = ApiClient(client: http.Client());
  final repository = ServiceRepository(
    apiClient: apiClient,
    favoritesBox: favoritesBox,
  );

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final ServiceRepository repository;

  const MyApp({Key? key, required this.repository}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [RepositoryProvider.value(value: repository)],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(
            create: (context) =>
                ServicesBloc(repository: repository)..add(LoadServices()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'Favorite Services',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }
}
