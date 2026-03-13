import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_models/shared_models.dart';
import 'package:feature_home/src/bloc/home_bloc.dart';
import 'package:feature_home/src/bloc/home_state.dart';
import 'package:feature_home/src/domain/product_repository.dart';

/// From the talk (Slide 21):
///   "home_bloc_test.dart — 30 lines, 2 mocks.
///    Tests business logic without rendering UI."

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository mockRepo;
  late HomeBloc bloc;

  setUp(() {
    mockRepo = MockProductRepository();
    bloc = HomeBloc(repository: mockRepo);
  });

  test('loadProducts emits HomeLoaded with products', () async {
    final products = [
      Product(
        id: '1', name: 'Widget', description: 'A widget',
        price: 29.99, imageUrl: 'https://img.test/1.jpg', category: 'Tools',
      ),
    ];

    when(() => mockRepo.getProducts()).thenAnswer((_) async => products);
    when(() => mockRepo.getCategories()).thenAnswer((_) async => ['Tools']);

    await bloc.loadProducts();

    expect(bloc.state, isA<HomeLoaded>());
    expect((bloc.state as HomeLoaded).products, equals(products));
  });
}
