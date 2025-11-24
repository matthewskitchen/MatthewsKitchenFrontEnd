// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:barakah_bites_app/main.dart'; // for primaryColor
// import 'order_data.dart';
// import 'dart:convert';
// import 'order_success_page.dart'; // Import the new success page
//
// class AddressSelectionPage extends StatefulWidget {
//   const AddressSelectionPage({super.key});
//
//   @override
//   State<AddressSelectionPage> createState() => _AddressSelectionPageState();
// }
//
// class _AddressSelectionPageState extends State<AddressSelectionPage> {
//   // Picker Data
//   final List<String> blocks = ['A', 'B', 'C', 'D'];
//   final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
//   final List<int> flats = [1, 2, 3, 4, 5];
//
//   // Selected Values
//   int selectedBlock = 0;
//   int selectedFloor = 0;
//   int selectedFlat = 0;
//
//   // Payment selection
//   String selectedPayment = "COD"; // Default Cash on Delivery
//
//   Future<void> placeOrderAPI() async {
//     final url = Uri.parse("http://192.168.31.199:8081/api/orders/place");
//
//     final body = jsonEncode(OrderData().toJson());
//     print("📤 Sending Order to Backend: $body");
//
//     try {
//       final response = await http.post(
//         url,
//         headers: {"Content-Type": "application/json"},
//         body: body,
//       );
//
//       if (response.statusCode == 200) {
//         print("✅ Order Placed Successfully: ${response.body}");
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
//               (route) => false,
//         );
//       } else {
//         print("❌ Failed: ${response.statusCode} - ${response.body}");
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Order Failed: ${response.body}")),
//         );
//       }
//     } catch (e) {
//       print("⚠ Error while placing order: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     String formattedAddress =
//         '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Select Address & Payment"),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             const Text(
//               'Select Your Address',
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.normal),
//             ),
//             const SizedBox(height: 20),
//
//             // PICKER ROW
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _buildPicker("Block", blocks, (index) {
//                   setState(() => selectedBlock = index);
//                 }, selectedBlock),
//                 _buildPicker("Floor", floors, (index) {
//                   setState(() => selectedFloor = index);
//                 }, selectedFloor),
//                 _buildPicker("Flat", flats, (index) {
//                   setState(() => selectedFlat = index);
//                 }, selectedFlat),
//               ],
//             ),
//
//             const SizedBox(height: 25),
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.orange.shade50,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: Colors.orange, width: 1),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.location_on, color: Colors.orange),
//                   const SizedBox(width: 8),
//                   Text(
//                     "Deliver to: $formattedAddress",
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.orange,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             const Spacer(),
//
//             // PAYMENT SECTION
//             const Text(
//               'Payment Mode',
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//
//             // Cash on Delivery
//             _buildPaymentTile(
//               title: "Cash On Delivery",
//               subtitle: "Pay at your doorstep",
//               icon: Icons.money,
//               value: "COD",
//               isDefault: true,
//             ),
//
//             // UPI Payment
//             _buildPaymentTile(
//               title: "UPI Payment",
//               subtitle: "Pay securely using any UPI app",
//               icon: Icons.account_balance_wallet_outlined,
//               value: "UPI",
//               upiLogo: "https://upload.wikimedia.org/wikipedia/commons/thumb/e/e1/UPI-Logo-vector.svg/512px-UPI-Logo-vector.svg.png",
//             ),
//
//             const Spacer(),
//           ],
//         ),
//       ),
//
//       // Order Now Button
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
//         child: ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: primaryColor,
//             padding: const EdgeInsets.symmetric(vertical: 14),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//           onPressed: () async {
//             String formattedAddress =
//                 '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';
//             OrderData().setAddress(formattedAddress);
//             OrderData().setPaymentMode(selectedPayment);
//             print("✅ Address Saved: $formattedAddress");
//             print("✅ Payment Mode Saved: $selectedPayment");
//             print("✅ User Email: ${OrderData().userEmail}");
//             print("✅ Cart Items: ${OrderData().cart}");
//             print("✅ Total Amount: ${OrderData().finalAmount}");
//             print("${OrderData().itemsInfo}");
//             await placeOrderAPI();
//             Navigator.pushAndRemoveUntil(
//               context,
//               MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
//                   (route) => false,
//             );
//           },
//           child: const Text(
//             "Order Now",
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // 🌀 Cupertino Picker with Highlighted Selected Item
//   Widget _buildPicker(String label, List options, ValueChanged<int> onSelected, int selectedIndex) {
//     return Column(
//       children: [
//         Text(label.toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
//         const SizedBox(height: 8),
//         Container(
//           height: 160,
//           width: 90,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 3)),
//             ],
//           ),
//           child: CupertinoPicker.builder(
//             itemExtent: 40,
//             scrollController: FixedExtentScrollController(initialItem: selectedIndex),
//             onSelectedItemChanged: onSelected,
//             childCount: options.length,
//             itemBuilder: (context, index) {
//               bool isSelected = index == selectedIndex;
//               return Center(
//                 child: AnimatedDefaultTextStyle(
//                   duration: const Duration(milliseconds: 200),
//                   style: TextStyle(
//                     fontSize: isSelected ? 22 : 20,
//                     fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                     color: isSelected ? Colors.black : Colors.black.withOpacity(0.3),
//                   ),
//                   child: Text(options[index].toString()),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   // 💳 Payment Option Tile
//   Widget _buildPaymentTile({
//     required String title,
//     required String subtitle,
//     required IconData icon,
//     required String value,
//     bool isDefault = false,
//     String? upiLogo,
//   }) {
//     bool isSelected = selectedPayment == value;
//     return GestureDetector(
//       onTap: () => setState(() => selectedPayment = value),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 250),
//         margin: const EdgeInsets.symmetric(vertical: 6),
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: isSelected ? Colors.green.shade50 : Colors.white,
//           border: Border.all(
//             color: isSelected ? Colors.green : Colors.grey.shade300,
//             width: 1.5,
//           ),
//           borderRadius: BorderRadius.circular(10),
//           boxShadow: [
//             BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 3)),
//           ],
//         ),
//         child: ListTile(
//           leading: upiLogo == null
//               ? Icon(icon, color: isSelected ? Colors.green : Colors.grey, size: 40)
//               : Image.network(upiLogo, height: 32),
//           title: Row(
//             children: [
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   color: isSelected ? Colors.green.shade800 : Colors.black87,
//                 ),
//               ),
//               if (isDefault)
//                 Padding(
//                   padding: const EdgeInsets.only(left: 6),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                     decoration: BoxDecoration(
//                       color: Colors.orange.shade100,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: const Text(
//                       "Default",
//                       style: TextStyle(fontSize: 10, color: Colors.orange),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           subtitle: Text(subtitle,
//               style: TextStyle(
//                   color: isSelected ? Colors.green.shade700 : Colors.grey, fontSize: 13)),
//           trailing: Icon(
//             isSelected ? Icons.check_circle : Icons.radio_button_off,
//             color: isSelected ? Colors.green : Colors.grey,
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:barakah_bites_app/main.dart'; // for primaryColor
import 'order_data.dart';
import 'dart:convert';
import 'order_success_page.dart'; // Import the new success page

class AddressSelectionPage extends StatefulWidget {
  const AddressSelectionPage({super.key});

  @override
  State<AddressSelectionPage> createState() => _AddressSelectionPageState();
}

class _AddressSelectionPageState extends State<AddressSelectionPage> {
  // Picker Data
  final List<String> blocks = ['A', 'B', 'C', 'D'];
  final List<int> floors = [1, 2, 3, 4, 5, 6, 7];
  final List<int> flats = [1, 2, 3, 4, 5];

  // Selected Values
  int selectedBlock = 0;
  int selectedFloor = 0;
  int selectedFlat = 0;

  // OPTIONAL NAME FIELD
  final TextEditingController nameController = TextEditingController();

  // Payment selection
  String selectedPayment = "COD"; // Default Cash on Delivery

  Future<void> placeOrderAPI() async {
    final url = Uri.parse("http://10.0.2.2:8081/api/orders/place");

    final body = jsonEncode(OrderData().toJson());
    print("📤 Sending Order to Backend: $body");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        print("✅ Order Placed Successfully: ${response.body}");
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
              (route) => false,
        );
      } else {
        print("❌ Failed: ${response.statusCode} - ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Order Failed: ${response.body}")),
        );
      }
    } catch (e) {
      print("⚠ Error while placing order: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String formattedAddress =
        '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Address & Payment"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Select Your Address',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.normal),
            ),
            const SizedBox(height: 20),

            // PICKER ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPicker("Block", blocks, (index) {
                  setState(() => selectedBlock = index);
                }, selectedBlock),
                _buildPicker("Floor", floors, (index) {
                  setState(() => selectedFloor = index);
                }, selectedFloor),
                _buildPicker("Flat", flats, (index) {
                  setState(() => selectedFlat = index);
                }, selectedFlat),
              ],
            ),

            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    "Deliver to: $formattedAddress",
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

            // ⭐ OPTIONAL NAME FIELD (NEW)
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Name (Optional)",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: primaryColor, width: 2),
                ),
              ),
            ),

            const Spacer(),

            // PAYMENT SECTION
            const Text(
              'Payment Mode',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Cash on Delivery
            _buildPaymentTile(
              title: "Cash On Delivery",
              subtitle: "Pay at your doorstep",
              icon: Icons.money,
              value: "COD",
              isDefault: true,
            ),

            // UPI Payment
            _buildPaymentTile(
              title: "UPI Payment",
              subtitle: "Pay securely using any UPI app",
              icon: Icons.account_balance_wallet_outlined,
              value: "UPI",
              upiLogo:
              "https://upload.wikimedia.org/wikipedia/commons/thumb/e/e1/UPI-Logo-vector.svg/512px-UPI-Logo-vector.svg.png",
            ),

            const Spacer(),
          ],
        ),
      ),

      // Order Now Button
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () async {
            String formattedAddress =
                '${blocks[selectedBlock]}-${floors[selectedFloor]}${flats[selectedFlat].toString().padLeft(2, '0')}';

            // Save name only if entered
            if (nameController.text.trim().isNotEmpty) {
              OrderData().setName(nameController.text.trim());
            }

            OrderData().setAddress(formattedAddress);
            OrderData().setPaymentMode(selectedPayment);

            await placeOrderAPI();
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const OrderSuccessPage()),
                  (route) => false,
            );
          },
          child: const Text(
            "Order Now",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
    );
  }

  // 🌀 Cupertino Picker
  Widget _buildPicker(String label, List options, ValueChanged<int> onSelected,
      int selectedIndex) {
    return Column(
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          height: 160,
          width: 90,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 3)),
            ],
          ),
          child: CupertinoPicker.builder(
            itemExtent: 40,
            scrollController:
            FixedExtentScrollController(initialItem: selectedIndex),
            onSelectedItemChanged: onSelected,
            childCount: options.length,
            itemBuilder: (context, index) {
              bool isSelected = index == selectedIndex;
              return Center(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: isSelected ? 22 : 20,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? Colors.black
                        : Colors.black.withOpacity(0.3),
                  ),
                  child: Text(options[index].toString()),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // 💳 Payment Option Tile
  Widget _buildPaymentTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
    bool isDefault = false,
    String? upiLogo,
  }) {
    bool isSelected = selectedPayment == value;
    return GestureDetector(
      onTap: () => setState(() => selectedPayment = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green.shade50 : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade300,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: Colors.black12, blurRadius: 6, offset: const Offset(0, 3)),
          ],
        ),
        child: ListTile(
          leading: upiLogo == null
              ? Icon(icon,
              color: isSelected ? Colors.green : Colors.grey, size: 40)
              : Image.network(upiLogo, height: 32),
          title: Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.green.shade800 : Colors.black87,
                ),
              ),
              if (isDefault)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      "Default",
                      style: TextStyle(fontSize: 10, color: Colors.orange),
                    ),
                  ),
                ),
            ],
          ),
          subtitle: Text(subtitle,
              style: TextStyle(
                  color:
                  isSelected ? Colors.green.shade700 : Colors.grey,
                  fontSize: 13)),
          trailing: Icon(
            isSelected ? Icons.check_circle : Icons.radio_button_off,
            color: isSelected ? Colors.green : Colors.grey,
          ),
        ),
      ),
    );
  }
}
