import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:barakah_bites_app/constants.dart'; // ✅ baseUrl

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  _AdminOrdersPageState createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  List<dynamic> orders = [];
  bool isLoading = true;

  // ✅ Use AppConstants.baseUrl and remove the incorrect "/api" prefix
  final Uri apiUrl = Uri.parse("${AppConstants.baseUrl}/orders/admin/all");
  final String updateUrl = "${AppConstants.baseUrl}/orders/admin/status/";

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(apiUrl);
      if (response.statusCode == 200) {
        setState(() {
          orders = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load orders: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load orders: ${e.toString()}")),
      );
    }
  }

  // ✅ Sends the status as a query parameter using updated base URL
  Future<void> _updateStatus(String orderId, String status) async {
    try {
      // Build full URL with orderId, then attach ?status=...
      final uri = Uri.parse("$updateUrl$orderId").replace(
        queryParameters: {'status': status},
      );

      print("🔗 Updating Order: $uri"); // Debugging

      final response = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Status updated!"),
            backgroundColor: Colors.green,
          ),
        );
        _fetchOrders();
      } else {
        throw Exception("Failed: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error updating: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Orders"),
        backgroundColor: Colors.orange,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
          ? const Center(child: Text("No active orders"))
          : RefreshIndicator(
        onRefresh: _fetchOrders,
        child: ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return _buildOrderCard(order);
          },
        ),
      ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    String currentStatus = order['status'] ?? '';
    String nextStatus = _getNextStatus(currentStatus);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Order ID: ${order['orderId']}",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text("User: ${order['userEmail']}"),
            Text("Address: ${order['address']}"),
            Text("Total: ₹${order['finalAmount']}"),
            Text(
              "Status: $currentStatus",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _getStatusColor(currentStatus),
              ),
            ),
            const SizedBox(height: 10),

            // Show items (guard for null)
            if (order['items'] != null)
              ...order['items'].map<Widget>((item) {
                return Text("• ${item['foodName']} x${item['quantity']}");
              }).toList(),

            const SizedBox(height: 10),

            // Single dropdown for next logical status
            if (nextStatus.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: DropdownButton<String>(
                  value: nextStatus,
                  hint: const Text("Update Status"),
                  items: [
                    DropdownMenuItem(
                      value: nextStatus,
                      child: Text("Mark as $nextStatus"),
                    ),
                  ],
                  onChanged: (newValue) {
                    if (newValue != null) {
                      _updateStatus(order['orderId'], newValue);
                    }
                  },
                ),
              )
          ],
        ),
      ),
    );
  }

  String _getNextStatus(String currentStatus) {
    switch (currentStatus) {
      case 'ORDERED':
        return 'PREPARING';
      case 'PREPARING':
        return 'OUT_FOR_DELIVERY';
      case 'OUT_FOR_DELIVERY':
        return 'DELIVERED';
      default:
        return ''; // No further action
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'DELIVERED':
        return Colors.green;
      case 'PREPARING':
      case 'OUT_FOR_DELIVERY':
        return Colors.orange;
      case 'ORDERED':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
