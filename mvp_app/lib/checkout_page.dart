import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'cart_data.dart';
import 'helpers.dart';
import 'api_config.dart';
import 'constants.dart';

/// Checkout page — Stripe integration inline, reads cart from global static list.
/// The talk mentions a "clunky multi-step form causing 40% drop-off at payment step."
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _postcodeController = TextEditingController();
  int _currentStep = 0;
  bool _isProcessing = false;
  String? _error;

  // Feature flag from the talk (slide 20):
  // "Compile-time constant... flip the boolean, rebuild, deploy to TestFlight"
  static const bool useNewCheckout = false;

  Future<void> _processPayment() async {
    if (!isValidSwissPostcode(_postcodeController.text.trim())) {
      setState(() => _error = 'Invalid postcode');
      return;
    }

    setState(() {
      _isProcessing = true;
      _error = null;
    });

    try {
      // Stripe payment — inline HTTP call, reads from global CartData
      final response = await http.post(
        Uri.parse(ApiConfig.checkout),
        headers: {
          'Authorization': 'Bearer ${ApiConfig.authToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'items': CartData.items.map((p) => p.toJson()).toList(),
          'total': CartData.total,
          'shipping_address': {
            'address': _addressController.text,
            'city': _cityController.text,
            'postcode': _postcodeController.text,
          },
        }),
      );

      if (response.statusCode == 401) {
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      if (response.statusCode == 200) {
        CartData.clear();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment successful!')),
        );
      } else {
        setState(() {
          _error = 'Payment failed: ${response.statusCode}';
          _isProcessing = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Payment error: $e';
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 2) {
            setState(() => _currentStep++);
          } else {
            _processPayment();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep--);
        },
        steps: [
          Step(
            title: const Text('Shipping Address'),
            content: Column(
              children: [
                TextField(
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'Address')),
                TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City')),
                TextField(
                    controller: _postcodeController,
                    decoration: const InputDecoration(labelText: 'Postcode')),
              ],
            ),
          ),
          Step(
            title: const Text('Review Order'),
            content: Column(
              children: [
                ...CartData.items.map((p) => ListTile(
                      title: Text(p.name),
                      trailing: Text(formatPrice(
                          calculateDiscount(p.price, p.discountPercent))),
                    )),
                const Divider(),
                Text('Total: ${formatPrice(CartData.total)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Step(
            title: const Text('Payment'),
            content: Column(
              children: [
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: errorColor)),
                if (_isProcessing) const CircularProgressIndicator(),
                if (!_isProcessing)
                  const Text('Click Continue to process payment via Stripe'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
