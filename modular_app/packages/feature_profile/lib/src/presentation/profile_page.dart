import 'package:flutter/material.dart';
import 'package:core_network/core_network.dart';
import 'package:shared_models/shared_models.dart';

/// Profile page — uses ApiClient from core_network, not raw http.get.
class ProfilePage extends StatelessWidget {
  final ApiClient apiClient;

  const ProfilePage({required this.apiClient, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () {
              // Logout handled via AuthStateProvider
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: const Center(child: Text('Profile & Order History')),
    );
  }
}
