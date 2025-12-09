import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:barakah_bites_app/constants.dart'; // ✅ for baseUrl

class CouponAdminPage extends StatefulWidget {
  const CouponAdminPage({super.key});

  @override
  State<CouponAdminPage> createState() => _CouponAdminPageState();
}

class _CouponAdminPageState extends State<CouponAdminPage> {
  List<dynamic> _coupons = [];
  bool _isLoading = true;
  final _formKey = GlobalKey<FormState>();

  final _codeController = TextEditingController();
  final _discountPercentController = TextEditingController();
  final _maxDiscountController = TextEditingController();
  bool _active = true;
  bool _firstTimeUserOnly = false;

  @override
  void initState() {
    super.initState();
    _fetchCoupons();
  }

  Future<void> _fetchCoupons() async {
    try {
      final response = await http.get(
        Uri.parse("${AppConstants.baseUrl}/api/coupons"), // ✅ changed
      );
      if (response.statusCode == 200) {
        setState(() {
          _coupons = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching coupons: $e')),
      );
    }
  }

  Future<void> _createCoupon() async {
    if (!_formKey.currentState!.validate()) return;

    final body = jsonEncode({
      "code": _codeController.text.toUpperCase(),
      "discountPercentage": double.parse(_discountPercentController.text),
      "maxDiscountAmount": double.parse(_maxDiscountController.text),
      "active": _active,
      "firstTimeUserOnly": _firstTimeUserOnly,
    });

    try {
      final response = await http.post(
        Uri.parse("${AppConstants.baseUrl}/api/coupons/admin"), // ✅ changed
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        _codeController.clear();
        _discountPercentController.clear();
        _maxDiscountController.clear();
        Navigator.pop(context);
        _fetchCoupons();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Coupon created!')),
        );
      } else {
        throw Exception('Failed to create coupon: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _deleteCoupon(int id) async {
    try {
      await http.delete(
        Uri.parse("${AppConstants.baseUrl}/api/coupons/admin/$id"), // ✅ changed
      );
      _fetchCoupons();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting coupon: $e')),
      );
    }
  }

  void _showAddCouponDialog() {
    setState(() {
      _active = true;
      _firstTimeUserOnly = false;
    });

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Add New Coupon"),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _codeController,
                    decoration: const InputDecoration(
                      labelText: 'Coupon Code (e.g., WELCOME10)',
                    ),
                    textCapitalization: TextCapitalization.characters,
                    validator: (val) =>
                    val!.isEmpty ? 'Enter code' : null,
                  ),
                  TextFormField(
                    controller: _discountPercentController,
                    decoration: const InputDecoration(
                      labelText: 'Discount Percentage (%)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (val) =>
                    val!.isEmpty ? 'Enter percentage' : null,
                  ),
                  TextFormField(
                    controller: _maxDiscountController,
                    decoration: const InputDecoration(
                      labelText: 'Max Discount Amount (₹)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (val) =>
                    val!.isEmpty ? 'Enter max amount' : null,
                  ),
                  SwitchListTile(
                    title: const Text("Is Active"),
                    value: _active,
                    onChanged: (val) =>
                        setState(() => _active = val),
                  ),
                  SwitchListTile(
                    title: const Text("First Time User Only"),
                    value: _firstTimeUserOnly,
                    onChanged: (val) =>
                        setState(() => _firstTimeUserOnly = val),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: _createCoupon,
              child: const Text("Create"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Coupons")),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCouponDialog,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: _coupons.length,
        itemBuilder: (ctx, i) {
          final coupon = _coupons[i];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(
                coupon['code'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                "${coupon['discountPercentage']}% off up to ₹${coupon['maxDiscountAmount']}\n"
                    "${coupon['firstTimeUserOnly'] == true ? 'First Time Users Only' : 'All Users'}",
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle,
                    color: coupon['active'] == true
                        ? Colors.green
                        : Colors.red,
                    size: 12,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () =>
                        _deleteCoupon(coupon['id']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}