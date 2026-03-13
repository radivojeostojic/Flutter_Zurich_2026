import 'package:shared_models/shared_models.dart';

/// Abstract interface — extracted in PR #1 of the "Three PRs" phase.
///
/// From the talk (Slide 14):
///   "New file: product_repository.dart. One class, one method: getProducts().
///    All the HTTP and JSON parsing that was inside the widget — moved here."
///
/// From the talk (Slide 17):
///   "PR #3: Make ProductRepository abstract. Now the widget depends on
///    the abstraction. Production gets ApiProductRepository. Tests get
///    MockProductRepository."
abstract class ProductRepository {
  Future<List<Product>> getProducts();
  Future<Product> getProductById(String id);
  Future<List<String>> getCategories();
}
