// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:barakah_bites_app/main.dart'; // for primaryColor
// import 'package:barakah_bites_app/constants.dart'; // ✅ for baseUrl
// import 'address_page.dart';
// import 'home_page.dart';
// import 'order_data.dart';
//
// class CheckoutPage extends StatefulWidget {
//   final Map<int, int> cart;
//   final Map<int, FoodItem> foodItemsMap;
//
//   const CheckoutPage({
//     super.key,
//     required this.cart,
//     required this.foodItemsMap,
//   });
//
//   @override
//   State<CheckoutPage> createState() => _CheckoutPageState();
// }
//
// class _CheckoutPageState extends State<CheckoutPage> {
//   final _couponController = TextEditingController();
//   String? _appliedCouponCode;
//   double _couponDiscount = 0.0;
//   String _couponMessage = "";
//   bool _isApplying = false;
//   List<dynamic> _availableCoupons = [];
//   bool _isLoadingCoupons = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchActiveCoupons();
//   }
//
//   FoodItem? _getItemById(int id) {
//     return widget.foodItemsMap[id];
//   }
//
//   double _calculateItemTotal() {
//     double total = 0;
//     widget.cart.forEach((itemId, quantity) {
//       final item = _getItemById(itemId);
//       if (item != null) {
//         total += item.price * quantity;
//       }
//     });
//     return total;
//   }
//
//   Future<void> _fetchActiveCoupons() async {
//     try {
//       final response = await http.get(
//         Uri.parse("${AppConstants.baseUrl}/api/coupons/active"), // ✅ changed
//       );
//       if (response.statusCode == 200) {
//         setState(() {
//           _availableCoupons = jsonDecode(response.body);
//           _isLoadingCoupons = false;
//         });
//       } else {
//         setState(() => _isLoadingCoupons = false);
//       }
//     } catch (e) {
//       setState(() => _isLoadingCoupons = false);
//     }
//   }
//
//   Future<void> _applyCoupon({String? code}) async {
//     final couponCode = code ?? _couponController.text.trim();
//     if (couponCode.isEmpty) return;
//
//     if (code != null) {
//       _couponController.text = code;
//     }
//
//     setState(() => _isApplying = true);
//
//     final userEmail = OrderData().userEmail;
//     final amount = _calculateItemTotal();
//
//     try {
//       final response = await http.post(
//         Uri.parse("${AppConstants.baseUrl}/api/coupons/validate"), // ✅ changed
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           "code": couponCode,
//           "userEmail": userEmail,
//           "amount": amount,
//         }),
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         setState(() {
//           _appliedCouponCode = couponCode;
//           _couponDiscount = (data['discount'] as num).toDouble();
//           _couponMessage = "Coupon Applied Successfully!";
//           _isApplying = false;
//         });
//       } else {
//         final error = jsonDecode(response.body);
//         setState(() {
//           _appliedCouponCode = null;
//           _couponDiscount = 0.0;
//           _couponMessage = error['message'] ?? "Invalid Coupon";
//           _isApplying = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isApplying = false;
//         _couponMessage = "Error applying coupon";
//       });
//     }
//   }
//
//   void _removeCoupon() {
//     setState(() {
//       _couponController.clear();
//       _appliedCouponCode = null;
//       _couponDiscount = 0.0;
//       _couponMessage = "";
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final itemTotal = _calculateItemTotal();
//     final deliveryFee = 5.00;
//     final gstAndCharges = itemTotal * 0.01;
//     final grandTotal = itemTotal + deliveryFee + gstAndCharges - _couponDiscount;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Checkout'),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Matthews Kitchen', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const Text('Manikonda'),
//             const Divider(height: 32, thickness: 1),
//
//             _buildItemsTable(),
//
//             const SizedBox(height: 24),
//
//             const Text('Coupons & Offers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _couponController,
//                     decoration: const InputDecoration(
//                       hintText: 'Enter Coupon Code',
//                       border: OutlineInputBorder(),
//                       contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
//                     ),
//                     enabled: _appliedCouponCode == null,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 if (_appliedCouponCode == null)
//                   ElevatedButton(
//                     onPressed: _isApplying ? null : () => _applyCoupon(),
//                     child: _isApplying
//                         ? const SizedBox(
//                       width: 16,
//                       height: 16,
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     )
//                         : const Text("APPLY"),
//                   )
//                 else
//                   TextButton(
//                     onPressed: _removeCoupon,
//                     child: const Text("REMOVE", style: TextStyle(color: Colors.red)),
//                   )
//               ],
//             ),
//             if (_couponMessage.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(top: 8.0),
//                 child: Text(
//                   _couponMessage,
//                   style: TextStyle(
//                     color: _appliedCouponCode != null ? Colors.green : Colors.red,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//
//             const SizedBox(height: 16),
//
//             if (!_isLoadingCoupons && _availableCoupons.isNotEmpty) ...[
//               const Text('Available Coupons', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey)),
//               const SizedBox(height: 8),
//               SizedBox(
//                 height: 120,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: _availableCoupons.length,
//                   itemBuilder: (context, index) {
//                     final coupon = _availableCoupons[index];
//                     return GestureDetector(
//                       onTap: _appliedCouponCode == null ? () => _applyCoupon(code: coupon['code']) : null,
//                       child: Container(
//                         width: 200,
//                         margin: const EdgeInsets.only(right: 12),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.orange.withOpacity(0.5)),
//                           borderRadius: BorderRadius.circular(12),
//                           color: Colors.orange.withOpacity(0.05),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text(coupon['code'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.orange)),
//                             const SizedBox(height: 4),
//                             Text("Get ${coupon['discountPercentage']}% OFF up to ₹${coupon['maxDiscountAmount']}", style: const TextStyle(fontSize: 12)),
//                             if (coupon['firstTimeUserOnly'])
//                               const Text("First Order Only", style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold)),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//
//             const SizedBox(height: 24),
//
//             const Text('Bill Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 12),
//             _buildBillRow('Item Total', itemTotal),
//             _buildBillRow('Delivery Fee', deliveryFee),
//             if (_appliedCouponCode != null)
//               _buildBillRow('Discount ($_appliedCouponCode)', -_couponDiscount, isDiscount: true),
//             _buildBillRow('GST & Other Charges', gstAndCharges),
//             const Divider(height: 24, thickness: 1),
//             _buildTotalRow('To Pay', grandTotal),
//           ],
//         ),
//       ),
//       bottomNavigationBar: _buildPlaceOrderButton(grandTotal, context),
//     );
//   }
//
//   Widget _buildItemsTable() {
//     return DataTable(
//       columnSpacing: 20,
//       horizontalMargin: 0,
//       columns: const [
//         DataColumn(label: Text('ITEM', style: TextStyle(fontWeight: FontWeight.bold))),
//         DataColumn(label: Text('QTY', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
//         DataColumn(label: Text('PRICE', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
//       ],
//       rows: widget.cart.entries.map((entry) {
//         final itemId = entry.key;
//         final quantity = entry.value;
//         final item = _getItemById(itemId);
//
//         if (item == null) return const DataRow(cells: []);
//
//         return DataRow(cells: [
//           DataCell(
//             Row(
//               children: [
//                 _buildVegIcon(item.isVeg),
//                 const SizedBox(width: 8),
//                 Expanded(child: Text(item.name, overflow: TextOverflow.ellipsis)),
//               ],
//             ),
//           ),
//           DataCell(Text(quantity.toString())),
//           DataCell(Text('₹${(item.price * quantity).toStringAsFixed(2)}')),
//         ]);
//       }).toList(),
//     );
//   }
//
//   Widget _buildVegIcon(bool isVeg) {
//     return Container(
//       padding: const EdgeInsets.all(2),
//       decoration: BoxDecoration(
//         border: Border.all(color: isVeg ? Colors.green : Colors.red, width: 1.5),
//       ),
//       child: Icon(
//         Icons.circle,
//         color: isVeg ? Colors.green : Colors.red,
//         size: 12,
//       ),
//     );
//   }
//
//   Widget _buildBillRow(String label, double amount, {bool isDiscount = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: TextStyle(color: isDiscount ? Colors.green : Colors.grey)),
//           Text('₹${amount.toStringAsFixed(2)}', style: TextStyle(color: isDiscount ? Colors.green : Colors.grey)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTotalRow(String label, double amount) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//           Text('₹${amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPlaceOrderButton(double total, BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
//       child: ElevatedButton(
//         onPressed: () {
//           OrderData().setCart(widget.cart);
//           Map<int, Map<String, dynamic>> itemsInfo = {};
//           widget.foodItemsMap.forEach((id, item) {
//             itemsInfo[id] = {
//               "name": item.name,
//               "price": item.price,
//               "isVeg": item.isVeg,
//             };
//           });
//           OrderData().setItemsInfo(itemsInfo);
//           OrderData().setTotals(
//             itemTotal: _calculateItemTotal(),
//             deliveryFee: 5.0,
//             gst: _calculateItemTotal() * 0.01,
//             discount: _couponDiscount,
//             finalAmount: total,
//           );
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const AddressSelectionPage()),
//           );
//           // Navigator.pushAndRemoveUntil(
//           //   context,
//           //   MaterialPageRoute(builder: (_) => const AddressSelectionPage()),
//           //       (route) => false,
//           // );
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: primaryColor,
//           padding: const EdgeInsets.symmetric(vertical: 14),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         ),
//         child: Text(
//           'Place Order | ₹${total.toStringAsFixed(2)}',
//           style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
//         ),
//       ),
//     );
//   }
// }

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:barakah_bites_app/main.dart';
// import 'package:barakah_bites_app/constants.dart';
// import 'address_page.dart';
// import 'home_page.dart';
// import 'order_data.dart';
//
// class CheckoutPage extends StatefulWidget {
//   final Map<int, int> cart;
//   final Map<int, FoodItem> foodItemsMap;
//
//   const CheckoutPage({
//     super.key,
//     required this.cart,
//     required this.foodItemsMap,
//   });
//
//   @override
//   State<CheckoutPage> createState() => _CheckoutPageState();
// }
//
// class _CheckoutPageState extends State<CheckoutPage> {
//   final _couponController = TextEditingController();
//   String? _appliedCouponCode;
//   double _couponDiscount = 0.0;
//   String _couponMessage = "";
//   bool _isApplying = false;
//   List<dynamic> _availableCoupons = [];
//   bool _isLoadingCoupons = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchActiveCoupons();
//   }
//
//   FoodItem? _getItemById(int id) {
//     return widget.foodItemsMap[id];
//   }
//
//   double _calculateItemTotal() {
//     double total = 0;
//     widget.cart.forEach((itemId, quantity) {
//       final item = _getItemById(itemId);
//       if (item != null) {
//         total += item.price * quantity;
//       }
//     });
//     return total;
//   }
//
//   Future<void> _fetchActiveCoupons() async {
//     try {
//       final response = await http.get(
//         Uri.parse("${AppConstants.baseUrl}/api/coupons/active"),
//       );
//       if (response.statusCode == 200) {
//         setState(() {
//           _availableCoupons = jsonDecode(response.body);
//           _isLoadingCoupons = false;
//         });
//       } else {
//         setState(() => _isLoadingCoupons = false);
//       }
//     } catch (e) {
//       setState(() => _isLoadingCoupons = false);
//     }
//   }
//
//   Future<void> _applyCoupon({String? code}) async {
//     final couponCode = code ?? _couponController.text.trim();
//     if (couponCode.isEmpty) return;
//
//     if (code != null) _couponController.text = code;
//
//     setState(() => _isApplying = true);
//
//     final userEmail = OrderData().userEmail;
//     final amount = _calculateItemTotal();
//
//     try {
//       final response = await http.post(
//         Uri.parse("${AppConstants.baseUrl}/api/coupons/validate"),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           "code": couponCode,
//           "userEmail": userEmail,
//           "amount": amount,
//         }),
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         setState(() {
//           _appliedCouponCode = couponCode;
//           _couponDiscount = (data['discount'] as num).toDouble();
//           _couponMessage = "Coupon Applied Successfully!";
//           _isApplying = false;
//         });
//       } else {
//         final error = jsonDecode(response.body);
//         setState(() {
//           _appliedCouponCode = null;
//           _couponDiscount = 0.0;
//           _couponMessage = error['message'] ?? "Invalid Coupon";
//           _isApplying = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isApplying = false;
//         _couponMessage = "Error applying coupon";
//       });
//     }
//   }
//
//   void _removeCoupon() {
//     setState(() {
//       _couponController.clear();
//       _appliedCouponCode = null;
//       _couponDiscount = 0.0;
//       _couponMessage = "";
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final itemTotal = _calculateItemTotal();
//     final deliveryFee = AppConstants.deliveryFee;
//     final gstAndCharges = itemTotal * AppConstants.gstPercentage;
//     final grandTotal = itemTotal + deliveryFee + gstAndCharges - _couponDiscount;
//
//     return Scaffold(
//       appBar: AppBar(title: const Text('Checkout')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Matthews Kitchen', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const Text('Manikonda'),
//             const Divider(height: 32, thickness: 1),
//
//             _buildItemsTable(),
//             const SizedBox(height: 24),
//
//             const Text('Coupons & Offers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _couponController,
//                     decoration: const InputDecoration(
//                       hintText: 'Enter Coupon Code',
//                       border: OutlineInputBorder(),
//                       contentPadding: EdgeInsets.symmetric(horizontal: 12),
//                     ),
//                     enabled: _appliedCouponCode == null,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 if (_appliedCouponCode == null)
//                   ElevatedButton(
//                     onPressed: _isApplying ? null : () => _applyCoupon(),
//                     child: _isApplying
//                         ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
//                         : const Text("APPLY"),
//                   )
//                 else
//                   TextButton(onPressed: _removeCoupon, child: const Text("REMOVE", style: TextStyle(color: Colors.red))),
//               ],
//             ),
//
//             if (_couponMessage.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(top: 8.0),
//                 child: Text(
//                   _couponMessage,
//                   style: TextStyle(
//                     color: _appliedCouponCode != null ? Colors.green : Colors.red,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//
//             const SizedBox(height: 16),
//
//             if (!_isLoadingCoupons && _availableCoupons.isNotEmpty)
//               SizedBox(
//                 height: 120,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: _availableCoupons.length,
//                   itemBuilder: (context, index) {
//                     final coupon = _availableCoupons[index];
//                     return GestureDetector(
//                       onTap: _appliedCouponCode == null ? () => _applyCoupon(code: coupon['code']) : null,
//                       child: Container(
//                         width: 200,
//                         margin: const EdgeInsets.only(right: 12),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.orange.withOpacity(0.5)),
//                           borderRadius: BorderRadius.circular(12),
//                           color: Colors.orange.withOpacity(0.05),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text(coupon['code'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.orange)),
//                             const SizedBox(height: 4),
//                             Text("Get ${coupon['discountPercentage']}% OFF up to ₹${coupon['maxDiscountAmount']}", style: const TextStyle(fontSize: 12)),
//                             if (coupon['firstTimeUserOnly'])
//                               const Text("First Order Only", style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold)),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//
//             const SizedBox(height: 24),
//             const Text('Bill Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 12),
//
//             _buildBillRow('Item Total', itemTotal),
//             _buildBillRow('Delivery Fee', deliveryFee),
//             if (_appliedCouponCode != null)
//               _buildBillRow('Discount ($_appliedCouponCode)', -_couponDiscount, isDiscount: true),
//             _buildBillRow('GST & Other Charges', gstAndCharges),
//
//             const Divider(height: 24, thickness: 1),
//             _buildTotalRow('To Pay', grandTotal),
//           ],
//         ),
//       ),
//       bottomNavigationBar: _buildPlaceOrderButton(grandTotal, context),
//     );
//   }
//
//   Widget _buildItemsTable() {
//     return DataTable(
//       columnSpacing: 20,
//       horizontalMargin: 0,
//       columns: const [
//         DataColumn(label: Text('ITEM', style: TextStyle(fontWeight: FontWeight.bold))),
//         DataColumn(label: Text('QTY', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
//         DataColumn(label: Text('PRICE', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
//       ],
//       rows: widget.cart.entries.map((e) {
//         final itemId = e.key;
//         final quantity = e.value;
//         final item = _getItemById(itemId);
//
//         if (item == null) return const DataRow(cells: []);
//
//         return DataRow(cells: [
//           DataCell(Row(children: [
//             _buildVegIcon(item.isVeg),
//             const SizedBox(width: 8),
//             Expanded(child: Text(item.name, overflow: TextOverflow.ellipsis)),
//           ])),
//           DataCell(Text(quantity.toString())),
//           DataCell(Text('₹${(item.price * quantity).toStringAsFixed(2)}')),
//         ]);
//       }).toList(),
//     );
//   }
//
//   Widget _buildVegIcon(bool isVeg) {
//     return Container(
//       padding: const EdgeInsets.all(2),
//       decoration: BoxDecoration(border: Border.all(color: isVeg ? Colors.green : Colors.red, width: 1.5)),
//       child: Icon(Icons.circle, color: isVeg ? Colors.green : Colors.red, size: 12),
//     );
//   }
//
//   Widget _buildBillRow(String label, double amount, {bool isDiscount = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: TextStyle(color: isDiscount ? Colors.green : Colors.grey)),
//           Text('₹${amount.toStringAsFixed(2)}', style: TextStyle(color: isDiscount ? Colors.green : Colors.grey)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTotalRow(String label, double amount) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//           Text('₹${amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPlaceOrderButton(double total, BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
//       child: ElevatedButton(
//         onPressed: () {
//           OrderData().setCart(widget.cart);
//           Map<int, Map<String, dynamic>> itemsInfo = {};
//           widget.foodItemsMap.forEach((id, item) {
//             itemsInfo[id] = {
//               "name": item.name,
//               "price": item.price,
//               "isVeg": item.isVeg,
//             };
//           });
//           OrderData().setItemsInfo(itemsInfo);
//
//           OrderData().setTotals(
//             itemTotal: _calculateItemTotal(),
//             deliveryFee: AppConstants.deliveryFee,
//             gst: _calculateItemTotal() * AppConstants.gstPercentage,
//             discount: _couponDiscount,
//             finalAmount: total,
//           );
//
//           Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressSelectionPage()));
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: primaryColor,
//           padding: const EdgeInsets.symmetric(vertical: 14),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         ),
//         child: Text('Place Order | ₹${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
//       ),
//     );
//   }
// }




import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:barakah_bites_app/main.dart';
import 'package:barakah_bites_app/constants.dart';

import 'address_page.dart';
import 'order_data.dart';
import 'home_page.dart'; // ✅ REQUIRED ONLY for FoodItem type (NO NAVIGATION)

class CheckoutPage extends StatefulWidget {
  final Map<int, int> cart;
  final Map<int, FoodItem> foodItemsMap;

  const CheckoutPage({
    super.key,
    required this.cart,
    required this.foodItemsMap,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _couponController = TextEditingController();
  String? _appliedCouponCode;
  double _couponDiscount = 0.0;
  String _couponMessage = "";
  bool _isApplying = false;

  List<dynamic> _availableCoupons = [];
  bool _isLoadingCoupons = true;

  @override
  void initState() {
    super.initState();
    _fetchActiveCoupons();
  }

  // Fetch active coupons
  Future<void> _fetchActiveCoupons() async {
    try {
      final response = await http.get(
        Uri.parse("${AppConstants.baseUrl}/api/coupons/active"),
      );

      if (response.statusCode == 200) {
        setState(() {
          _availableCoupons = jsonDecode(response.body);
          _isLoadingCoupons = false;
        });
      } else {
        setState(() => _isLoadingCoupons = false);
      }
    } catch (e) {
      setState(() => _isLoadingCoupons = false);
    }
  }

  FoodItem? _getItemById(int id) => widget.foodItemsMap[id];

  double _calculateItemTotal() {
    double total = 0;

    widget.cart.forEach((itemId, qty) {
      final item = _getItemById(itemId);
      if (item != null) {
        total += item.price * qty;
      }
    });

    return total;
  }

  // Apply coupon
  Future<void> _applyCoupon({String? code}) async {
    String couponCode = code ?? _couponController.text.trim();
    if (couponCode.isEmpty) return;

    if (code != null) _couponController.text = code;

    setState(() => _isApplying = true);

    final email = OrderData().userEmail;
    final amount = _calculateItemTotal();

    try {
      final response = await http.post(
        Uri.parse("${AppConstants.baseUrl}/api/coupons/validate"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "code": couponCode,
          "userEmail": email,
          "amount": amount,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          _appliedCouponCode = couponCode;
          _couponDiscount = (data['discount'] as num).toDouble();
          _couponMessage = "Coupon Applied Successfully!";
          _isApplying = false;
        });
      } else {
        setState(() {
          _appliedCouponCode = null;
          _couponDiscount = 0.0;
          _couponMessage = data['message'] ?? "Invalid coupon";
          _isApplying = false;
        });
      }
    } catch (e) {
      setState(() {
        _couponMessage = "Error applying coupon";
        _isApplying = false;
      });
    }
  }

  void _removeCoupon() {
    setState(() {
      _couponController.clear();
      _appliedCouponCode = null;
      _couponDiscount = 0.0;
      _couponMessage = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    final itemTotal = _calculateItemTotal();
    final deliveryFee = AppConstants.deliveryFee;
    final gst = itemTotal * AppConstants.gstPercentage;
    final totalPay = itemTotal + deliveryFee + gst - _couponDiscount;

    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Matthews Kitchen",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text("Manikonda"),
            const Divider(height: 30),

            _buildItemsTable(),
            const SizedBox(height: 20),

            _buildCouponsSection(),
            const SizedBox(height: 30),

            _buildBillDetails(itemTotal, deliveryFee, gst),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: _buildPlaceOrderButton(totalPay),
    );
  }

  // ────────────────────────────────────────────
  // ITEMS TABLE
  // ────────────────────────────────────────────
  Widget _buildItemsTable() {
    return DataTable(
      columnSpacing: 15,
      columns: const [
        DataColumn(label: Text('ITEM', style: TextStyle(fontWeight: FontWeight.bold))),
        DataColumn(label: Text('QTY', style: TextStyle(fontWeight: FontWeight.bold))),
        DataColumn(label: Text('PRICE', style: TextStyle(fontWeight: FontWeight.bold))),
      ],
      rows: widget.cart.entries.map((e) {
        final item = _getItemById(e.key);
        if (item == null) return const DataRow(cells: []);

        return DataRow(
          cells: [
            DataCell(Row(
              children: [
                _vegIcon(item.isVeg),
                const SizedBox(width: 6),
                Expanded(child: Text(item.name)),
              ],
            )),
            DataCell(Text(e.value.toString())),
            DataCell(Text("₹${(item.price * e.value).toStringAsFixed(2)}")),
          ],
        );
      }).toList(),
    );
  }

  Widget _vegIcon(bool isVeg) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        border: Border.all(color: isVeg ? Colors.green : Colors.red),
      ),
      child: Icon(Icons.circle, color: isVeg ? Colors.green : Colors.red, size: 12),
    );
  }

  // ────────────────────────────────────────────
  // COUPON SECTION
  // ────────────────────────────────────────────
  Widget _buildCouponsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Coupons & Offers",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _couponController,
                enabled: _appliedCouponCode == null,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Enter Coupon Code",
                ),
              ),
            ),
            const SizedBox(width: 10),
            _appliedCouponCode == null
                ? ElevatedButton(
              onPressed: _isApplying ? null : _applyCoupon,
              child: _isApplying
                  ? const SizedBox(
                height: 18, width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text("APPLY"),
            )
                : TextButton(
              onPressed: _removeCoupon,
              child: const Text("REMOVE", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),

        if (_couponMessage.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _couponMessage,
              style: TextStyle(
                color: _appliedCouponCode != null ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

        const SizedBox(height: 10),

        if (_availableCoupons.isNotEmpty)
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _availableCoupons.length,
              itemBuilder: (context, index) {
                final coupon = _availableCoupons[index];
                return GestureDetector(
                  onTap: _appliedCouponCode == null
                      ? () => _applyCoupon(code: coupon['code'])
                      : null,
                  child: Container(
                    width: 180,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.orange),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.orange.withOpacity(0.05),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(coupon['code'],
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange)),
                        const SizedBox(height: 5),
                        Text(
                            "Get ${coupon['discountPercentage']}% OFF up to ₹${coupon['maxDiscountAmount']}",
                            style: const TextStyle(fontSize: 12)),
                        if (coupon['firstTimeUserOnly'])
                          const Text("First Order Only",
                              style:
                              TextStyle(fontSize: 10, color: Colors.red)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // ────────────────────────────────────────────
  // BILL DETAILS
  // ────────────────────────────────────────────
  Widget _buildBillDetails(double itemTotal, double delivery, double gst) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Bill Details",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),

        _billRow("Item Total", itemTotal),
        _billRow("Delivery Fee", delivery),
        if (_appliedCouponCode != null)
          _billRow("Discount ($_appliedCouponCode)", -_couponDiscount,
              isDiscount: true),
        _billRow("GST & Charges", gst),
      ],
    );
  }

  Widget _billRow(String label, double amount, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: isDiscount ? Colors.green : Colors.grey[700])),
          Text("₹${amount.toStringAsFixed(2)}",
              style: TextStyle(
                  color: isDiscount ? Colors.green : Colors.grey[700])),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────
  // PLACE ORDER BUTTON
  // ────────────────────────────────────────────
  Widget _buildPlaceOrderButton(double total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: ElevatedButton(
        onPressed: () {
          OrderData().setCart(widget.cart);

          // Store food item info
          final itemInfo = <int, Map<String, dynamic>>{};
          widget.foodItemsMap.forEach((id, item) {
            itemInfo[id] = {
              "name": item.name,
              "price": item.price,
              "isVeg": item.isVeg,
            };
          });
          OrderData().setItemsInfo(itemInfo);

          OrderData().setTotals(
            itemTotal: _calculateItemTotal(),
            deliveryFee: AppConstants.deliveryFee,
            gst: _calculateItemTotal() * AppConstants.gstPercentage,
            discount: _couponDiscount,
            finalAmount: total,
          );

          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddressSelectionPage()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          "Place Order | ₹${total.toStringAsFixed(2)}",
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}
