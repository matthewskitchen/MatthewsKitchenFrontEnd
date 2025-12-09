import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:barakah_bites_app/constants.dart'; // ✅ for AppConstants.baseUrl

class Order {
  final String orderId;
  final String userEmail;
  final String address;
  final double totalAmount;
  final double discount;
  final double gst;
  final double deliveryFee;
  final double finalAmount;
  final String paymentMode;
  final List<OrderItem> items;
  final DateTime orderedAt;
  final String status;

  Order({
    required this.orderId,
    required this.userEmail,
    required this.address,
    required this.totalAmount,
    required this.discount,
    required this.gst,
    required this.deliveryFee,
    required this.finalAmount,
    required this.paymentMode,
    required this.items,
    required this.orderedAt,
    required this.status,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['orderId']?.toString() ?? '',
      userEmail: json['userEmail']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      gst: (json['gst'] ?? 0).toDouble(),
      deliveryFee: (json['deliveryFee'] ?? 0).toDouble(),
      finalAmount: (json['finalAmount'] ?? 0).toDouble(),
      paymentMode: json['paymentMode']?.toString() ?? '',
      status: json['status']?.toString() ?? 'PENDING',
      items: (json['items'] as List? ?? [])
          .map((itemJson) => OrderItem.fromJson(itemJson))
          .toList(),
      orderedAt: DateTime.tryParse(json['orderedAt'] ?? '') ?? DateTime.now(),
    );
  }
}

class OrderItem {
  final String foodName;
  final int quantity;
  final double priceAtOrder;

  OrderItem({
    required this.foodName,
    required this.quantity,
    required this.priceAtOrder,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      foodName: json['foodName']?.toString() ?? '',
      quantity: json['quantity'] ?? 0,
      priceAtOrder: (json['priceAtOrder'] ?? 0).toDouble(),
    );
  }
}

class MyOrdersPage extends StatefulWidget {
  final String userEmail;
  const MyOrdersPage({super.key, required this.userEmail});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  bool _isLoading = true;
  List<Order> _orders = [];
  List<Order> _filteredOrders = [];
  String? _errorMessage;
  String _selectedStatus = 'ALL';

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    // ✅ Use baseUrl from constants
    final String url =
        '${AppConstants.baseUrl}/api/orders/user/${Uri.encodeComponent(widget.userEmail)}';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _orders = data.map((item) => Order.fromJson(item)).toList();
            _filteredOrders = List<Order>.from(_orders);
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Failed to load orders: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _updateFilter(String status) {
    setState(() {
      _selectedStatus = status;
      if (_selectedStatus == 'ALL') {
        _filteredOrders = List<Order>.from(_orders);
      } else {
        _filteredOrders = _orders
            .where((order) => order.status.toUpperCase() == _selectedStatus)
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Error: $_errorMessage',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    if (_orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 20),
            const Text(
              'No Orders Yet!',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54),
            ),
            const SizedBox(height: 10),
            const Text(
              'Your past orders will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildFilterChips(),
        Expanded(
          child: _filteredOrders.isEmpty
              ? Center(
            child: Text(
              'No orders match this filter.',
              style:
              TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            itemCount: _filteredOrders.length,
            itemBuilder: (context, index) {
              final order = _filteredOrders[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  leading: Icon(Icons.receipt_long_outlined,
                      color: Theme.of(context).primaryColor),
                  title: Text(
                    'Order #${order.orderId}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  subtitle: Text(
                    '${DateFormat.yMMMd().format(order.orderedAt.toLocal())} • ₹${order.finalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: 14, color: Colors.grey[600]),
                  ),
                  trailing: _getStatusChip(order.status),
                  children: [
                    _buildOrderDetails(order),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final List<String> statuses = [
      'ALL',
      'PENDING',
      'DELIVERED',
      'PREPARING',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const SizedBox(width: 12),
            ...statuses.map((status) {
              final isSelected = _selectedStatus == status;
              return Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 4.0),
                child: ChoiceChip(
                  label: Text(status),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      _updateFilter(status);
                    }
                  },
                  backgroundColor: Colors.grey[200],
                  selectedColor: Theme.of(context)
                      .primaryColor
                      .withOpacity(0.8),
                  labelStyle: TextStyle(
                    color:
                    isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  shape: const StadiumBorder(),
                ),
              );
            }).toList(),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

  Widget _getStatusChip(String status) {
    Color chipColor;
    String chipText;

    switch (status.toUpperCase()) {
      case 'DELIVERED':
        chipColor = Colors.green;
        chipText = 'Delivered';
        break;
      case 'PENDING':
        chipColor = Colors.orange;
        chipText = 'Pending';
        break;
      case 'PREPARING':
        chipColor = Colors.red;
        chipText = 'Preparing';
        break;
      default:
        chipColor = Colors.grey;
        chipText = status;
    }

    return Chip(
      label: Text(
        chipText,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      backgroundColor: chipColor,
      padding:
      const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _buildOrderDetails(Order order) {
    return Container(
      color: Colors.black.withOpacity(0.03),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Delivery Address'),
          const SizedBox(height: 8),
          Text(
            order.address,
            style:
            TextStyle(color: Colors.grey[800], fontSize: 14),
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Items'),
          const SizedBox(height: 8),
          ...order.items.map(
                (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantity} x ${item.foodName}',
                      style:
                      TextStyle(color: Colors.grey[800]),
                    ),
                  ),
                  Text(
                    '₹${(item.quantity * item.priceAtOrder).toStringAsFixed(2)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Payment Summary'),
          const SizedBox(height: 8),
          _buildPriceDetailRow(
            'Subtotal',
            '₹${order.totalAmount.toStringAsFixed(2)}',
          ),
          _buildPriceDetailRow(
            'GST',
            '₹${order.gst.toStringAsFixed(2)}',
          ),
          _buildPriceDetailRow(
            'Delivery Fee',
            '₹${order.deliveryFee.toStringAsFixed(2)}',
          ),
          _buildPriceDetailRow(
            'Discount',
            '- ₹${order.discount.toStringAsFixed(2)}',
            isDiscount: true,
          ),
          const Divider(height: 24, thickness: 1),
          _buildPriceDetailRow(
            'Total Paid (${order.paymentMode})',
            '₹${order.finalAmount.toStringAsFixed(2)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildPriceDetailRow(
      String title,
      String value, {
        bool isTotal = false,
        bool isDiscount = false,
      }) {
    final titleStyle = TextStyle(
      fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
      color: Colors.grey[700],
      fontSize: isTotal ? 16 : 14,
    );
    final valueStyle = TextStyle(
      fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
      color: isDiscount ? Colors.red[700] : Colors.black87,
      fontSize: isTotal ? 16 : 14,
    );

    return Padding(
      padding:
      const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: titleStyle),
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}
