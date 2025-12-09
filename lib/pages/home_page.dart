import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:barakah_bites_app/main.dart'; // To access the main app state and primaryColor
import 'package:barakah_bites_app/constants.dart'; // ✅ for AppConstants.baseUrl

import 'auth_page.dart';
import 'checkout_page.dart';
import 'my_orders_page.dart';
import 'order_data.dart';

class FoodItem {
  final int id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isVeg;
  final int inventory;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isVeg,
    required this.inventory,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'],
      isVeg: json['veg'] == 'Y',
      inventory: json['inventory'] ?? 0,
    );
  }
}

class HomePage extends StatefulWidget {
  final String userEmail;
  const HomePage({super.key, required this.userEmail});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  List<FoodItem> _foodItems = [];
  Map<int, FoodItem> _foodItemsMap = {};
  List<FoodItem> _filteredFoodItems = [];
  String? _errorMessage;

  int _selectedFilterIndex = 0;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  final Map<int, int> _cart = {};

  @override
  void initState() {
    super.initState();
    _fetchFoodItems();
    _searchController.addListener(() {
      if (_searchQuery != _searchController.text) {
        setState(() {
          _searchQuery = _searchController.text;
          _filterItems();
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addToCart(FoodItem item) {
    setState(() {
      if ((_cart[item.id] ?? 0) < item.inventory) {
        _cart[item.id] = (_cart[item.id] ?? 0) + 1;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
            Text('Only ${item.inventory} items available in stock!'),
          ),
        );
      }
    });
  }

  void _removeFromCart(FoodItem item) {
    setState(() {
      if (_cart.containsKey(item.id)) {
        if (_cart[item.id]! > 1) {
          _cart[item.id] = _cart[item.id]! - 1;
        } else {
          _cart.remove(item.id);
        }
      }
    });
  }

  double _calculateTotal() {
    double total = 0.0;
    _cart.forEach((itemId, quantity) {
      final item = _foodItemsMap[itemId];
      if (item != null) {
        total += item.price * quantity;
      }
    });
    return total;
  }

  Future<void> _fetchFoodItems() async {
    // ✅ Use AppConstants.baseUrl instead of 10.0.2.2
    final uri = Uri.parse("${AppConstants.baseUrl}/api/food-items");
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _foodItems =
                data.map((item) => FoodItem.fromJson(item)).toList();
            _foodItemsMap = {
              for (var item in _foodItems) item.id: item,
            };
            _filterItems();
            _isLoading = false;
          });
        }
      } else {
        throw Exception(
            'Failed to load items: ${response.statusCode}');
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

  void _filterItems() {
    List<FoodItem> tempFilteredList;

    if (_selectedFilterIndex == 1) {
      tempFilteredList =
          _foodItems.where((item) => item.isVeg).toList();
    } else if (_selectedFilterIndex == 2) {
      tempFilteredList =
          _foodItems.where((item) => !item.isVeg).toList();
    } else {
      tempFilteredList = List.from(_foodItems);
    }

    if (_searchQuery.isNotEmpty) {
      tempFilteredList = tempFilteredList
          .where((item) => item.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()))
          .toList();
    }

    setState(() {
      _filteredFoodItems = tempFilteredList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('Matthews Kitchen Menu'),
      ),
      drawer: _buildAppDrawer(),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: _buildCartSummary(),
    );
  }

  Widget _buildAppDrawer() {
    final myAppState = MyApp.of(context);
    return Drawer(
      backgroundColor:
      Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          UserAccountsDrawerHeader(
            accountName: Text(
              widget.userEmail
                  .split('@')
                  .first
                  .split(RegExp(r'[._]'))
                  .map((s) =>
              s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : '')
                  .join(' '),
            ),
            accountEmail: Text(widget.userEmail),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                size: 40,
                color: primaryColor,
              ),
            ),
            decoration:
            const BoxDecoration(color: primaryColor),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('My Orders'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      MyOrdersPage(userEmail: widget.userEmail),
                ),
              );
            },
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: myAppState?.isDarkMode ?? false,
            onChanged: (value) =>
                myAppState?.toggleTheme(value),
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
                    title:
                    const Text('Confirm Logout'),
                    content: const Text(
                      'Are you sure you want to log out?',
                    ),
                    actions: <Widget>[
                      TextButton(
                        child: const Text('No'),
                        onPressed: () {
                          Navigator.of(context)
                              .pop();
                        },
                      ),
                      TextButton(
                        child: const Text('Yes'),
                        onPressed: () {
                          Navigator.of(context)
                              .pop();
                          Navigator
                              .pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                              const AuthPage(),
                            ),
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

  Widget _buildFilterSection() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search for dishes...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(12.0),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor:
              Theme.of(context).cardColor,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              _buildFilterToggle(true),
              const SizedBox(width: 16),
              _buildFilterToggle(false),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFilterToggle(bool isForVeg) {
    return FilterChip(
      avatar: _buildVegIcon(isForVeg),
      label: Text(isForVeg ? 'Veg' : 'Non-Veg'),
      selected: (_selectedFilterIndex == 1 &&
          isForVeg) ||
          (_selectedFilterIndex == 2 &&
              !isForVeg),
      onSelected: (bool selected) {
        setState(() {
          if (!selected) {
            _selectedFilterIndex = 0;
          } else {
            _selectedFilterIndex =
            isForVeg ? 1 : 2;
          }
          _filterItems();
        });
      },
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child:
        CircularProgressIndicator(color: primaryColor),
      );
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding:
          const EdgeInsets.all(16.0),
          child: Text(
            'Error: $_errorMessage',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 16,
            ),
          ),
        ),
      );
    }
    if (_filteredFoodItems.isEmpty) {
      return const Center(
        child: Text(
          'No items match your filter.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey,
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
          12, 0, 12, 12),
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.0,
        mainAxisSpacing: 12.0,
        childAspectRatio: 0.75,
      ),
      itemCount: _filteredFoodItems.length,
      itemBuilder: (context, index) =>
          _buildFoodItemCard(
              _filteredFoodItems[index]),
    );
  }

  Widget _buildFoodItemCard(FoodItem item) {
    final int quantity =
        _cart[item.id] ?? 0;
    final int inventory = item.inventory;
    final int remaining =
        inventory - quantity;
    final bool isOutOfStock =
        inventory <= 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(15.0),
      ),
      elevation: 5,
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  item.imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder:
                      (ctx, child,
                      progress) {
                    return progress == null
                        ? child
                        : const Center(
                      child:
                      CircularProgressIndicator(),
                    );
                  },
                  errorBuilder:
                      (ctx, err, st) {
                    return const Icon(
                      Icons.broken_image,
                      size: 40,
                      color: Colors.grey,
                    );
                  },
                ),
                if (isOutOfStock)
                  Container(
                    color:
                    Colors.black54,
                    child: const Center(
                      child: Text(
                        "SOLD OUT",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding:
            const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildVegIcon(item.isVeg),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow
                            .ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "$remaining left",
                  style: TextStyle(
                    color: remaining < 5
                        ? Colors.red
                        : Colors.grey,
                    fontSize: 12,
                  ),
                ),
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
                  children: [
                    Text(
                      '₹${item.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 15,
                        color:
                        Colors.green[800],
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),
                    if (!isOutOfStock) ...[
                      if (quantity == 0)
                        GestureDetector(
                          onTap: () =>
                              _addToCart(item),
                          child: Container(
                            padding:
                            const EdgeInsets
                                .all(2),
                            decoration:
                            BoxDecoration(
                              color:
                              primaryColor,
                              borderRadius:
                              BorderRadius
                                  .circular(
                                  5),
                            ),
                            child: const Icon(
                              Icons.add,
                              color:
                              Colors.white,
                              size: 20,
                            ),
                          ),
                        )
                      else
                        Container(
                          decoration:
                          BoxDecoration(
                            color:
                            primaryColor,
                            borderRadius:
                            BorderRadius
                                .circular(
                                5),
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () =>
                                    _removeFromCart(
                                        item),
                                child:
                                const Icon(
                                  Icons
                                      .remove,
                                  color: Colors
                                      .white,
                                  size: 20,
                                ),
                              ),
                              Padding(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                  horizontal:
                                  8.0,
                                ),
                                child: Text(
                                  quantity
                                      .toString(),
                                  style:
                                  const TextStyle(
                                    color: Colors
                                        .white,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () =>
                                    _addToCart(
                                        item),
                                child:
                                const Icon(
                                  Icons.add,
                                  color: Colors
                                      .white,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVegIcon(bool isVeg) {
    return Container(
      padding:
      const EdgeInsets.all(2),
      decoration: BoxDecoration(
        border: Border.all(
          color: isVeg ? Colors.green : Colors.red,
          width: 1.5,
        ),
      ),
      child: Icon(
        Icons.circle,
        color: isVeg ? Colors.green : Colors.red,
        size: 12,
      ),
    );
  }

  Widget? _buildCartSummary() {
    if (_cart.isEmpty) {
      return null;
    }

    return Container(
      padding:
      const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context)
                .shadowColor
                .withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
        borderRadius:
        const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment
            .spaceBetween,
        children: [
          Column(
            crossAxisAlignment:
            CrossAxisAlignment
                .start,
            mainAxisSize:
            MainAxisSize.min,
            children: [
              Text(
                'TOTAL',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(
                  color: Colors.grey,
                ),
              ),
              Text(
                '₹${_calculateTotal().toStringAsFixed(2)}',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              OrderData().setCart(_cart);
              OrderData().setItemsInfo(
                _foodItemsMap.map(
                      (id, item) => MapEntry(
                    id,
                    {
                      "name": item.name,
                      "price": item.price,
                      "isVeg": item.isVeg,
                    },
                  ),
                ),
              );
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      CheckoutPage(
                        cart: _cart,
                        foodItemsMap:
                        _foodItemsMap,
                      ),
                ),
              );
            },
            style: ElevatedButton
                .styleFrom(
              backgroundColor:
              primaryColor,
              padding:
              const EdgeInsets
                  .symmetric(
                horizontal: 30,
                vertical: 12,
              ),
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius
                    .circular(10),
              ),
            ),
            child: const Text(
              'Checkout',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
