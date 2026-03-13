import 'package:core_network/core_network.dart';
import 'package:shared_models/shared_models.dart';
import '../domain/product_repository.dart';

/// Concrete implementation — uses ApiClient from core_network.
/// No direct http.get calls. No hardcoded URLs.
class ApiProductRepository implements ProductRepository {
  final ApiClient _apiClient;

  const ApiProductRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<List<Product>> getProducts() => _apiClient.get(
        '/products?include=discounts',
        fromJson: (json) => (json as List)
            .map((j) => Product.fromJson(j as Map<String, dynamic>))
            .toList(),
      );

  @override
  Future<Product> getProductById(String id) => _apiClient.get(
        '/products/$id',
        fromJson: (json) => Product.fromJson(json as Map<String, dynamic>),
      );

  @override
  Future<List<String>> getCategories() => _apiClient.get(
        '/categories',
        fromJson: (json) =>
            (json as List).map((c) => c as String).toList(),
      );
}
