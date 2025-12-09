import 'package:barakah_bites_app/pages/auth_page.dart';
import 'package:flutter/material.dart';
import 'coupon_admin_page.dart';
import 'food_items_admin_page.dart';
import 'live_orders_page.dart';
import 'reports_page.dart';
import 'add_admin_page.dart';
import 'package:barakah_bites_app/main.dart'; // For primaryColor and MyApp state

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white, // ✅ Set background to white
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Admin Dashboard', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: _buildAdminDrawer(context),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, Admin!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 24),
            // ✅ REPLACED: GridView is now a Column with the new card design
            Expanded(
              child: ListView(
                children: [
                  _buildDashboardCard(
                    context: context,
                    title: 'LIVE ORDERS',
                    subtitle: 'MANAGE INCOMING ORDERS',
                    imageUrl: 'https://i.pinimg.com/736x/36/29/2a/36292a1dcf5e67490cbf438673128f75.jpg', // Example image
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveOrdersPage()));
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildDashboardCard(
                    context: context,
                    title: 'FOOD ITEMS',
                    subtitle: 'ADD, EDIT & DELETE PRODUCTS',
                    imageUrl: 'https://i.pinimg.com/736x/2a/65/c9/2a65c9fa2e173f87db0732e6d12dfa6a.jpg',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodItemsAdminPage()));
                    },
                  ),
                   const SizedBox(height: 16),
                  _buildDashboardCard(
                    context: context,
                    title: 'REPORTS',
                    subtitle: 'VIEW SALES & DATA',
                    imageUrl: 'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?q=80&w=1770&auto=format&fit=crop',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsPage()));
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildDashboardCard(
                    context: context,
                    title: 'COUPONS',
                    subtitle: 'MANAGE OFFERS & DISCOUNTS',
                    imageUrl: 'https://img.freepik.com/premium-vector/discount-coupon-special-offer-sale-promo-code-design_123447-17713.jpg',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const CouponAdminPage()));
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ MODIFIED: This is the new card widget that matches the Swiggy UI
  Widget _buildDashboardCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String imageUrl,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const CircleAvatar(
                    backgroundColor: primaryColor,
                    child: Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                  ),
                ],
              ),
            ),
            Image.network(imageUrl, height: 120, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(height: 120, color: Colors.grey[300], child: const Icon(Icons.broken_image)),
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildAdminDrawer(BuildContext context) {
    final myAppState = MyApp.of(context);

    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          UserAccountsDrawerHeader(
            accountName: const Text('Matthews Kitchen', style: TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: const Text('matthewskitchen.com'),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.admin_panel_settings, size: 40, color: primaryColor),
            ),
            decoration: const BoxDecoration(color: primaryColor),
          ),
          ListTile(
            leading: const Icon(Icons.rss_feed),
            title: const Text('Live Orders'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveOrdersPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.fastfood_outlined),
            title: const Text('Food Items'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodItemsAdminPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Reports'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_offer),
            title: const Text('Coupons'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const CouponAdminPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_add_alt_1),
            title: const Text('Add Admin'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddAdminPage()),
              );
            },
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: myAppState?.isDarkMode ?? false,
            onChanged: (value) {
              myAppState?.toggleTheme(value);
            },
            secondary: Icon(
              myAppState?.isDarkMode ?? false
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            activeThumbColor: primaryColor,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Confirm Logout'),
                    content: const Text('Are you sure you want to log out?'),
                    actions: <Widget>[
                      TextButton(
                        child: const Text('No'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      TextButton(
                        child: const Text('Yes'),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const AuthPage()),
                                (route) => false,
                          );
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

}
