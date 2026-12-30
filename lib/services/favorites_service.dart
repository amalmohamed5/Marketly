import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

class FavoritesService extends ChangeNotifier {
  static final FavoritesService instance = FavoritesService._internal();

  FavoritesService._internal();

  final List<Product> _favoriteProducts = [];

  List<Product> get favoriteProducts => List.unmodifiable(_favoriteProducts);

  bool isFavorite(String productId) {
    return _favoriteProducts.any((product) => product.id == productId);
  }

  void toggleFavorite(Product product) {
    final index = _favoriteProducts.indexWhere((p) => p.id == product.id);

    if (index >= 0) {
      _favoriteProducts.removeAt(index);
    } else {
      _favoriteProducts.add(product);
    }

    _saveFavorites();
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favJson = prefs.getString('user_favorites_data');

      if (favJson != null && favJson.isNotEmpty) {
        final List decoded = jsonDecode(favJson);
        _favoriteProducts.clear();
        for (final item in decoded) {
          _favoriteProducts.add(Product.fromJson(item));
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _favoriteProducts
          .map(
            (p) => {
              'id': p.id,
              'productCode': p.productCode,
              'name': p.name,
              'description': p.description,
              'arabicName': p.arabicName,
              'arabicDescription': p.arabicDescription,
              'coverPictureUrl': p.coverPictureUrl,
              'productPictures': p.productPictures,
              'price': p.price,
              'stock': p.stock,
              'weight': p.weight,
              'color': p.color,
              'rating': p.rating,
              'reviewsCount': p.reviewsCount,
              'discountPercentage': p.discountPercentage,
              'sellerId': p.sellerId,
              'categories': p.categories,
            },
          )
          .toList();

      await prefs.setString('user_favorites_data', jsonEncode(list));
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }
}
