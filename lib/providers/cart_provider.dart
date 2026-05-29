import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  late CartService _cartService;

  CartProvider() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _cartService = CartService(prefs);
    _items = await _cartService.getCartItems();
    notifyListeners();
  }

  List<CartItem> get items => _items;
  int get itemCount => _items.length;
  double get totalAmount => _items.fold(0, (sum, item) => sum + item.totalPrice);

  Future<void> addToCart(CartItem item) async {
    await _cartService.addToCart(item);
    _items = await _cartService.getCartItems();
    notifyListeners();
  }

  Future<void> removeFromCart(String productId, String size, String color) async {
    await _cartService.removeFromCart(productId, size, color);
    _items = await _cartService.getCartItems();
    notifyListeners();
  }

  Future<void> updateQuantity(String productId, String size, String color, int quantity) async {
    await _cartService.updateQuantity(productId, size, color, quantity);
    _items = await _cartService.getCartItems();
    notifyListeners();
  }

  Future<void> clearCart() async {
    await _cartService.clearCart();
    _items = [];
    notifyListeners();
  }
}