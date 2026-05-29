import 'package:flutter/material.dart';

class AppConstants {
  // Firestore Collections
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';

  // Product Categories
  static const List<String> categories = [
    'Dresses',
    'Tops',
    'Kurtis',
    'Pants',
    'Accessories',
  ];

  // Product Sizes
  static const List<String> sizes = ['XS', 'S', 'M', 'L', 'XL'];

  // Payment Methods
  static const List<String> paymentMethods = [
    'Credit Card',
    'Debit Card',
    'Cash on Delivery',
    'Digital Wallet',
  ];

  // Order Status
  static const Map<String, Color> orderStatusColors = {
    'Pending': Colors.orange,
    'Processing': Colors.blue,
    'Shipped': Colors.purple,
    'Delivered': Colors.green,
    'Cancelled': Colors.red,
  };

  // App Strings
  static const String appName = 'Lanka Fashion';
  static const String tagline = 'Timeless Elegance for Women';

  // Shared Preferences Keys
  static const String cartKey = 'cart_data';
  static const String userPrefsKey = 'user_preferences';
}
