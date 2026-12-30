import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartService extends ChangeNotifier {
  static final CartService instance = CartService._internal();

  CartService._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get discount => 0.0;

  double get shippingCost => _items.isEmpty ? 0.0 : 15.0;

  double get total => subtotal + shippingCost - discount;

  bool isInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  void addToCart(Product product, {int quantity = 1}) {
    final index = _items.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }

    _saveCart();
    notifyListeners();
  }

  void updateQuantity(String productId, int delta) {
    final index = _items.indexWhere((item) => item.product.id == productId);

    if (index >= 0) {
      _items[index].quantity += delta;

      if (_items[index].quantity <= 0) {
        _items.removeAt(index);
      }

      _saveCart();
      notifyListeners();
    }
  }

  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }

  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString('user_cart_data');

      if (cartJson != null && cartJson.isNotEmpty) {
        final List decoded = jsonDecode(cartJson);
        _items.clear();
        for (final item in decoded) {
          if (item['product'] != null) {
            _items.add(
              CartItem(
                product: Product.fromJson(item['product']),
                quantity: item['quantity'] ?? 1,
              ),
            );
          }
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }

  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _items
          .map(
            (item) => {
              'product': {
                'id': item.product.id,
                'productCode': item.product.productCode,
                'name': item.product.name,
                'description': item.product.description,
                'arabicName': item.product.arabicName,
                'arabicDescription': item.product.arabicDescription,
                'coverPictureUrl': item.product.coverPictureUrl,
                'productPictures': item.product.productPictures,
                'price': item.product.price,
                'stock': item.product.stock,
                'weight': item.product.weight,
                'color': item.product.color,
                'rating': item.product.rating,
                'reviewsCount': item.product.reviewsCount,
                'discountPercentage': item.product.discountPercentage,
                'sellerId': item.product.sellerId,
                'categories': item.product.categories,
              },
              'quantity': item.quantity,
            },
          )
          .toList();

      await prefs.setString('user_cart_data', jsonEncode(list));
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }
}
