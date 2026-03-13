import 'package:flutter/material.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'cart_page.dart';
import 'checkout_page.dart';
import 'product_detail_page.dart';
import 'profile_page.dart';
import 'constants.dart';

/// Flat routing — every screen imported directly, no modularity.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      theme: ThemeData(
        colorSchemeSeed: primaryColor,
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginPage(),
        '/home': (_) => const HomePage(),
        '/cart': (_) => const CartPage(),
        '/checkout': (_) => const CheckoutPage(),
        '/profile': (_) => const ProfilePage(),
      },
      // Product detail uses onGenerateRoute because of the /product/:id pattern
      onGenerateRoute: (settings) {
        if (settings.name?.startsWith('/product/') ?? false) {
          final productId = settings.name!.split('/').last;
          return MaterialPageRoute(
            builder: (_) => ProductDetailPage(productId: productId),
          );
        }
        return null;
      },
    );
  }
}
