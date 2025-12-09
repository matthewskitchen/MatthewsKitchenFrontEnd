// // // // import 'dart:convert';
// // // //
// // // // import 'package:flutter/cupertino.dart';
// // // // import 'package:flutter/material.dart';
// // // // import 'package:http/http.dart' as http;
// // // //
// // // // import 'package:barakah_bites_app/main.dart'; // for primaryColor
// // // // import 'package:barakah_bites_app/constants.dart'; // ✅ for baseUrl
// // // //
// // // // import 'order_data.dart';
// // // // import 'order_success_page.dart'; // Import the new success page
// // // //
// // // // class AddressSelectionPage extends StatefulWidget {
// // // //   const AddressSelectionPage({super.key});
// // // //
// // // //   @override
// // // //   State<AddressSelectionPage> createState() => _AddressSelectionPageState();
// // // // }
// // // //
// // // // class _AddressSelectionPageState extends State<AddressSelectionPage> {
// // // //   // Picker Data
// // // //   final List<String> blocks = ['A', 'B', 'C', 'D'];
// // // //   final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
// // // //   final List<int> flats = [1, 2, 3, 4, 5];
// // // //
// // // //   // Selected Values
// // // //   int selectedBlock = 0;
// // // //   int selectedFloor = 0;
// // // //   int selectedFlat = 0;
// // // //
// // // //   // OPTIONAL NAME FIELD
// // // //   final TextEditingController nameController = TextEditingController();
// // // //
// // // //   // Payment selection
// // // //   String selectedPayment = "COD"; // Default Cash on Delivery
// // // //
// // // //   Future<void> placeOrderAPI() async {
// // // //     // ✅ Use ngrok / base URL constant
// // // //     final Uri url = Uri.parse("${AppConstants.baseUrl}/api/orders/place");
// // // //
// // // //     final body = jsonEncode(OrderData().toJson());
// // // //     print("📤 Sending Order to Backend: $body");
// // // //
// // // //     try {
// // // //       final response = await http.post(
// // // //         url,
// // // //         headers: {"Content-Type": "application/json"},
// // // //         body: body,
// // // //       );
// // // //
// // // //       if (response.statusCode == 200) {
// // // //         print("✅ Order Placed Successfully: ${response.body}");
// // // //         Navigator.pushAndRemoveUntil(
// // // //           context,
// // // //           MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
// // // //               (route) => false,
// // // //         );
// // // //       } else {
// // // //         print("❌ Failed: ${response.statusCode} - ${response.body}");
// // // //         ScaffoldMessenger.of(context).showSnackBar(
// // // //           SnackBar(content: Text("Order Failed: ${response.body}")),
// // // //         );
// // // //       }
// // // //     } catch (e) {
// // // //       print("⚠ Error while placing order: $e");
// // // //       ScaffoldMessenger.of(context).showSnackBar(
// // // //         SnackBar(content: Text("Error: $e")),
// // // //       );
// // // //     }
// // // //   }
// // // //
// // // //   @override
// // // //   void dispose() {
// // // //     nameController.dispose();
// // // //     super.dispose();
// // // //   }
// // // //
// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     String formattedAddress =
// // // //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';
// // // //
// // // //     return Scaffold(
// // // //       appBar: AppBar(
// // // //         title: const Text("Select Address & Payment"),
// // // //       ),
// // // //       body: Padding(
// // // //         padding: const EdgeInsets.all(16.0),
// // // //         child: Column(
// // // //           children: [
// // // //             const Text(
// // // //               'Select Your Address',
// // // //               style: TextStyle(fontSize: 22, fontWeight: FontWeight.normal),
// // // //             ),
// // // //             const SizedBox(height: 20),
// // // //
// // // //             // PICKER ROW
// // // //             Row(
// // // //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// // // //               children: [
// // // //                 _buildPicker("Block", blocks, (index) {
// // // //                   setState(() => selectedBlock = index);
// // // //                 }, selectedBlock),
// // // //                 _buildPicker("Floor", floors, (index) {
// // // //                   setState(() => selectedFloor = index);
// // // //                 }, selectedFloor),
// // // //                 _buildPicker("Flat", flats, (index) {
// // // //                   setState(() => selectedFlat = index);
// // // //                 }, selectedFlat),
// // // //               ],
// // // //             ),
// // // //
// // // //             const SizedBox(height: 25),
// // // //             Container(
// // // //               padding: const EdgeInsets.all(12),
// // // //               decoration: BoxDecoration(
// // // //                 color: Colors.orange.shade50,
// // // //                 borderRadius: BorderRadius.circular(10),
// // // //                 border: Border.all(color: Colors.orange, width: 1),
// // // //               ),
// // // //               child: Row(
// // // //                 mainAxisAlignment: MainAxisAlignment.center,
// // // //                 children: [
// // // //                   const Icon(Icons.location_on, color: Colors.orange),
// // // //                   const SizedBox(width: 8),
// // // //                   Text(
// // // //                     "Deliver to: $formattedAddress",
// // // //                     style: const TextStyle(
// // // //                       fontSize: 18,
// // // //                       fontWeight: FontWeight.bold,
// // // //                       color: Colors.orange,
// // // //                     ),
// // // //                   ),
// // // //                 ],
// // // //               ),
// // // //             ),
// // // //
// // // //             const SizedBox(height: 30),
// // // //
// // // //             // ⭐ OPTIONAL NAME FIELD
// // // //             TextField(
// // // //               controller: nameController,
// // // //               decoration: InputDecoration(
// // // //                 labelText: "Name (Optional)",
// // // //                 filled: true,
// // // //                 fillColor: Colors.white,
// // // //                 border: OutlineInputBorder(
// // // //                   borderRadius: BorderRadius.circular(10),
// // // //                 ),
// // // //                 focusedBorder: OutlineInputBorder(
// // // //                   borderRadius: BorderRadius.circular(10),
// // // //                   borderSide: BorderSide(color: primaryColor, width: 2),
// // // //                 ),
// // // //               ),
// // // //             ),
// // // //
// // // //             const Spacer(),
// // // //
// // // //             // PAYMENT SECTION
// // // //             const Text(
// // // //               'Payment Mode',
// // // //               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
// // // //             ),
// // // //             const SizedBox(height: 10),
// // // //
// // // //             // Cash on Delivery
// // // //             _buildPaymentTile(
// // // //               title: "Cash On Delivery",
// // // //               subtitle: "Pay at your doorstep",
// // // //               icon: Icons.money,
// // // //               value: "COD",
// // // //               isDefault: true,
// // // //             ),
// // // //
// // // //             // UPI Payment
// // // //             _buildPaymentTile(
// // // //               title: "UPI Payment",
// // // //               subtitle: "Pay securely using any UPI app",
// // // //               icon: Icons.account_balance_wallet_outlined,
// // // //               value: "UPI",
// // // //               upiLogo:
// // // //               "https://upload.wikimedia.org/wikipedia/commons/thumb/e/e1/UPI-Logo-vector.svg/512px-UPI-Logo-vector.svg.png",
// // // //             ),
// // // //
// // // //             const Spacer(),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //
// // // //       // Order Now Button
// // // //       bottomNavigationBar: Padding(
// // // //         padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
// // // //         child: ElevatedButton(
// // // //           style: ElevatedButton.styleFrom(
// // // //             backgroundColor: primaryColor,
// // // //             padding: const EdgeInsets.symmetric(vertical: 14),
// // // //             shape: RoundedRectangleBorder(
// // // //               borderRadius: BorderRadius.circular(12),
// // // //             ),
// // // //           ),
// // // //           onPressed: () async {
// // // //             String formattedAddress =
// // // //                 '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';
// // // //
// // // //             // Save name only if entered
// // // //             if (nameController.text.trim().isNotEmpty) {
// // // //               OrderData().setName(nameController.text.trim());
// // // //             }
// // // //
// // // //             OrderData().setAddress(formattedAddress);
// // // //             OrderData().setPaymentMode(selectedPayment);
// // // //
// // // //             await placeOrderAPI();
// // // //
// // // //             // (You could remove this next navigation if you want only placeOrderAPI to handle it)
// // // //             Navigator.pushAndRemoveUntil(
// // // //               context,
// // // //               MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
// // // //                   (route) => false,
// // // //             );
// // // //           },
// // // //           child: const Text(
// // // //             "Order Now",
// // // //             style: TextStyle(
// // // //               fontSize: 18,
// // // //               fontWeight: FontWeight.bold,
// // // //               color: Colors.white,
// // // //             ),
// // // //           ),
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // //
// // // //   // 🌀 Cupertino Picker
// // // //   Widget _buildPicker(
// // // //       String label,
// // // //       List options,
// // // //       ValueChanged<int> onSelected,
// // // //       int selectedIndex,
// // // //       ) {
// // // //     return Column(
// // // //       children: [
// // // //         Text(
// // // //           label.toUpperCase(),
// // // //           style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
// // // //         ),
// // // //         const SizedBox(height: 8),
// // // //         Container(
// // // //           height: 160,
// // // //           width: 90,
// // // //           decoration: BoxDecoration(
// // // //             color: Colors.white,
// // // //             borderRadius: BorderRadius.circular(12),
// // // //             boxShadow: [
// // // //               BoxShadow(
// // // //                 color: Colors.black12,
// // // //                 blurRadius: 6,
// // // //                 offset: const Offset(0, 3),
// // // //               ),
// // // //             ],
// // // //           ),
// // // //           child: CupertinoPicker.builder(
// // // //             itemExtent: 40,
// // // //             scrollController:
// // // //             FixedExtentScrollController(initialItem: selectedIndex),
// // // //             onSelectedItemChanged: onSelected,
// // // //             childCount: options.length,
// // // //             itemBuilder: (context, index) {
// // // //               bool isSelected = index == selectedIndex;
// // // //               return Center(
// // // //                 child: AnimatedDefaultTextStyle(
// // // //                   duration: const Duration(milliseconds: 200),
// // // //                   style: TextStyle(
// // // //                     fontSize: isSelected ? 22 : 20,
// // // //                     fontWeight:
// // // //                     isSelected ? FontWeight.bold : FontWeight.normal,
// // // //                     color: isSelected
// // // //                         ? Colors.black
// // // //                         : Colors.black.withOpacity(0.3),
// // // //                   ),
// // // //                   child: Text(options[index].toString()),
// // // //                 ),
// // // //               );
// // // //             },
// // // //           ),
// // // //         ),
// // // //       ],
// // // //     );
// // // //   }
// // // //
// // // //   // 💳 Payment Option Tile
// // // //   Widget _buildPaymentTile({
// // // //     required String title,
// // // //     required String subtitle,
// // // //     required IconData icon,
// // // //     required String value,
// // // //     bool isDefault = false,
// // // //     String? upiLogo,
// // // //   }) {
// // // //     bool isSelected = selectedPayment == value;
// // // //     return GestureDetector(
// // // //       onTap: () => setState(() => selectedPayment = value),
// // // //       child: AnimatedContainer(
// // // //         duration: const Duration(milliseconds: 250),
// // // //         margin: const EdgeInsets.symmetric(vertical: 6),
// // // //         padding: const EdgeInsets.all(10),
// // // //         decoration: BoxDecoration(
// // // //           color: isSelected ? Colors.green.shade50 : Colors.white,
// // // //           border: Border.all(
// // // //             color: isSelected ? Colors.green : Colors.grey.shade300,
// // // //             width: 1.5,
// // // //           ),
// // // //           borderRadius: BorderRadius.circular(10),
// // // //           boxShadow: [
// // // //             BoxShadow(
// // // //               color: Colors.black12,
// // // //               blurRadius: 6,
// // // //               offset: const Offset(0, 3),
// // // //             ),
// // // //           ],
// // // //         ),
// // // //         child: ListTile(
// // // //           leading: upiLogo == null
// // // //               ? Icon(
// // // //             icon,
// // // //             color: isSelected ? Colors.green : Colors.grey,
// // // //             size: 40,
// // // //           )
// // // //               : Image.network(upiLogo, height: 32),
// // // //           title: Row(
// // // //             children: [
// // // //               Text(
// // // //                 title,
// // // //                 style: TextStyle(
// // // //                   fontWeight: FontWeight.bold,
// // // //                   color:
// // // //                   isSelected ? Colors.green.shade800 : Colors.black87,
// // // //                 ),
// // // //               ),
// // // //               if (isDefault)
// // // //                 Padding(
// // // //                   padding: const EdgeInsets.only(left: 6),
// // // //                   child: Container(
// // // //                     padding: const EdgeInsets.symmetric(
// // // //                       horizontal: 6,
// // // //                       vertical: 2,
// // // //                     ),
// // // //                     decoration: BoxDecoration(
// // // //                       color: Colors.orange.shade100,
// // // //                       borderRadius: BorderRadius.circular(4),
// // // //                     ),
// // // //                     child: const Text(
// // // //                       "Default",
// // // //                       style: TextStyle(
// // // //                         fontSize: 10,
// // // //                         color: Colors.orange,
// // // //                       ),
// // // //                     ),
// // // //                   ),
// // // //                 ),
// // // //             ],
// // // //           ),
// // // //           subtitle: Text(
// // // //             subtitle,
// // // //             style: TextStyle(
// // // //               color: isSelected ? Colors.green.shade700 : Colors.grey,
// // // //               fontSize: 13,
// // // //             ),
// // // //           ),
// // // //           trailing: Icon(
// // // //             isSelected ? Icons.check_circle : Icons.radio_button_off,
// // // //             color: isSelected ? Colors.green : Colors.grey,
// // // //           ),
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }
// // //
// // //
// // // import 'package:flutter/cupertino.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:http/http.dart' as http;
// // // import 'package:url_launcher/url_launcher.dart';
// // // import 'package:barakah_bites_app/main.dart';
// // // import 'order_data.dart';
// // // import 'dart:convert';
// // // import 'order_success_page.dart';
// // // import 'package:barakah_bites_app/constants.dart'; // 👈 AppConstants imported
// // //
// // // const String apiBase = AppConstants.baseUrl; // 👈 using ngrok URL globally
// // //
// // // class AddressSelectionPage extends StatefulWidget {
// // //   const AddressSelectionPage({super.key});
// // //
// // //   @override
// // //   State<AddressSelectionPage> createState() => _AddressSelectionPageState();
// // // }
// // //
// // // class _AddressSelectionPageState extends State<AddressSelectionPage> {
// // //   final List<String> blocks = ['A', 'B', 'C', 'D'];
// // //   final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
// // //   final List<int> flats = [1, 2, 3, 4, 5];
// // //
// // //   int selectedBlock = 0;
// // //   int selectedFloor = 0;
// // //   int selectedFlat = 0;
// // //
// // //   final TextEditingController nameController = TextEditingController();
// // //   String selectedPayment = "COD";
// // //
// // //   Future<void> startUpiPayment() async {
// // //     final double amount = OrderData().finalAmount;
// // //
// // //     if (amount <= 0) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         const SnackBar(content: Text("Invalid amount")),
// // //       );
// // //       return;
// // //     }
// // //
// // //     const String upiId = "6302573316@ybl";
// // //     const String payeeName = "Mathews Kitchen";
// // //     const String note = "Food Order Payment";
// // //
// // //     final Uri upiUri = Uri(
// // //       scheme: 'upi',
// // //       host: 'pay',
// // //       queryParameters: {
// // //         'pa': upiId,
// // //         'pn': payeeName,
// // //         'tn': note,
// // //         'am': amount.toStringAsFixed(2),
// // //         'cu': 'INR',
// // //       },
// // //     );
// // //
// // //     if (await canLaunchUrl(upiUri)) {
// // //       await launchUrl(upiUri, mode: LaunchMode.externalApplication);
// // //
// // //       final bool? confirmed = await showDialog<bool>(
// // //         context: context,
// // //         builder: (_) => AlertDialog(
// // //           title: const Text("Confirm Payment"),
// // //           content: const Text("Did your UPI payment complete successfully?"),
// // //           actions: [
// // //             TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("No")),
// // //             ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Yes, I Paid")),
// // //           ],
// // //         ),
// // //       );
// // //
// // //       if (confirmed == true) {
// // //         OrderData().setPaymentMode("UPI");
// // //         await placeOrderAPI();
// // //       } else {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           const SnackBar(content: Text("Payment not confirmed.")),
// // //         );
// // //       }
// // //     } else {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         const SnackBar(content: Text("No UPI app found.")),
// // //       );
// // //     }
// // //   }
// // //
// // //   Future<void> handleOrderPlacement() async {
// // //     String formattedAddress =
// // //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, "0")}';
// // //
// // //     if (nameController.text.trim().isNotEmpty) {
// // //       OrderData().setName(nameController.text.trim());
// // //     }
// // //
// // //     OrderData().setAddress(formattedAddress);
// // //     OrderData().setPaymentMode(selectedPayment);
// // //
// // //     if (selectedPayment == "UPI") {
// // //       await startUpiPayment();
// // //     } else {
// // //       await placeOrderAPI();
// // //     }
// // //   }
// // //
// // //   Future<void> placeOrderAPI() async {
// // //     final url = Uri.parse("$apiBase/api/orders/place");
// // //     final body = jsonEncode(OrderData().toJson());
// // //
// // //     print("📤 Sending Order: $body");
// // //
// // //     try {
// // //       final response = await http.post(
// // //         url,
// // //         headers: {"Content-Type": "application/json"},
// // //         body: body,
// // //       );
// // //
// // //       print("📥 RESPONSE: ${response.statusCode} - ${response.body}");
// // //
// // //       if (response.statusCode == 200) {
// // //         if (!mounted) return;
// // //         Navigator.pushAndRemoveUntil(
// // //           context,
// // //           MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
// // //               (_) => false,
// // //         );
// // //       } else {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text("Order Failed: ${response.body}")),
// // //         );
// // //       }
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("Error: $e")),
// // //       );
// // //     }
// // //   }
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     String formattedAddress =
// // //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, "0")}';
// // //
// // //     return Scaffold(
// // //       appBar: AppBar(title: const Text("Select Address & Payment")),
// // //       body: Padding(
// // //         padding: const EdgeInsets.all(16.0),
// // //         child: Column(
// // //           children: [
// // //             const Text("Select Your Address", style: TextStyle(fontSize: 22)),
// // //             const SizedBox(height: 20),
// // //
// // //             Row(
// // //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// // //               children: [
// // //                 _buildPicker("Block", blocks, (i) => setState(() => selectedBlock = i), selectedBlock),
// // //                 _buildPicker("Floor", floors, (i) => setState(() => selectedFloor = i), selectedFloor),
// // //                 _buildPicker("Flat", flats, (i) => setState(() => selectedFlat = i), selectedFlat),
// // //               ],
// // //             ),
// // //
// // //             const SizedBox(height: 25),
// // //
// // //             TextField(
// // //               controller: nameController,
// // //               decoration: InputDecoration(
// // //                 labelText: "Name (Optional)",
// // //                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
// // //               ),
// // //             ),
// // //
// // //             const Spacer(),
// // //             const Text("Payment Mode", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
// // //             const SizedBox(height: 10),
// // //
// // //             _buildPaymentTile(title: "Cash On Delivery", subtitle: "Pay at your doorstep", icon: Icons.money, value: "COD", isDefault: true),
// // //             _buildPaymentTile(title: "UPI / Cards / NetBanking", subtitle: "Pay via UPI apps", icon: Icons.account_balance_wallet_outlined, value: "UPI"),
// // //
// // //             const Spacer(),
// // //           ],
// // //         ),
// // //       ),
// // //
// // //       bottomNavigationBar: Padding(
// // //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
// // //         child: ElevatedButton(
// // //           style: ElevatedButton.styleFrom(backgroundColor: primaryColor, padding: const EdgeInsets.symmetric(vertical: 14)),
// // //           onPressed: handleOrderPlacement,
// // //           child: const Text("Place Order", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildPicker(String label, List items, ValueChanged<int> onSelect, int selectedIdx) {
// // //     return Column(
// // //       children: [
// // //         Text(label.toUpperCase()),
// // //         const SizedBox(height: 8),
// // //         Container(
// // //           height: 150,
// // //           width: 90,
// // //           child: CupertinoPicker.builder(
// // //             itemExtent: 35,
// // //             scrollController: FixedExtentScrollController(initialItem: selectedIdx),
// // //             onSelectedItemChanged: onSelect,
// // //             childCount: items.length,
// // //             itemBuilder: (_, i) => Center(child: Text(items[i].toString())),
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }
// // //
// // //   Widget _buildPaymentTile({required String title, required String subtitle, required IconData icon, required String value, bool isDefault = false}) {
// // //     bool isSelected = selectedPayment == value;
// // //     return GestureDetector(
// // //       onTap: () => setState(() => selectedPayment = value),
// // //       child: AnimatedContainer(
// // //         duration: const Duration(milliseconds: 300),
// // //         padding: const EdgeInsets.all(10),
// // //         margin: const EdgeInsets.symmetric(vertical: 6),
// // //         decoration: BoxDecoration(
// // //           color: isSelected ? Colors.green.shade50 : Colors.white,
// // //           border: Border.all(color: isSelected ? Colors.green : Colors.grey.shade300, width: 1.5),
// // //           borderRadius: BorderRadius.circular(10),
// // //         ),
// // //         child: ListTile(
// // //           leading: Icon(icon, color: isSelected ? Colors.green : Colors.grey, size: 40),
// // //           title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.green.shade800 : Colors.black)),
// // //           subtitle: Text(subtitle),
// // //           trailing: Icon(isSelected ? Icons.check_circle : Icons.radio_button_off, color: isSelected ? Colors.green : Colors.grey),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// // //
// //
// //
// // // import 'package:flutter/cupertino.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:http/http.dart' as http;
// // // import 'package:url_launcher/url_launcher.dart';
// // // import 'package:barakah_bites_app/main.dart';
// // // import 'order_data.dart';
// // // import 'dart:convert';
// // // import 'order_success_page.dart';
// // // import 'package:barakah_bites_app/constants.dart';
// // //
// // // const String apiBase = AppConstants.baseUrl;
// // //
// // // class AddressSelectionPage extends StatefulWidget {
// // //   const AddressSelectionPage({super.key});
// // //
// // //   @override
// // //   State<AddressSelectionPage> createState() => _AddressSelectionPageState();
// // // }
// // //
// // // class _AddressSelectionPageState extends State<AddressSelectionPage> {
// // //   final List<String> blocks = ['A', 'B', 'C', 'D'];
// // //   final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
// // //   final List<int> flats = [1, 2, 3, 4, 5];
// // //
// // //   int selectedBlock = 0;
// // //   int selectedFloor = 0;
// // //   int selectedFlat = 0;
// // //
// // //   final TextEditingController nameController = TextEditingController();
// // //   String selectedPayment = "COD";
// // //
// // //   Future<void> startUpiPayment() async {
// // //     final double amount = OrderData().finalAmount;
// // //
// // //     if (amount <= 0) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         const SnackBar(content: Text("Invalid amount")),
// // //       );
// // //       return;
// // //     }
// // //
// // //     const String upiId = "6302573316@ybl";
// // //     const String payeeName = "Mathews Kitchen";
// // //
// // //     final String uriString =
// // //         "upi://pay"
// // //         "?pa=$upiId"
// // //         "&pn=${Uri.encodeComponent(payeeName)}"
// // //         "&am=${amount.toStringAsFixed(2)}"
// // //         "&cu=INR";
// // //
// // //     final Uri upiUri = Uri.parse(uriString);
// // //     print("🔗 SIMPLE UPI URI => $upiUri");
// // //
// // //     try {
// // //       final bool launched = await launchUrl(
// // //         upiUri,
// // //         mode: LaunchMode.externalApplication,
// // //       );
// // //
// // //       if (!launched) {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           const SnackBar(content: Text("Could not open any UPI app.")),
// // //         );
// // //         return;
// // //       }
// // //
// // //       final bool? confirmed = await showDialog<bool>(
// // //         context: context,
// // //         builder: (_) => AlertDialog(
// // //           title: const Text("Confirm Payment"),
// // //           content: const Text("Did your UPI payment complete successfully?"),
// // //           actions: [
// // //             TextButton(
// // //               onPressed: () => Navigator.pop(context, false),
// // //               child: const Text("No"),
// // //             ),
// // //             ElevatedButton(
// // //               onPressed: () => Navigator.pop(context, true),
// // //               child: const Text("Yes, I Paid"),
// // //             ),
// // //           ],
// // //         ),
// // //       );
// // //
// // //       if (confirmed == true) {
// // //         OrderData().setPaymentMode("UPI");
// // //         await placeOrderAPI();
// // //       } else {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           const SnackBar(content: Text("Payment not confirmed.")),
// // //         );
// // //       }
// // //     } catch (e) {
// // //       print("❌ SIMPLE UPI launch error: $e");
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("Error launching UPI: $e")),
// // //       );
// // //     }
// // //   }
// // //
// // //
// // //   Future<void> handleOrderPlacement() async {
// // //     String formattedAddress =
// // //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, "0")}';
// // //
// // //     if (nameController.text.trim().isNotEmpty) {
// // //       OrderData().setName(nameController.text.trim());
// // //     }
// // //
// // //     OrderData().setAddress(formattedAddress);
// // //     OrderData().setPaymentMode(selectedPayment);
// // //
// // //     if (selectedPayment == "UPI") {
// // //       await startUpiPayment();
// // //     } else {
// // //       await placeOrderAPI();
// // //     }
// // //   }
// // //
// // //   Future<void> placeOrderAPI() async {
// // //     final url = Uri.parse("$apiBase/api/orders/place");
// // //     final body = jsonEncode(OrderData().toJson());
// // //
// // //     print("📤 Sending Order: $body");
// // //
// // //     try {
// // //       final response = await http.post(
// // //         url,
// // //         headers: {"Content-Type": "application/json"},
// // //         body: body,
// // //       );
// // //
// // //       print("📥 RESPONSE: ${response.statusCode} - ${response.body}");
// // //
// // //       if (response.statusCode == 200) {
// // //         if (!mounted) return;
// // //         Navigator.pushAndRemoveUntil(
// // //           context,
// // //           MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
// // //               (_) => false,
// // //         );
// // //       } else {
// // //         ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text("Order Failed: ${response.body}")),
// // //         );
// // //       }
// // //     } catch (e) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         SnackBar(content: Text("Error: $e")),
// // //       );
// // //     }
// // //   }
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     String formattedAddress =
// // //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, "0")}';
// // //
// // //     return Scaffold(
// // //       appBar: AppBar(title: const Text("Select Address & Payment")),
// // //       body: Padding(
// // //         padding: const EdgeInsets.all(16.0),
// // //         child: Column(
// // //           children: [
// // //             const Text("Select Your Address", style: TextStyle(fontSize: 22)),
// // //             const SizedBox(height: 20),
// // //
// // //             Row(
// // //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// // //               children: [
// // //                 _buildPicker("Block", blocks, (i) => setState(() => selectedBlock = i), selectedBlock),
// // //                 _buildPicker("Floor", floors, (i) => setState(() => selectedFloor = i), selectedFloor),
// // //                 _buildPicker("Flat", flats, (i) => setState(() => selectedFlat = i), selectedFlat),
// // //               ],
// // //             ),
// // //
// // //             const SizedBox(height: 25),
// // //
// // //             TextField(
// // //               controller: nameController,
// // //               decoration: InputDecoration(
// // //                 labelText: "Name (Optional)",
// // //                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
// // //               ),
// // //             ),
// // //
// // //             const Spacer(),
// // //             const Text("Payment Mode", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
// // //             const SizedBox(height: 10),
// // //
// // //             _buildPaymentTile(title: "Cash On Delivery", subtitle: "Pay at your doorstep", icon: Icons.money, value: "COD", isDefault: true),
// // //             _buildPaymentTile(title: "UPI / Cards / NetBanking", subtitle: "Pay via UPI apps", icon: Icons.account_balance_wallet_outlined, value: "UPI"),
// // //
// // //             const Spacer(),
// // //           ],
// // //         ),
// // //       ),
// // //
// // //       bottomNavigationBar: Padding(
// // //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
// // //         child: ElevatedButton(
// // //           style: ElevatedButton.styleFrom(backgroundColor: primaryColor, padding: const EdgeInsets.symmetric(vertical: 14)),
// // //           onPressed: handleOrderPlacement,
// // //           child: const Text("Place Order", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildPicker(String label, List items, ValueChanged<int> onSelect, int selectedIdx) {
// // //     return Column(
// // //       children: [
// // //         Text(label.toUpperCase()),
// // //         const SizedBox(height: 8),
// // //         SizedBox(
// // //           height: 150,
// // //           width: 90,
// // //           child: CupertinoPicker.builder(
// // //             itemExtent: 35,
// // //             scrollController: FixedExtentScrollController(initialItem: selectedIdx),
// // //             onSelectedItemChanged: onSelect,
// // //             childCount: items.length,
// // //             itemBuilder: (_, i) => Center(child: Text(items[i].toString())),
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }
// // //
// // //   Widget _buildPaymentTile({required String title, required String subtitle, required IconData icon, required String value, bool isDefault = false}) {
// // //     bool isSelected = selectedPayment == value;
// // //     return GestureDetector(
// // //       onTap: () => setState(() => selectedPayment = value),
// // //       child: AnimatedContainer(
// // //         duration: const Duration(milliseconds: 300),
// // //         padding: const EdgeInsets.all(10),
// // //         margin: const EdgeInsets.symmetric(vertical: 6),
// // //         decoration: BoxDecoration(
// // //           color: isSelected ? Colors.green.shade50 : Colors.white,
// // //           border: Border.all(color: isSelected ? Colors.green : Colors.grey.shade300, width: 1.5),
// // //           borderRadius: BorderRadius.circular(10),
// // //         ),
// // //         child: ListTile(
// // //           leading: Icon(icon, color: isSelected ? Colors.green : Colors.grey, size: 40),
// // //           title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.green.shade800 : Colors.black)),
// // //           subtitle: Text(subtitle),
// // //           trailing: Icon(isSelected ? Icons.check_circle : Icons.radio_button_off, color: isSelected ? Colors.green : Colors.grey),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// //
// // import 'package:upi_india/upi_india.dart';
// // import 'package:flutter/cupertino.dart';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:upi_india/upi_india.dart'; // ⭐ UPI plugin
// // import 'package:barakah_bites_app/main.dart';
// // import 'order_data.dart';
// // import 'dart:convert';
// // import 'order_success_page.dart';
// // import 'package:barakah_bites_app/constants.dart';
// //
// // const String apiBase = AppConstants.baseUrl;
// //
// // class AddressSelectionPage extends StatefulWidget {
// //   const AddressSelectionPage({super.key});
// //
// //   @override
// //   State<AddressSelectionPage> createState() => _AddressSelectionPageState();
// // }
// //
// // class _AddressSelectionPageState extends State<AddressSelectionPage> {
// //   final List<String> blocks = ['A', 'B', 'C', 'D'];
// //   final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
// //   final List<int> flats = [1, 2, 3, 4, 5];
// //
// //   int selectedBlock = 0;
// //   int selectedFloor = 0;
// //   int selectedFlat = 0;
// //
// //   final TextEditingController nameController = TextEditingController();
// //   String selectedPayment = "COD";
// //
// //   // ⭐ UPI India instance
// //   final UpiIndia _upiIndia = UpiIndia();
// //
// //   // 🔥 REAL UPI PAYMENT WITH AUTO CONFIRM (no “I’ve paid” button)
// //   Future<void> startUpiPayment() async {
// //     final double amount = OrderData().finalAmount;
// //
// //     if (amount <= 0) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("Invalid amount")),
// //       );
// //       return;
// //     }
// //
// //     const String upiId = "6302573316@ybl"; // your receiver UPI ID
// //     const String payeeName = "Mathews Kitchen";
// //
// //     final String txnRef =
// //         "TXN_${DateTime.now().millisecondsSinceEpoch}"; // simple unique ref
// //
// //     // 👉 Choose which app to try first. If you know you always have GPay, use:
// //     // final UpiApp app = UpiApp.googlePay;
// //     // Or we can try to get list of available apps and pick the first one:
// //     UpiApp app;
// //
// //     try {
// //       final List<UpiApp> apps =
// //       await _upiIndia.getAllUpiApps(mandatoryTransactionId: false);
// //
// //       if (apps.isEmpty) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text("No UPI app found on this device.")),
// //         );
// //         return;
// //       }
// //
// //       // Pick first available UPI app
// //       app = apps.first;
// //     } on UpiIndiaAppsGetException catch (e) {
// //       debugPrint("Error fetching UPI apps: $e");
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("Unable to fetch UPI apps.")),
// //       );
// //       return;
// //     }
// //
// //     try {
// //       UpiResponse response = await _upiIndia.startTransaction(
// //         app: app,
// //         receiverUpiId: upiId,
// //         receiverName: payeeName,
// //         transactionRefId: txnRef,
// //         transactionNote: 'Food Order Payment',
// //         amount: amount,
// //       );
// //
// //       // debugPrint("UPI STATUS: ${response.status}");
// //       // debugPrint("UPI TXN ID: ${response.txnId}");
// //       // debugPrint("UPI RAW: ${response.rawResponse}");
// //
// //       final String status = response.status ?? "";
// //
// //       if (status == UpiPaymentStatus.SUCCESS) {
// //         // ✅ Payment really succeeded
// //         OrderData().setPaymentMode("UPI");
// //         await placeOrderAPI();
// //       } else if (status == UpiPaymentStatus.SUBMITTED) {
// //         // Pending state
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text(
// //               "Payment submitted but not confirmed yet. Please check your UPI app.",
// //             ),
// //           ),
// //         );
// //       } else if (status == UpiPaymentStatus.FAILURE) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(
// //             content: Text("UPI payment failed or cancelled."),
// //           ),
// //         );
// //       } else {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content:
// //             Text("UPI payment status unknown: ${response.status ?? 'null'}"),
// //           ),
// //         );
// //       }
// //     } on UpiIndiaAppNotInstalledException {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("Selected UPI app is not installed.")),
// //       );
// //     } on UpiIndiaUserCancelledException {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("You cancelled the payment.")),
// //       );
// //     } on UpiIndiaNullResponseException {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("No response from UPI app.")),
// //       );
// //     } on UpiIndiaInvalidParametersException {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("Invalid parameters for UPI payment.")),
// //       );
// //     } on UpiIndiaActivityMissingException {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("UPI activity missing on this device.")),
// //       );
// //     } catch (e) {
// //       debugPrint("UPI error: $e");
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("Error during UPI payment: $e")),
// //       );
// //     }
// //   }
// //
// //   Future<void> handleOrderPlacement() async {
// //     String formattedAddress =
// //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, "0")}';
// //
// //     if (nameController.text.trim().isNotEmpty) {
// //       OrderData().setName(nameController.text.trim());
// //     }
// //
// //     OrderData().setAddress(formattedAddress);
// //     OrderData().setPaymentMode(selectedPayment);
// //
// //     if (selectedPayment == "UPI") {
// //       await startUpiPayment(); // 🚀 Only places order on SUCCESS (inside)
// //     } else {
// //       await placeOrderAPI(); // COD path
// //     }
// //   }
// //
// //   Future<void> placeOrderAPI() async {
// //     final url = Uri.parse("$apiBase/api/orders/place");
// //     final body = jsonEncode(OrderData().toJson());
// //
// //     debugPrint("📤 Sending Order: $body");
// //
// //     try {
// //       final response = await http.post(
// //         url,
// //         headers: {"Content-Type": "application/json"},
// //         body: body,
// //       );
// //
// //       debugPrint("📥 RESPONSE: ${response.statusCode} - ${response.body}");
// //
// //       if (response.statusCode == 200) {
// //         if (!mounted) return;
// //         Navigator.pushAndRemoveUntil(
// //           context,
// //           MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
// //               (_) => false,
// //         );
// //       } else {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text("Order Failed: ${response.body}")),
// //         );
// //       }
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("Error: $e")),
// //       );
// //     }
// //   }
// //
// //   @override
// //   void dispose() {
// //     nameController.dispose();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     String formattedAddress =
// //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, "0")}';
// //
// //     return Scaffold(
// //       appBar: AppBar(title: const Text("Select Address & Payment")),
// //       body: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           children: [
// //             const Text("Select Your Address", style: TextStyle(fontSize: 22)),
// //             const SizedBox(height: 20),
// //
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// //               children: [
// //                 _buildPicker(
// //                     "Block", blocks, (i) => setState(() => selectedBlock = i), selectedBlock),
// //                 _buildPicker(
// //                     "Floor", floors, (i) => setState(() => selectedFloor = i), selectedFloor),
// //                 _buildPicker(
// //                     "Flat", flats, (i) => setState(() => selectedFlat = i), selectedFlat),
// //               ],
// //             ),
// //
// //             const SizedBox(height: 25),
// //
// //             TextField(
// //               controller: nameController,
// //               decoration: InputDecoration(
// //                 labelText: "Name (Optional)",
// //                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
// //               ),
// //             ),
// //
// //             const Spacer(),
// //             const Text("Payment Mode",
// //                 style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
// //             const SizedBox(height: 10),
// //
// //             _buildPaymentTile(
// //               title: "Cash On Delivery",
// //               subtitle: "Pay at your doorstep",
// //               icon: Icons.money,
// //               value: "COD",
// //               isDefault: true,
// //             ),
// //             _buildPaymentTile(
// //               title: "UPI / Cards / NetBanking",
// //               subtitle: "Pay via installed UPI apps",
// //               icon: Icons.account_balance_wallet_outlined,
// //               value: "UPI",
// //             ),
// //
// //             const Spacer(),
// //           ],
// //         ),
// //       ),
// //       bottomNavigationBar: Padding(
// //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
// //         child: ElevatedButton(
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: primaryColor,
// //             padding: const EdgeInsets.symmetric(vertical: 14),
// //           ),
// //           onPressed: handleOrderPlacement,
// //           child: const Text(
// //             "Place Order",
// //             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildPicker(
// //       String label, List items, ValueChanged<int> onSelect, int selectedIdx) {
// //     return Column(
// //       children: [
// //         Text(label.toUpperCase()),
// //         const SizedBox(height: 8),
// //         SizedBox(
// //           height: 150,
// //           width: 90,
// //           child: CupertinoPicker.builder(
// //             itemExtent: 35,
// //             scrollController:
// //             FixedExtentScrollController(initialItem: selectedIdx),
// //             onSelectedItemChanged: onSelect,
// //             childCount: items.length,
// //             itemBuilder: (_, i) => Center(child: Text(items[i].toString())),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildPaymentTile({
// //     required String title,
// //     required String subtitle,
// //     required IconData icon,
// //     required String value,
// //     bool isDefault = false,
// //   }) {
// //     bool isSelected = selectedPayment == value;
// //     return GestureDetector(
// //       onTap: () => setState(() => selectedPayment = value),
// //       child: AnimatedContainer(
// //         duration: const Duration(milliseconds: 300),
// //         padding: const EdgeInsets.all(10),
// //         margin: const EdgeInsets.symmetric(vertical: 6),
// //         decoration: BoxDecoration(
// //           color: isSelected ? Colors.green.shade50 : Colors.white,
// //           border: Border.all(
// //               color: isSelected ? Colors.green : Colors.grey.shade300, width: 1.5),
// //           borderRadius: BorderRadius.circular(10),
// //         ),
// //         child: ListTile(
// //           leading: Icon(icon,
// //               color: isSelected ? Colors.green : Colors.grey, size: 40),
// //           title: Text(
// //             title,
// //             style: TextStyle(
// //               fontWeight: FontWeight.bold,
// //               color: isSelected ? Colors.green.shade800 : Colors.black,
// //             ),
// //           ),
// //           subtitle: Text(subtitle),
// //           trailing: Icon(
// //             isSelected ? Icons.check_circle : Icons.radio_button_off,
// //             color: isSelected ? Colors.green : Colors.grey,
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
//
//
// // import 'package:flutter/cupertino.dart';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;
// // import 'order_data.dart';
// // import 'dart:convert';
// // import 'order_success_page.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// // const String apiBase = 'http://192.168.31.199:8081';
// //
// // class AddressSelectionPage extends StatefulWidget {
// //   const AddressSelectionPage({super.key});
// //
// //   @override
// //   State<AddressSelectionPage> createState() => _AddressSelectionPageState();
// // }
// //
// // class _AddressSelectionPageState extends State<AddressSelectionPage> {
// //   final List<String> blocks = ['A', 'B', 'C', 'D'];
// //   final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
// //   final List<int> flats = [1, 2, 3, 4, 5];
// //
// //   int selectedBlock = 0;
// //   int selectedFloor = 0;
// //   int selectedFlat = 0;
// //
// //   final TextEditingController nameController = TextEditingController();
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadAddressFromStorage();
// //   }
// //
// //   Future<void> _loadAddressFromStorage() async {
// //     SharedPreferences prefs = await SharedPreferences.getInstance();
// //
// //     setState(() {
// //       selectedBlock = prefs.getInt("block") ?? 0;
// //       selectedFloor = prefs.getInt("floor") ?? 0;
// //       selectedFlat = prefs.getInt("flat") ?? 0;
// //       nameController.text = prefs.getString("name") ?? "";
// //     });
// //   }
// //
// //   Future<void> _saveAddressToStorage() async {
// //     SharedPreferences prefs = await SharedPreferences.getInstance();
// //
// //     await prefs.setInt("block", selectedBlock);
// //     await prefs.setInt("floor", selectedFloor);
// //     await prefs.setInt("flat", selectedFlat);
// //     await prefs.setString("name", nameController.text.trim());
// //   }
// //
// //   Future<void> handleOrderPlacement() async {
// //     String formattedAddress =
// //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';
// //
// //     if (nameController.text.trim().isNotEmpty) {
// //       OrderData().setName(nameController.text.trim());
// //     }
// //
// //     OrderData().setAddress(formattedAddress);
// //     OrderData().setPaymentMode("COD");
// //
// //     await _saveAddressToStorage();
// //     await placeOrderAPI();
// //   }
// //
// //   Future<void> placeOrderAPI() async {
// //     final url = Uri.parse("$apiBase/api/orders/place");
// //     final body = jsonEncode(OrderData().toJson());
// //     print("📤 Sending Order: $body");
// //
// //     try {
// //       final response = await http.post(
// //         url,
// //         headers: {"Content-Type": "application/json"},
// //         body: body,
// //       );
// //
// //       if (response.statusCode == 200) {
// //         if (!mounted) return;
// //         Navigator.pushAndRemoveUntil(
// //           context,
// //           MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
// //               (route) => false,
// //         );
// //       } else {
// //         if (!mounted) return;
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text("Order Failed: ${response.body}")),
// //         );
// //       }
// //     } catch (e) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text("Error: $e")),
// //       );
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     String formattedAddress =
// //         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';
// //
// //     return Scaffold(
// //       appBar: AppBar(
// //         leading: IconButton(
// //           icon: const Icon(Icons.arrow_back),
// //           onPressed: () => Navigator.pop(context),
// //         ),
// //         title: const Text("Select Address & Payment"),
// //       ),
// //
// //       body: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           children: [
// //             const Text(
// //               'Select Your Address',
// //               style: TextStyle(fontSize: 22, fontWeight: FontWeight.normal),
// //             ),
// //             const SizedBox(height: 20),
// //
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// //               children: [
// //                 _buildPicker("Block", blocks,
// //                         (i) => setState(() => selectedBlock = i), selectedBlock),
// //                 _buildPicker("Floor", floors,
// //                         (i) => setState(() => selectedFloor = i), selectedFloor),
// //                 _buildPicker("Flat", flats,
// //                         (i) => setState(() => selectedFlat = i), selectedFlat),
// //               ],
// //             ),
// //
// //             const SizedBox(height: 25),
// //
// //             Container(
// //               padding: const EdgeInsets.all(12),
// //               decoration: BoxDecoration(
// //                 color: Colors.orange.shade50,
// //                 borderRadius: BorderRadius.circular(10),
// //                 border: Border.all(color: Colors.orange),
// //               ),
// //               child: Row(
// //                 mainAxisAlignment: MainAxisAlignment.center,
// //                 children: [
// //                   const Icon(Icons.location_on, color: Colors.orange),
// //                   const SizedBox(width: 8),
// //                   Text(
// //                     "Deliver to: $formattedAddress",
// //                     style: const TextStyle(
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.orange,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //
// //             const SizedBox(height: 30),
// //
// //             TextField(
// //               controller: nameController,
// //               decoration: InputDecoration(
// //                 labelText: "Name (Optional)",
// //                 border: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(10),
// //                 ),
// //               ),
// //             ),
// //
// //             const Spacer(),
// //
// //             const Text(
// //               'Payment Mode',
// //               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
// //             ),
// //
// //             const SizedBox(height: 10),
// //
// //             _buildPaymentTile(
// //               title: "Cash On Delivery",
// //               subtitle: "Pay at your doorstep",
// //               icon: Icons.money,
// //             ),
// //
// //             const Spacer(),
// //           ],
// //         ),
// //       ),
// //
// //       bottomNavigationBar: Padding(
// //         padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
// //         child: ElevatedButton(
// //           onPressed: handleOrderPlacement,
// //           child: const Text(
// //             "Place Order",
// //             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildPicker(String label, List options, ValueChanged<int> onSelected,
// //       int selectedIndex) {
// //     return Column(
// //       children: [
// //         Text(label.toUpperCase(),
// //             style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
// //         const SizedBox(height: 8),
// //         Container(
// //           height: 160,
// //           width: 90,
// //           decoration: BoxDecoration(
// //             color: Colors.white,
// //             borderRadius: BorderRadius.circular(12),
// //           ),
// //           child: CupertinoPicker.builder(
// //             itemExtent: 40,
// //             scrollController: FixedExtentScrollController(initialItem: selectedIndex),
// //             onSelectedItemChanged: (i) async {
// //               onSelected(i);
// //               await _saveAddressToStorage();
// //             },
// //             childCount: options.length,
// //             itemBuilder: (_, index) {
// //               bool isSelected = index == selectedIndex;
// //               return Center(
// //                 child: Text(
// //                   options[index].toString(),
// //                   style: TextStyle(
// //                     fontSize: isSelected ? 22 : 20,
// //                     fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
// //                   ),
// //                 ),
// //               );
// //             },
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildPaymentTile({
// //     required String title,
// //     required String subtitle,
// //     required IconData icon,
// //   }) {
// //     return Container(
// //       margin: const EdgeInsets.symmetric(vertical: 6),
// //       padding: const EdgeInsets.all(10),
// //       decoration: BoxDecoration(
// //         color: Colors.green.shade50,
// //         border: Border.all(color: Colors.green, width: 1.5),
// //         borderRadius: BorderRadius.circular(10),
// //       ),
// //       child: ListTile(
// //         leading: Icon(icon, color: Colors.green, size: 40),
// //         title: Text(
// //           title,
// //           style: TextStyle(
// //             fontWeight: FontWeight.bold,
// //             color: Colors.green.shade800,
// //           ),
// //         ),
// //         subtitle: Text(subtitle,
// //             style: TextStyle(color: Colors.green.shade700, fontSize: 13)),
// //         trailing: const Icon(Icons.check_circle, color: Colors.green),
// //       ),
// //     );
// //   }
// // }
//
//
//
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'order_success_page.dart';
// import 'order_data.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// const String apiBase = 'http://192.168.31.199:8081';
//
// class AddressSelectionPage extends StatefulWidget {
//   const AddressSelectionPage({super.key});
//
//   @override
//   State<AddressSelectionPage> createState() => _AddressSelectionPageState();
// }
//
// class _AddressSelectionPageState extends State<AddressSelectionPage> {
//   final List<String> blocks = ['A', 'B', 'C', 'D'];
//   final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
//   final List<int> flats = [1, 2, 3, 4, 5];
//
//   int selectedBlock = 0;
//   int selectedFloor = 0;
//   int selectedFlat = 0;
//
//   final TextEditingController nameController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     _loadSavedAddress();
//   }
//
//   Future<void> _loadSavedAddress() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     setState(() {
//       selectedBlock = prefs.getInt("block") ?? 0;
//       selectedFloor = prefs.getInt("floor") ?? 0;
//       selectedFlat = prefs.getInt("flat") ?? 0;
//       nameController.text = prefs.getString("name") ?? "";
//     });
//   }
//
//   Future<void> _saveAddress() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.setInt("block", selectedBlock);
//     await prefs.setInt("floor", selectedFloor);
//     await prefs.setInt("flat", selectedFlat);
//     await prefs.setString("name", nameController.text.trim());
//   }
//
//   Future<void> handleOrderPlacement() async {
//     String address =
//         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';
//
//     if (nameController.text.trim().isNotEmpty) {
//       OrderData().setName(nameController.text.trim());
//     }
//
//     OrderData().setAddress(address);
//     OrderData().setPaymentMode("COD");
//
//     await _saveAddress();
//     await _sendOrderToBackend();
//   }
//
//   Future<void> _sendOrderToBackend() async {
//     final url = Uri.parse("$apiBase/api/orders/place");
//     final data = jsonEncode(OrderData().toJson());
//
//     final response = await http.post(
//       url,
//       headers: {"Content-Type": "application/json"},
//       body: data,
//     );
//
//     if (!mounted) return;
//
//     if (response.statusCode == 200) {
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
//             (route) => false,
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Order Failed: ${response.body}")),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     String address =
//         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';
//
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context), // BACK TO CHECKOUT PAGE ✔
//         ),
//         title: const Text("Select Address & Payment"),
//       ),
//
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             const Text('Select Your Address',
//                 style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
//
//             const SizedBox(height: 20),
//
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _picker("Block", blocks, selectedBlock, (i) {
//                   setState(() => selectedBlock = i);
//                   _saveAddress();
//                 }),
//                 _picker("Floor", floors, selectedFloor, (i) {
//                   setState(() => selectedFloor = i);
//                   _saveAddress();
//                 }),
//                 _picker("Flat", flats, selectedFlat, (i) {
//                   setState(() => selectedFlat = i);
//                   _saveAddress();
//                 }),
//               ],
//             ),
//
//             const SizedBox(height: 25),
//
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.orange.shade50,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: Colors.orange),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.location_on, color: Colors.orange),
//                   const SizedBox(width: 6),
//                   Text("Deliver to: $address",
//                       style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.orange)),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 30),
//
//             TextField(
//               controller: nameController,
//               decoration: InputDecoration(
//                 labelText: "Name (Optional)",
//                 border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10)),
//               ),
//               onChanged: (_) => _saveAddress(),
//             ),
//
//             const Spacer(),
//
//             const Text('Payment Mode',
//                 style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//
//             const SizedBox(height: 10),
//
//             _paymentTile(),
//
//             const Spacer(),
//           ],
//         ),
//       ),
//
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
//         child: ElevatedButton(
//           onPressed: handleOrderPlacement,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFFFFA000),
//             padding: const EdgeInsets.symmetric(vertical: 14),
//             shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12)),
//           ),
//           child: const Text("Place Order",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//         ),
//       ),
//     );
//   }
//
//   Widget _picker(
//       String label, List options, int selected, Function(int) onSelect) {
//     return Column(
//       children: [
//         Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
//         const SizedBox(height: 6),
//         Container(
//           height: 150,
//           width: 80,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: CupertinoPicker.builder(
//             itemExtent: 40,
//             scrollController:
//             FixedExtentScrollController(initialItem: selected),
//             onSelectedItemChanged: onSelect,
//             childCount: options.length,
//             itemBuilder: (_, idx) {
//               bool isSel = idx == selected;
//               return Center(
//                 child: Text(
//                   options[idx].toString(),
//                   style: TextStyle(
//                     fontSize: isSel ? 22 : 18,
//                     fontWeight:
//                     isSel ? FontWeight.bold : FontWeight.normal,
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _paymentTile() {
//     return Card(
//       child: ListTile(
//         leading: const Icon(Icons.money, color: Colors.green, size: 40),
//         title: const Text("Cash On Delivery",
//             style: TextStyle(fontWeight: FontWeight.bold)),
//         subtitle:
//         const Text("Pay at your doorstep", style: TextStyle(fontSize: 13)),
//         trailing: const Icon(Icons.check_circle, color: Colors.green),
//       ),
//     );
//   }
// }



import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'order_success_page.dart';
import 'order_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:barakah_bites_app/constants.dart'; // ✅ NEW import

class AddressSelectionPage extends StatefulWidget {
  const AddressSelectionPage({super.key});

  @override
  State<AddressSelectionPage> createState() => _AddressSelectionPageState();
}

class _AddressSelectionPageState extends State<AddressSelectionPage> {
  final List<String> blocks = ['A', 'B', 'C', 'D'];
  final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
  final List<int> flats = [1, 2, 3, 4, 5];

  int selectedBlock = 0;
  int selectedFloor = 0;
  int selectedFlat = 0;

  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedAddress();
  }

  Future<void> _loadSavedAddress() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedBlock = prefs.getInt("block") ?? 0;
      selectedFloor = prefs.getInt("floor") ?? 0;
      selectedFlat = prefs.getInt("flat") ?? 0;
      nameController.text = prefs.getString("name") ?? "";
    });
  }

  Future<void> _saveAddress() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt("block", selectedBlock);
    await prefs.setInt("floor", selectedFloor);
    await prefs.setInt("flat", selectedFlat);
    await prefs.setString("name", nameController.text.trim());
  }

  Future<void> handleOrderPlacement() async {
    String address =
        '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';

    if (nameController.text.trim().isNotEmpty) {
      OrderData().setName(nameController.text.trim());
    }

    OrderData().setAddress(address);
    OrderData().setPaymentMode("COD");

    await _saveAddress();
    await _sendOrderToBackend();
  }

  Future<void> _sendOrderToBackend() async {
    final url = Uri.parse("${AppConstants.baseUrl}/api/orders/place"); // ✅ UPDATED
    final data = jsonEncode(OrderData().toJson());

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: data,
    );

    if (!mounted) return;

    if (response.statusCode == 200) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
            (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Order Failed: ${response.body}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String address =
        '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Select Address & Payment"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Select Your Address',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _picker("Block", blocks, selectedBlock, (i) {
                  setState(() => selectedBlock = i);
                  _saveAddress();
                }),
                _picker("Floor", floors, selectedFloor, (i) {
                  setState(() => selectedFloor = i);
                  _saveAddress();
                }),
                _picker("Flat", flats, selectedFlat, (i) {
                  setState(() => selectedFlat = i);
                  _saveAddress();
                }),
              ],
            ),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on, color: Colors.orange),
                  const SizedBox(width: 6),
                  Text(
                    "Deliver to: $address",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Name (Optional)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (_) => _saveAddress(),
            ),

            const Spacer(),

            const Text(
              'Payment Mode',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            _paymentTile(),

            const Spacer(),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        child: ElevatedButton(
          onPressed: handleOrderPlacement,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFA000),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Place Order",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _picker(
      String label, List options, int selected, Function(int) onSelect) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          height: 150,
          width: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: CupertinoPicker.builder(
            itemExtent: 40,
            scrollController:
            FixedExtentScrollController(initialItem: selected),
            onSelectedItemChanged: onSelect,
            childCount: options.length,
            itemBuilder: (_, idx) {
              bool isSel = idx == selected;
              return Center(
                child: Text(
                  options[idx].toString(),
                  style: TextStyle(
                    fontSize: isSel ? 22 : 18,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _paymentTile() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.money, color: Colors.green, size: 40),
        title: const Text(
          "Cash On Delivery",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text(
          "Pay at your doorstep",
          style: TextStyle(fontSize: 13),
        ),
        trailing: const Icon(Icons.check_circle, color: Colors.green),
      ),
    );
  }
}