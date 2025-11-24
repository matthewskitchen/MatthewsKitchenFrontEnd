//
// class ItemInfo {
//   final String name;
//   final double price;
//   final bool isVeg;
//   final String imageUrl;
//
//   const ItemInfo({
//     required this.name,
//     required this.price,
//     this.isVeg = true,
//     this.imageUrl = '',
//   });
// }
//
// class OrderData {
//   static final OrderData _instance = OrderData._internal();
//   factory OrderData() => _instance;
//   OrderData._internal();
//
//   String? userEmail;                  // from AuthPage
//   String? address;                    // from AddressSelectionPage e.g., "B402"
//   String paymentMode = "COD";         // from AddressSelectionPage: "COD" | "UPI"
//   Map<int, ItemInfo> itemsMap = {};   // from HomePage (when items fetched)
//   Map<int, int> cart = {};            // itemId -> quantity (from HomePage/CheckoutPage)
//   double deliveryFee = 5.0;
//   double gstRate = 0.01;              // 1%
//   double discountRate = 0.0;          // e.g., 0.10 for 10%
//   bool couponApplied = false;
//
//   double get itemTotal {
//     double total = 0.0;
//     cart.forEach((id, qty) {
//       final item = itemsMap[id];
//       if (item != null) total += item.price * qty;
//     });
//     return total;
//   }
//
//   double get gst => itemTotal * gstRate;
//   double get discount => couponApplied ? (itemTotal * discountRate) : 0.0;
//   double get finalAmount => itemTotal + deliveryFee + gst - discount;
//
//   void setUserEmail(String email) => userEmail = email;
//
//   void setCatalog(Map<int, ItemInfo> catalog) {
//     itemsMap = Map<int, ItemInfo>.from(catalog);
//   }
//
//   void setAddress(String addr) => address = addr;
//
//   void setPaymentMode(String mode) => paymentMode = mode; // "COD" | "UPI"
//
//   void applyCoupon({required double rate, bool applied = true}) {
//     discountRate = rate;
//     couponApplied = applied;
//   }
//
//   void setCharges({double? delivery, double? gstRatePercent}) {
//     if (delivery != null) deliveryFee = delivery;
//     if (gstRatePercent != null) gstRate = gstRatePercent;
//   }
//
//   void addToCart(int itemId, {int by = 1}) {
//     cart.update(itemId, (v) => v + by, ifAbsent: () => by);
//     if (cart[itemId]! <= 0) cart.remove(itemId);
//   }
//
//   void setQuantity(int itemId, int quantity) {
//     if (quantity <= 0) {
//       cart.remove(itemId);
//     } else {
//       cart[itemId] = quantity;
//     }
//   }
//
//   void clearCart() => cart.clear();
//
//   void resetAll() {
//     userEmail = null;
//     address = null;
//     paymentMode = "COD";
//     itemsMap.clear();
//     cart.clear();
//     deliveryFee = 5.0;
//     gstRate = 0.01;
//     discountRate = 0.0;
//     couponApplied = false;
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       "userEmail": userEmail,
//       "address": address,
//       "totalAmount": itemTotal,
//       "discount": discount,
//       "gst": gst,
//       "deliveryFee": deliveryFee,
//       "finalAmount": finalAmount,
//       "paymentMode": paymentMode, // "COD" or "UPI"
//       "items": cart.entries.map((e) {
//         final info = itemsMap[e.key];
//         return {
//           "foodName": info?.name ?? "Unknown",
//           "quantity": e.value,
//           "priceAtOrder": info?.price ?? 0.0,
//         };
//       }).toList(),
//     };
//   }
//
//   void setCart(Map<int, int> cart) {}
// }
// 📁 lib/data/order_data.dart

class OrderData {
  static final OrderData _instance = OrderData._internal();

  factory OrderData() => _instance;

  OrderData._internal();

  String userEmail = "";
  String address = "";
  String name="";
  String paymentMode = "COD";
  Map<int, int> cart = {};
  Map<int, Map<String, dynamic>> itemsInfo = {};
  double itemTotal = 0.0;
  double deliveryFee = 0.0;
  double gst = 0.0;
  double discount = 0.0;
  double finalAmount = 0.0;
  Map<String, dynamic> toJson() {
    return {
      "userEmail": userEmail,
      "address": address,
      "name":name,
      "totalAmount": itemTotal,
      "discount": discount,
      "gst": gst,
      "deliveryFee": deliveryFee,
      "finalAmount": finalAmount,
      "paymentMode": paymentMode, // COD or UPI
      "items": cart.entries.map((entry) {
        final itemInfo = itemsInfo[entry.key];
        return {
          "foodId": entry.key, // Added foodId
          "foodName": itemInfo?["name"] ?? "Unknown",
          "quantity": entry.value,
          "priceAtOrder": itemInfo?["price"] ?? 0.0,
        };
      }).toList(),
    };
  }
  void setName(String value) {
    name = value;
  }
  void setUserEmail(String email) {
    userEmail = email;
  }

  void setCart(Map<int, int> newCart) {
    cart = Map.from(newCart);
  }

  void setItemsInfo(Map<int, Map<String, dynamic>> info) {
    itemsInfo = Map.from(info);
  }

  void setAddress(String addr) {
    address = addr;
  }

  void setPaymentMode(String mode) {
    paymentMode = mode;
  }

  void clearOrder() {
    cart.clear();
    itemsInfo.clear();
    address = "";
    paymentMode = "COD";
  }

  void setTotals({
    required double itemTotal,
    required double deliveryFee,
    required double gst,
    required double discount,
    required double finalAmount,
  }) {
    this.itemTotal = itemTotal;
    this.deliveryFee = deliveryFee;
    this.gst = gst;
    this.discount = discount;
    this.finalAmount = finalAmount;
  }
}
