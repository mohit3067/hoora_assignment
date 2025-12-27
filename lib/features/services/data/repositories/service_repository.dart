import 'package:hive/hive.dart';
import '../../../../core/api/api_client.dart';
import '../models/service_model.dart';

class ServiceRepository {
  final ApiClient apiClient;
  final Box<int> favoritesBox;

  ServiceRepository({required this.apiClient, required this.favoritesBox});

  Future<List<ServiceModel>> getServices({int limit = 20, int skip = 0}) async {
    return await apiClient.fetchServices(limit: limit, skip: skip);
  }

  List<int> getFavoriteIds() {
    return favoritesBox.values.toList();
  }

  Future<void> toggleFavorite(int serviceId) async {
    if (favoritesBox.containsKey(serviceId)) {
      await favoritesBox.delete(serviceId);
    } else {
      await favoritesBox.put(serviceId, serviceId);
    }
  }

  bool isFavorite(int serviceId) {
    return favoritesBox.containsKey(serviceId);
  }
}
