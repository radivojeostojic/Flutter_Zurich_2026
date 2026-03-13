import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:core_network/core_network.dart';
import 'package:feature_home/src/data/api_product_repository.dart';

/// From the talk (Slide 21):
///   "product_repo_test.dart — 25 lines, 1 mock HTTP client.
///    Tests data layer in isolation. Runs in 200 milliseconds."

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient mockClient;
  late ApiProductRepository repo;

  setUp(() {
    mockClient = MockApiClient();
    repo = ApiProductRepository(apiClient: mockClient);
  });

  test('getProducts returns parsed product list', () async {
    when(() => mockClient.get<List>(
          any(),
          fromJson: any(named: 'fromJson'),
        )).thenAnswer((_) async => []);

    final products = await repo.getProducts();

    expect(products, isEmpty);
    verify(() => mockClient.get(
          '/products?include=discounts',
          fromJson: any(named: 'fromJson'),
        )).called(1);
  });
}
