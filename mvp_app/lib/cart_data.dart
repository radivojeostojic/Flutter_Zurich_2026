import 'product.dart';
import 'helpers.dart';

/// Global mutable cart state.
/// Any widget anywhere in the app can read and modify this list.
/// No streams, no events, no way to know when it changes.
class CartData {
  static List<Product> items = [];

  static int get itemCount => items.length;

  static double get total {
    double sum = 0;
    for (final item in items) {
      sum += calculateDiscount(item.price, item.discountPercent);
    }
    return sum;
  }

  static void add(Product product) {
    items.add(product);
  }

  static void remove(String productId) {
    items.removeWhere((p) => p.id == productId);
  }

  static void clear() {
    items.clear();
  }
}
