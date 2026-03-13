import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'user.dart';
import 'order.dart';
import 'helpers.dart';
import 'api_config.dart';
import 'constants.dart';

/// Profile page with order history — same pattern: inline HTTP, inline JSON.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? _user;
  List<Order> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      // Two HTTP calls, both inline, both with hardcoded URLs
      final userResponse = await http.get(
        Uri.parse(ApiConfig.profile),
        headers: {'Authorization': 'Bearer ${ApiConfig.authToken}'},
      );
      final ordersResponse = await http.get(
        Uri.parse(ApiConfig.orders),
        headers: {'Authorization': 'Bearer ${ApiConfig.authToken}'},
      );

      if (userResponse.statusCode == 401 || ordersResponse.statusCode == 401) {
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      final userData = jsonDecode(userResponse.body) as Map<String, dynamic>;
      final ordersData = jsonDecode(ordersResponse.body) as List;

      setState(() {
        _user = User.fromJson(userData);
        _orders = ordersData
            .map((j) => Order.fromJson(j as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _logout() {
    ApiConfig.authToken = null;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_user != null) ...[
            CircleAvatar(
              radius: 40,
              backgroundImage:
                  _user!.avatarUrl != null ? NetworkImage(_user!.avatarUrl!) : null,
              child: _user!.avatarUrl == null ? Text(_user!.name[0]) : null,
            ),
            const SizedBox(height: 16),
            Text(_user!.name, style: Theme.of(context).textTheme.headlineSmall),
            Text(_user!.email, style: const TextStyle(color: Colors.grey)),
          ],
          const SizedBox(height: 32),
          Text('Order History', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_orders.isEmpty)
            const Text('No orders yet')
          else
            ..._orders.map((order) => Card(
                  child: ListTile(
                    title: Text('Order #${order.id}'),
                    subtitle: Text(
                        '${order.items.length} items · ${formatPrice(order.total)}'),
                    trailing: Text(formatOrderStatus(order.status)),
                  ),
                )),
        ],
      ),
    );
  }
}
