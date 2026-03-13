import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_models/shared_models.dart';
import '../domain/product_repository.dart';
import 'home_state.dart';

/// All business logic extracted from the God Widget into a testable BLoC.
///
/// From the talk (Slide 21):
///   "home_bloc_test.dart — 30 lines, 2 mocks. Tests business logic
///    without rendering UI."
///
/// Injected repository — the key change from PR #2.
class HomeBloc extends Cubit<HomeState> {
  final ProductRepository _repository;

  HomeBloc({required ProductRepository repository})
      : _repository = repository,
        super(const HomeInitial());

  Future<void> loadProducts() async {
    emit(const HomeLoading());
    try {
      final products = await _repository.getProducts();
      final categories = ['All', ...await _repository.getCategories()];
      emit(HomeLoaded(
        products: products,
        filteredProducts: products,
        categories: categories,
      ));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  void search(String query) {
    final current = state;
    if (current is! HomeLoaded) return;

    final filtered = _applyFilters(
      current.products,
      query,
      current.selectedCategory,
    );
    emit(current.copyWith(searchQuery: query, filteredProducts: filtered));
  }

  void selectCategory(String category) {
    final current = state;
    if (current is! HomeLoaded) return;

    final filtered = _applyFilters(
      current.products,
      current.searchQuery,
      category,
    );
    emit(current.copyWith(
        selectedCategory: category, filteredProducts: filtered));
  }

  List<Product> _applyFilters(
    List<Product> products,
    String query,
    String category,
  ) {
    return products.where((p) {
      final matchesSearch = query.isEmpty ||
          p.name.toLowerCase().contains(query.toLowerCase()) ||
          p.description.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = category == 'All' || p.category == category;
      return matchesSearch && matchesCategory;
    }).toList();
  }
}

