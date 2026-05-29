import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';

class CartService {
  static const String _cartKey = 'shopping_cart';
  final SharedPreferences? _prefs;

  CartService(this._prefs);

  Future<List<CartItem>> getCartItems() async {
    if (_prefs == null) return [];

    String? cartData = _prefs!.getString(_cartKey);
    if (cartData == null) return [];

    List<dynamic> decoded = json.decode(cartData);
    return decoded.map((item) => CartItem.fromMap(item)).toList();
  }

  Future<void> saveCartItems(List<CartItem> items) async {
    if (_prefs == null) return;

    List<Map<String, dynamic>> cartMap =
        items.map((item) => item.toMap()).toList();
    await _prefs!.setString(_cartKey, json.encode(cartMap));
  }

  Future<void> addToCart(CartItem item) async {
    List<CartItem> items = await getCartItems();

    var existingIndex = items.indexWhere(
      (i) =>
          i.productId == item.productId &&
          i.size == item.size &&
          i.color == item.color,
    );

    if (existingIndex != -1) {
      items[existingIndex].quantity += item.quantity;
    } else {
      items.add(item);
    }

    await saveCartItems(items);
  }

  Future<void> removeFromCart(
      String productId, String size, String color) async {
    List<CartItem> items = await getCartItems();
    items.removeWhere(
      (item) =>
          item.productId == productId &&
          item.size == size &&
          item.color == color,
    );
    await saveCartItems(items);
  }

  Future<void> updateQuantity(
      String productId, String size, String color, int quantity) async {
    List<CartItem> items = await getCartItems();
    var index = items.indexWhere(
      (item) =>
          item.productId == productId &&
          item.size == size &&
          item.color == color,
    );

    if (index != -1) {
      if (quantity <= 0) {
        items.removeAt(index);
      } else {
        items[index].quantity = quantity;
      }
      await saveCartItems(items);
    }
  }

  Future<void> clearCart() async {
    await saveCartItems([]);
  }

  Future<double> getTotalAmount() async {
    List<CartItem> items = await getCartItems();
    return items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);
  }
}
