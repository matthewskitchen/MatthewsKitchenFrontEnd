import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'add_edit_food_item_page.dart';
import 'package:barakah_bites_app/main.dart'; // For primaryColor
import 'package:barakah_bites_app/constants.dart'; // ✅ for baseUrl
import 'home_page.dart'; // For FoodItem model

class FoodItemsAdminPage extends StatefulWidget {
  const FoodItemsAdminPage({super.key});

  @override
  State<FoodItemsAdminPage> createState() => _FoodItemsAdminPageState();
}

class _FoodItemsAdminPageState extends State<FoodItemsAdminPage> {
  bool _isLoading = true;
  List<FoodItem> _foodItems = []; // This will be our master list
  List<FoodItem> _filteredFoodItems = []; // This list will be displayed
  String? _errorMessage;

  final _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedFilterIndex = 0; // 0: All, 1: Veg, 2: Non-Veg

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

  Future<void> _fetchFoodItems() async {
    // ✅ Use AppConstants.baseUrl
    final Uri url = Uri.parse("${AppConstants.baseUrl}/api/food-items");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _foodItems =
                data.map((item) => FoodItem.fromJson(item)).toList();
            _filterItems(); // Apply initial filter
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Failed to load items: ${response.statusCode}');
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

  // ✅ Uses master list + filtered list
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

  Future<void> _deleteItem(int id) async {
    // ✅ Use AppConstants.baseUrl
    final Uri url =
    Uri.parse("${AppConstants.baseUrl}/api/admin/food-items/$id");
    try {
      final response = await http.delete(url);
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item deleted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        _fetchFoodItems();
      } else {
        throw Exception(
            'Failed to delete item: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Food Items'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isLoading = true;
                _errorMessage = null;
              });
              _fetchFoodItems();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(
            MaterialPageRoute(
              builder: (context) => const AddEditFoodItemPage(),
            ),
          )
              .then((value) {
            if (value == true) {
              _fetchFoodItems();
            }
          });
        },
        child: const Icon(Icons.add, color: Colors.white),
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
                borderRadius: BorderRadius.circular(12.0),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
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
      selected: (_selectedFilterIndex == 1 && isForVeg) ||
          (_selectedFilterIndex == 2 && !isForVeg),
      onSelected: (bool selected) {
        setState(() {
          if (!selected) {
            _selectedFilterIndex = 0;
          } else {
            _selectedFilterIndex = isForVeg ? 1 : 2;
          }
          _filterItems();
        });
      },
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: primaryColor),
      );
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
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
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.0,
        mainAxisSpacing: 12.0,
        childAspectRatio: 0.75,
      ),
      itemCount: _filteredFoodItems.length,
      itemBuilder: (context, index) {
        final item = _filteredFoodItems[index];
        return _buildFoodItemCard(item);
      },
    );
  }

  Widget _buildFoodItemCard(FoodItem item) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0)),
      elevation: 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder:
                  (context, child, progress) {
                return progress == null
                    ? child
                    : const Center(
                  child:
                  CircularProgressIndicator(),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.broken_image,
                  size: 40,
                  color: Colors.grey,
                );
              },
            ),
          ),
          Padding(
            padding:
            const EdgeInsets.all(8.0),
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
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${item.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: Colors.grey[200],
            child: Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.edit,
                    color: Colors.blue,
                    size: 20,
                  ),
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                      MaterialPageRoute(
                        builder: (context) =>
                            AddEditFoodItemPage(
                                foodItem: item),
                      ),
                    )
                        .then((value) {
                      if (value == true) {
                        _fetchFoodItems();
                      }
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: 20,
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder:
                          (BuildContext context) {
                        return AlertDialog(
                          title: const Text(
                              'Confirm Delete'),
                          content: Text(
                            'Are you sure you want to delete ${item.name}?',
                          ),
                          actions: <Widget>[
                            TextButton(
                              child:
                              const Text('Cancel'),
                              onPressed: () =>
                                  Navigator.of(context)
                                      .pop(),
                            ),
                            TextButton(
                              child: const Text(
                                'Delete',
                                style: TextStyle(
                                  color: Colors.red,
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(context)
                                    .pop();
                                _deleteItem(item.id);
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
          )
        ],
      ),
    );
  }

  Widget _buildVegIcon(bool isVeg) {
    return Container(
      padding: const EdgeInsets.all(2),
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
}
