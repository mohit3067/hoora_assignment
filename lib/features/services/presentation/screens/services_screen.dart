import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../../core/logic/theme_cubit.dart';
import '../../logic/bloc/services_bloc.dart';
import '../../logic/bloc/services_state.dart';
import '../../logic/bloc/services_event.dart';
import '../widgets/service_tile.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ServicesBloc>().add(LoadMoreServices());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Favorite Services',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          actions: [
            BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return IconButton(
                  icon: Icon(
                    themeMode == ThemeMode.light
                        ? Icons.light_mode
                        : Icons.dark_mode,
                  ),
                  onPressed: () {
                    context.read<ThemeCubit>().toggleTheme();
                  },
                );
              },
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'All Services', icon: Icon(Icons.grid_view)),
              Tab(text: 'Favorites', icon: Icon(Icons.favorite)),
            ],
          ),
        ),
        body: BlocBuilder<ServicesBloc, ServicesState>(
          builder: (context, state) {
            if (state is ServicesLoading) {
              return const ServiceListShimmer();
            } else if (state is ServicesError) {
              return Center(child: Text('Error: ${state.message}'));
            } else if (state is ServicesLoaded) {
              final allServices = state.services;
              final favoriteServices = state.services
                  .where((s) => state.favoriteIds.contains(s.id))
                  .toList();

              return TabBarView(
                children: [
                  allServices.isEmpty
                      ? const Center(child: Text("No services available"))
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.only(top: 16, bottom: 16),
                          itemCount: state.hasReachedMax
                              ? allServices.length
                              : allServices.length + 1,
                          itemBuilder: (context, index) {
                            if (index >= allServices.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final service = allServices[index];
                            final isFav = state.favoriteIds.contains(
                              service.id,
                            );
                            return ServiceTile(
                              service: service,
                              isFavorite: isFav,
                              onToggleFavorite: () {
                                context.read<ServicesBloc>().add(
                                  ToggleFavoriteService(service.id),
                                );
                              },
                            );
                          },
                        ),

                  favoriteServices.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.favorite_border,
                                size: 64,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text("No favorites yet"),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 16, bottom: 16),
                          itemCount: favoriteServices.length,
                          itemBuilder: (context, index) {
                            final service = favoriteServices[index];
                            return ServiceTile(
                              service: service,
                              isFavorite: true,
                              onToggleFavorite: () {
                                context.read<ServicesBloc>().add(
                                  ToggleFavoriteService(service.id),
                                );
                              },
                            );
                          },
                        ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
