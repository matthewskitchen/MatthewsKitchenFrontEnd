// lib/pages/live_orders_page.dart
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:barakah_bites_app/constants.dart'; // ✅ for AppConstants.baseUrl

class LiveOrdersPage extends StatefulWidget {
  const LiveOrdersPage({super.key});

  @override
  State<LiveOrdersPage> createState() => _LiveOrdersPageState();
}

class _LiveOrdersPageState extends State<LiveOrdersPage> {
  // ✅ Use baseUrl from constants
  final String apiUrl = "${AppConstants.baseUrl}/api/orders/admin/all";
  final String updateUrl = "${AppConstants.baseUrl}/api/orders/admin/status/";

  final List<String> _stages = const [
    'ORDERED',
    'PREPARING',
    'OUT_FOR_DELIVERY',
    'DELIVERED'
  ];

  List<dynamic> orders = [];
  List<dynamic> _filteredOrders = [];
  String _selectedStatus = 'All';
  bool isLoading = true;

  bool _blinkOn = true;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 850), (_) {
      if (mounted) setState(() => _blinkOn = !_blinkOn);
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        setState(() {
          orders = jsonDecode(response.body);
          isLoading = false;
          _applyFiltersAndSort();
        });
      } else {
        throw Exception('Failed to load orders: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load orders: $e")),
      );
    }
  }

  void _applyFiltersAndSort() {
    List<dynamic> tempOrders = List.from(orders);

    // In "All" tab show only NON-DELIVERED orders
    if (_selectedStatus == 'All') {
      tempOrders =
          tempOrders.where((order) => order['status'] != 'DELIVERED').toList();
    } else {
      tempOrders =
          tempOrders.where((order) => order['status'] == _selectedStatus).toList();
    }

    // Sort newest first
    tempOrders.sort((a, b) {
      try {
        final DateTime timeA = DateTime.parse(a['orderTimestamp']);
        final DateTime timeB = DateTime.parse(b['orderTimestamp']);
        return timeB.compareTo(timeA);
      } catch (_) {
        return 0;
      }
    });

    setState(() => _filteredOrders = tempOrders);
  }

  Future<void> _updateStatus(String orderId, String status) async {
    try {
      final uri = Uri.parse("$updateUrl$orderId")
          .replace(queryParameters: {'status': status});

      final response =
      await http.put(uri, headers: {'Content-Type': 'application/json'});
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Status updated!"),
            backgroundColor: Colors.green,
          ),
        );
        _fetchOrders();
      } else {
        throw Exception("Failed: ${response.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // Colors per status
  Color _statusColor(String status) {
    switch (status) {
      case 'DELIVERED':
        return Colors.green;
      case 'OUT_FOR_DELIVERY':
        return Colors.orange.shade700;
      case 'PREPARING':
        return Colors.orange;
      case 'ORDERED':
      default:
        return Colors.blue;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'ORDERED':
        return Icons.check_circle_rounded;
      case 'PREPARING':
        return Icons.restaurant_menu_rounded;
      case 'OUT_FOR_DELIVERY':
        return Icons.inventory_2_rounded;
      case 'DELIVERED':
        return Icons.delivery_dining_rounded;
      default:
        return Icons.radio_button_unchecked;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Orders"),
        actions: [
          IconButton(
            onPressed: _fetchOrders,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredOrders.isEmpty
                ? Center(
              child: Text(
                _selectedStatus == 'All'
                    ? "No active orders"
                    : "No orders with status: $_selectedStatus",
              ),
            )
                : RefreshIndicator(
              onRefresh: _fetchOrders,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 6),
                itemCount: _filteredOrders.length,
                itemBuilder: (context, index) {
                  final order = _filteredOrders[index];
                  return _buildOrderCard(order, index == 0, dark);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final List<String> filters = ['All', ..._stages];

    String formatStatus(String status) {
      if (status == 'All') return 'All';
      return status
          .replaceAll('_', ' ')
          .toLowerCase()
          .split(' ')
          .map((w) => w[0].toUpperCase() + w.substring(1))
          .join(' ');
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((status) {
            final isSelected = _selectedStatus == status;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: FilterChip(
                label: Text(formatStatus(status)),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedStatus = status;
                      _applyFiltersAndSort();
                    });
                  }
                },
                backgroundColor: Colors.grey.shade200,
                selectedColor: _statusColor(status).withAlpha(200),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
                checkmarkColor: Colors.white,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildOrderCard(dynamic order, bool isTop, bool dark) {
    final String status = order['status'];
    final Color accent = _statusColor(status);
    final String priceText =
        "₹${order['finalAmount'] ?? order['totalAmount']}";

    final items = (order['items'] as List<dynamic>? ?? []);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: isTop
            ? BorderSide(color: accent.withOpacity(0.35), width: 1)
            : BorderSide(color: Colors.transparent),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ========= HEADER ==========
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: accent.withOpacity(0.1),
                  child: Icon(_statusIcon(status), color: accent),
                ),
                const SizedBox(width: 10),

                // ========= ORDER DETAILS COLUMN ==========
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// ORDER ID
                      Text(
                        "Order ID: ${order['orderId']}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),

                      const SizedBox(height: 2),

                      /// ⭐ NAME FIELD (optional)
                      if (order['name'] != null &&
                          order['name'].toString().trim().isNotEmpty)
                        Row(
                          children: [
                            const Icon(Icons.person,
                                size: 14, color: Colors.blueGrey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                order['name'],
                                style: TextStyle(
                                  fontSize: 13,
                                  color: dark
                                      ? Colors.grey[300]
                                      : Colors.grey[800],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 4),

                      /// ADDRESS + ITEMS
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              size: 14, color: Colors.redAccent),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              "${order['address']} • ${items.length} items",
                              style: TextStyle(
                                  fontSize: 13,
                                  color: dark
                                      ? Colors.grey[300]
                                      : Colors.grey[700]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                _HeaderPriceAndToggle(priceText: priceText, onTap: () {}),
              ],
            ),

            const SizedBox(height: 10),
            const Divider(height: 1),

            // ========= ITEMS LIST =========
            Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: const Text(
                  "Items",
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87),
                ),
                trailing: const Icon(Icons.expand_more),
                children: [
                  const SizedBox(height: 6),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        "No items found",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  else
                    ...items.map((it) {
                      return Padding(
                        padding: const EdgeInsets.only(
                            bottom: 6.0, left: 2, right: 2),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text("• ${it['foodName']}")),
                            Text("x${it['quantity']}"),
                          ],
                        ),
                      );
                    }).toList(),
                  const SizedBox(height: 6),
                ],
              ),
            ),

            const Divider(height: 1),
            const SizedBox(height: 10),

            const Text(
              "Order Status",
              style: TextStyle(
                  fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 12),

            _buildStraightStatusBar(order),
            const SizedBox(height: 8),
            _buildStatusLabels(order),
          ],
        ),
      ),
    );
  }

  Widget _buildStraightStatusBar(dynamic order) {
    final String current = order['status'];
    final int currentIndex = _stages.indexOf(current);
    final String orderId = order['orderId'];

    final double progressFactor =
        currentIndex / (_stages.length - 1);

    return LayoutBuilder(builder: (context, constraints) {
      return Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: 4,
            width: constraints.maxWidth,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          FractionallySizedBox(
            widthFactor: progressFactor.clamp(0.0, 1.0),
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_stages.length, (i) {
              final bool isDone = i < currentIndex;
              final bool isCurrent = i == currentIndex;
              final bool canTap =
                  i == currentIndex + 1 && current != 'DELIVERED';

              Color bg;
              Color fg;

              if (isDone) {
                bg = Colors.green;
                fg = Colors.white;
              } else if (isCurrent) {
                bg = Colors.deepOrange;
                fg = Colors.white;
              } else if (canTap) {
                bg = Colors.blueGrey.shade200;
                fg = Colors.white;
              } else {
                bg = Colors.grey.shade300;
                fg = Colors.grey.shade600;
              }

              return GestureDetector(
                onTap: canTap
                    ? () async {
                  final nextStatus = _stages[i];
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Update Status"),
                      content: Text(
                          "Mark order as $nextStatus ?"),
                      actions: [
                        TextButton(
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: const Text("Cancel")),
                        TextButton(
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: const Text("Update")),
                      ],
                    ),
                  );
                  if (ok == true) {
                    _updateStatus(orderId, nextStatus);
                  }
                }
                    : null,
                child: AnimatedOpacity(
                  duration:
                  const Duration(milliseconds: 400),
                  opacity:
                  (isCurrent && _blinkOn) ? 0.5 : 1.0,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: bg,
                      shape: BoxShape.circle,
                      boxShadow: [
                        if (isCurrent)
                          BoxShadow(
                            color: Colors.deepOrange
                                .withOpacity(0.35),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      _statusIcon(_stages[i]),
                      size: 20,
                      color: fg,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      );
    });
  }

  Widget _buildStatusLabels(dynamic order) {
    final String current = order['status'];
    final int currentIndex = _stages.indexOf(current);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_stages.length, (i) {
        final bool active = i <= currentIndex;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: i == 0 ? 0 : 4,
              right: i == _stages.length - 1 ? 0 : 4,
            ),
            child: Text(
              _stages[i]
                  .replaceAll('_', ' ')
                  .toLowerCase()
                  .split(' ')
                  .map((w) => w[0].toUpperCase() + w.substring(1))
                  .join(' '),
              textAlign: i == 0
                  ? TextAlign.left
                  : (i == _stages.length - 1
                  ? TextAlign.right
                  : TextAlign.center),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: active ? Colors.black87 : Colors.grey,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _HeaderPriceAndToggle extends StatefulWidget {
  final String priceText;
  final VoidCallback onTap;

  const _HeaderPriceAndToggle({
    required this.priceText,
    required this.onTap,
  });

  @override
  State<_HeaderPriceAndToggle> createState() =>
      _HeaderPriceAndToggleState();
}

class _HeaderPriceAndToggleState extends State<_HeaderPriceAndToggle>
    with SingleTickerProviderStateMixin {
  bool _flip = false;
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      lowerBound: 0,
      upperBound: 0.5,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _flip = !_flip;
      if (_flip) {
        _ctrl.forward();
      } else {
        _ctrl.reverse();
      }
      widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _toggle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            widget.priceText,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          RotationTransition(
            turns: _ctrl,
            child: const Icon(
              Icons.expand_more,
              size: 22,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
