import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/product.dart';
import '../models/order.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Product Operations
  Stream<List<Product>> getProducts() {
    return _db.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Stream<List<Product>> getProductsByCategory(String category) {
    if (category == 'All' || category == 'All Items') {
      return getProducts();
    }
    return _db
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<Product?> getProductById(String productId) async {
    try {
      final doc = await _db.collection('products').doc(productId).get();
      if (doc.exists && doc.data() != null) {
        return Product.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Order Operations
  Future<bool> placeOrder(Map<String, dynamic> orderData) async {
    try {
      await _db.collection('orders').add(orderData);
      return true;
    } catch (e) {
      return false;
    }
  }

  Stream<List<Order>> getOrderHistory(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) {
        return Order.fromMap(doc.data(), doc.id);
      }).toList();
      // Sort in-memory if query index isn't ready yet
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  // Wishlist Operations
  Future<void> addToWishlist(String userId, String productId) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('wishlist')
          .doc(productId)
          .set({
        'productId': productId,
        'addedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('wishlist')
          .doc(productId)
          .delete();
    } catch (e) {
      // Silently fail
    }
  }

  Future<bool> isInWishlist(String userId, String productId) async {
    try {
      final doc = await _db
          .collection('users')
          .doc(userId)
          .collection('wishlist')
          .doc(productId)
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  Stream<List<String>> getWishlistProductIds(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.id).toList();
    });
  }

  Stream<List<Product>> getWishlistProducts(String userId) {
    return getWishlistProductIds(userId).asyncMap((productIds) async {
      if (productIds.isEmpty) return <Product>[];
      final List<Product> products = [];
      // Firestore 'whereIn' max is 10, batch if needed
      for (int i = 0; i < productIds.length; i += 10) {
        final batch = productIds.sublist(
            i, i + 10 > productIds.length ? productIds.length : i + 10);
        final snapshot = await _db
            .collection('products')
            .where(FieldPath.documentId, whereIn: batch)
            .get();
        products.addAll(
            snapshot.docs.map((doc) => Product.fromMap(doc.data(), doc.id)));
      }
      return products;
    });
  }
}
