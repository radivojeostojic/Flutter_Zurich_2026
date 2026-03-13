import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'product.dart';
import 'cart_data.dart';
import 'helpers.dart';
import 'constants.dart';
import 'api_config.dart';

/// THE GOD WIDGET — 450 lines in the real codebase, condensed here.
///
/// Six responsibilities in one file:
///   1. HTTP calls (hardcoded URL)
///   2. JSON parsing (inline jsonDecode)
///   3. State management (setState for everything)
///   4. Cart logic (reads/writes global static list)
///   5. Navigation (Navigator inside business methods)
///   6. UI rendering (search, filters, grid, cart badge)
///
/// Every feature request touches this file.
/// Every bug fix risks breaking something unrelated.

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final List<String> _categories = ['All'];

  // SIN #1: initState triggers a real HTTP call. No way to intercept in tests.
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // SIN #2 & #3: HTTP + JSON parsing + setState, all in one method.
  // Creates its own HTTP client inline — not injected, not configurable.
  // This is why the commented-out test file said:
  //   "// TODO: figure out how to mock the API call"
  Future<void> _loadProducts() async {
    try {
      // Hardcoded URL right inside the widget
      final response = await http.get(
        Uri.parse('${ApiConfig.products}?include=discounts'),
        headers: {
          'Authorization': 'Bearer ${ApiConfig.authToken}',
          'Content-Type': 'application/json',
        },
      );

      // SIN #5: Navigation from inside a business method
      if (response.statusCode == 401) {
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      if (response.statusCode != 200) {
        setState(() {
          _error = 'Failed to load products: ${response.statusCode}';
          _isLoading = false;
        });
        return;
      }

      // Inline JSON parsing — no repository, no mapper, no DTO
      final List<dynamic> jsonList = jsonDecode(response.body) as List;
      final products =
          jsonList.map((j) => Product.fromJson(j as Map<String, dynamic>)).toList();

      // Extract unique categories
      final cats = <String>{'All'};
      for (final p in products) {
        cats.add(p.category);
      }

      // SIN #3: setState for everything — loading, products, categories, error
      setState(() {
        _products = products;
        _filteredProducts = products;
        _categories
          ..clear()
          ..addAll(cats);
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  // SIN #4: Cart logic — modifies global static list, then setState to update badge
  void _addToCart(Product product) {
    CartData.add(product);
    setState(() {}); // Rebuild the whole 450-line widget tree for a badge update

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} added to cart')),
    );
  }

  // Search logic — tangled into the same class as HTTP, cart, and UI
  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      _applyFilters();
    });
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
      _applyFilters();
    });
  }

  void _applyFilters() {
    _filteredProducts = _products.where((p) {
      final matchesSearch =
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  // SIN #6: The entire UI in one monolithic build method.
  // Search bar, category chips, product grid, cart badge, pull-to-refresh —
  // all in a single method that rebuilds on every setState.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopApp'),
        actions: [
          // Cart badge — reads from global static list
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => Navigator.pushNamed(context, '/cart'),
              ),
              if (CartData.itemCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: errorColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${CartData.itemCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, style: const TextStyle(color: errorColor)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _error = null;
                          });
                          _loadProducts();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadProducts,
                  child: Column(
                    children: [
                      // --- Search bar (inline, not a separate widget) ---
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          onChanged: _onSearch,
                          decoration: InputDecoration(
                            hintText: 'Search products...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                      // --- Category filter chips (inline) ---
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _categories.length,
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: cat == _selectedCategory,
                                onSelected: (_) => _onCategoryChanged(cat),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),

                      // --- Product grid (inline) ---
                      Expanded(
                        child: _filteredProducts.isEmpty
                            ? const Center(child: Text('No products found'))
                            : GridView.builder(
                                padding: const EdgeInsets.all(16),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.7,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: _filteredProducts.length,
                                itemBuilder: (context, index) {
                                  final product = _filteredProducts[index];
                                  return _buildProductCard(product);
                                },
                              ),
                      ),
                    ],
                  ),
                ),
    );
  }

  // Even the product card is built inline — not a separate widget.
  Widget _buildProductCard(Product product) {
    final discountedPrice =
        calculateDiscount(product.price, product.discountPercent);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/product/${product.id}'),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Image.network(product.imageUrl, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (product.discountPercent != null)
                    Text(formatPrice(product.price),
                        style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey)),
                  Text(formatPrice(discountedPrice),
                      style: const TextStyle(
                          color: primaryColor, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            // Add to cart — modifies global state directly
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => _addToCart(product),
                icon: const Icon(Icons.add_shopping_cart, size: 16),
                label: const Text('Add to Cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
