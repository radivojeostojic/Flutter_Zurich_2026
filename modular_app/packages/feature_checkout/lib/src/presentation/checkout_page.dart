import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/checkout_bloc.dart';

/// Checkout page — clean UI, business logic in CheckoutBloc.
class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: BlocConsumer<CheckoutBloc, CheckoutState>(
        listener: (context, state) {
          if (state is CheckoutSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Payment successful!')),
            );
            // Navigate back — handled by router
          }
          if (state is CheckoutAuthExpired) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Session expired. Please log in again.')),
            );
            // Redirect to login — handled by router listening to auth state
          }
        },
        builder: (context, state) => switch (state) {
          CheckoutProcessing() =>
            const Center(child: CircularProgressIndicator()),
          CheckoutError(:final message) =>
            Center(child: Text(message)),
          _ => const Center(child: Text('Checkout form here')),
        },
      ),
    );
  }
}
