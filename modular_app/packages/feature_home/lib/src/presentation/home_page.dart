import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_state.dart';
import 'search_bar.dart' as app;
import 'category_filter.dart';
import 'product_grid.dart';

/// home_page.dart — THE AFTER.
///
/// From the talk (Slide 26):
///   "80 lines. A StatelessWidget — not even stateful anymore.
///    It creates a BlocProvider, gives it a HomeBloc from the DI container,
///    and renders a Scaffold with three child widgets:
///    SearchBar, CategoryFilter, and ProductGrid.
///
///    This file will never grow back to 450 lines. There's nothing to put in it.
///    It's a composition root — it assembles pieces."
class HomePage extends StatelessWidget {
  final HomeBloc Function() createBloc;

  const HomePage({required this.createBloc, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => createBloc()..loadProducts(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ShopApp'),
          actions: const [_CartBadge()],
        ),
        body: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) => switch (state) {
            HomeInitial() || HomeLoading() =>
              const Center(child: CircularProgressIndicator()),
            HomeError(:final message) =>
              Center(child: Text(message)),
            HomeLoaded() => RefreshIndicator(
                onRefresh: () => context.read<HomeBloc>().loadProducts(),
                child: const Column(
                  children: [
                    app.SearchBar(),
                    CategoryFilter(),
                    Expanded(child: ProductGrid()),
                  ],
                ),
              ),
          },
        ),
      ),
    );
  }
}

class _CartBadge extends StatelessWidget {
  const _CartBadge();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.shopping_cart),
      onPressed: () {
        // Navigation handled by go_router — no Navigator.pushNamed
      },
    );
  }
}
