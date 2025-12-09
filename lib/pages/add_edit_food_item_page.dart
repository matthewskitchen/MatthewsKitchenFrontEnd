import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:barakah_bites_app/constants.dart';

import 'home_page.dart'; // ✅ Import to get the FoodItem model

class AddEditFoodItemPage extends StatefulWidget {
  final FoodItem? foodItem;

  const AddEditFoodItemPage({super.key, this.foodItem});

  @override
  State<AddEditFoodItemPage> createState() => _AddEditFoodItemPageState();
}

class _AddEditFoodItemPageState extends State<AddEditFoodItemPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isVeg = false;
  bool _isLoading = false;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _inventoryController = TextEditingController(); // Added controller

  bool get _isEditMode => widget.foodItem != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final item = widget.foodItem!;
      _nameController.text = item.name;
      _descriptionController.text = item.description;
      _priceController.text = item.price.toString();
      _imageUrlController.text = item.imageUrl;
      _inventoryController.text = item.inventory.toString(); // Set initial value
      _isVeg = item.isVeg;
    }
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    // ✅ url is a Uri, built from AppConstants.baseUrl
    final Uri url = _isEditMode
        ? Uri.parse("${AppConstants.baseUrl}/api/admin/food-items/${widget.foodItem!.id}")
        : Uri.parse("${AppConstants.baseUrl}/api/admin/food-items");

    final body = jsonEncode({
      'id': _isEditMode ? widget.foodItem!.id : null,
      'name': _nameController.text,
      'description': _descriptionController.text,
      'price': double.parse(_priceController.text),
      'imageUrl': _imageUrlController.text,
      'veg': _isVeg ? 'Y' : 'N',
      'inventory': int.parse(_inventoryController.text), // Added inventory
    });

    try {
      // ✅ use `url` directly, no Uri.parse(url)
      final response = _isEditMode
          ? await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      )
          : await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      } else {
        throw Exception('Failed to save item: ${response.body}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _inventoryController.dispose(); // Dispose controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Food Item' : 'Add New Food Item'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextFormField(
                  _nameController,
                  'Name',
                  'Please enter a name',
                ),
                _buildTextFormField(
                  _descriptionController,
                  'Description',
                  'Please enter a description',
                ),
                _buildTextFormField(
                  _priceController,
                  'Price',
                  'Please enter a price',
                  keyboardType: TextInputType.number,
                ),
                _buildTextFormField(
                  _inventoryController,
                  'Inventory',
                  'Please enter inventory count',
                  keyboardType: TextInputType.number,
                ), // Added field
                _buildTextFormField(
                  _imageUrlController,
                  'Image URL',
                  'Please enter an image URL',
                ),
                SwitchListTile(
                  title: const Text('Vegetarian'),
                  value: _isVeg,
                  onChanged: (bool value) {
                    setState(() => _isVeg = value);
                  },
                  activeThumbColor: Colors.green,
                  secondary: Icon(
                    _isVeg ? Icons.eco : Icons.no_food,
                    color: _isVeg ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'Save Item',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField(
      TextEditingController controller,
      String label,
      String validationMsg, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return validationMsg;
          }
          return null;
        },
      ),
    );
  }
}
