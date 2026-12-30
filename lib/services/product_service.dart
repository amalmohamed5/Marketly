import 'dart:convert';

import 'package:flutter/foundation.dart' hide Category;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';

class ProductService {
  static const String dummyJsonBaseUrl = 'https://dummyjson.com';
  static const String marketlyBaseUrl = 'https://accessories-eshop.runasp.net';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('accessToken');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      return {'Accept': 'application/json', 'Content-Type': 'application/json'};
    }
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // =========================
  // CATALOG: DUMMYJSON APIs
  // =========================

  Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int pageSize = 10,
    String? category,
    String? searchTerm,
  }) async {
    final skip = (page - 1) * pageSize;

    Uri uri;
    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      uri = Uri.parse(
        '$dummyJsonBaseUrl/products/search?q=${Uri.encodeComponent(searchTerm.trim())}&limit=$pageSize&skip=$skip',
      );
    } else if (category != null &&
        category.trim().isNotEmpty &&
        category != 'All') {
      final slug = category.trim().toLowerCase().replaceAll(' ', '-');
      uri = Uri.parse(
        '$dummyJsonBaseUrl/products/category/${Uri.encodeComponent(slug)}?limit=$pageSize&skip=$skip',
      );
    } else {
      uri = Uri.parse('$dummyJsonBaseUrl/products?limit=$pageSize&skip=$skip');
    }

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rawProducts = data['products'] as List? ?? [];
        final total = (data['total'] ?? rawProducts.length) as int;

        final items = rawProducts
            .map((item) => Product.fromJson(item))
            .toList();
        final hasNextPage = (page * pageSize) < total;

        return {
          'items': items,
          'page': page,
          'pageSize': pageSize,
          'totalCount': total,
          'hasNextPage': hasNextPage,
          'hasPreviousPage': page > 1,
        };
      }

      throw Exception('Failed to load products: ${response.statusCode}');
    } catch (e) {
      debugPrint('PRODUCTS ERROR: $e');
      rethrow;
    }
  }

  Future<List<Category>> getCategories() async {
    final uri = Uri.parse('$dummyJsonBaseUrl/products/categories');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          final rawCategories = data
              .map((item) => Category.fromJson(item))
              .toList();

          // Fetch products batch to map category thumbnails from real DummyJSON products
          try {
            final prodRes = await http
                .get(Uri.parse('$dummyJsonBaseUrl/products?limit=100'))
                .timeout(const Duration(seconds: 10));

            if (prodRes.statusCode == 200) {
              final prodData = jsonDecode(prodRes.body);
              final products = prodData['products'] as List? ?? [];

              final categoryThumbnails = <String, String>{};
              for (final p in products) {
                final catSlug = p['category']?.toString().toLowerCase().trim();
                final thumb =
                    p['thumbnail']?.toString() ??
                    (p['images'] != null && (p['images'] as List).isNotEmpty
                        ? p['images'].first.toString()
                        : '');
                if (catSlug != null &&
                    thumb.isNotEmpty &&
                    !categoryThumbnails.containsKey(catSlug)) {
                  categoryThumbnails[catSlug] = thumb;
                }
              }

              // Fetch missing category thumbnails in parallel
              final missingCategories = rawCategories
                  .where(
                    (c) => !categoryThumbnails.containsKey(
                      c.slug.toLowerCase().trim(),
                    ),
                  )
                  .toList();

              if (missingCategories.isNotEmpty) {
                await Future.wait(
                  missingCategories.map((c) async {
                    try {
                      final r = await http
                          .get(
                            Uri.parse(
                              '$dummyJsonBaseUrl/products/category/${c.slug}?limit=1',
                            ),
                          )
                          .timeout(const Duration(seconds: 5));
                      if (r.statusCode == 200) {
                        final d = jsonDecode(r.body);
                        final prods = d['products'] as List?;
                        if (prods != null && prods.isNotEmpty) {
                          final t = prods.first['thumbnail']?.toString() ?? '';
                          if (t.isNotEmpty) {
                            categoryThumbnails[c.slug.toLowerCase().trim()] = t;
                          }
                        }
                      }
                    } catch (_) {}
                  }),
                );
              }

              // Attach thumbnails to category objects
              return rawCategories.map((cat) {
                final thumb =
                    categoryThumbnails[cat.slug.toLowerCase().trim()] ??
                    cat.coverPictureUrl;
                return Category(
                  id: cat.id,
                  name: cat.name,
                  slug: cat.slug,
                  description: cat.description,
                  coverPictureUrl: thumb,
                );
              }).toList();
            }
          } catch (e) {
            debugPrint('Category thumbnails mapping error: $e');
          }

          return rawCategories;
        }
      }

      throw Exception('Failed to load categories: ${response.statusCode}');
    } catch (e) {
      debugPrint('CATEGORIES ERROR: $e');
      rethrow;
    }
  }

  // =========================
  // SELLER: MARKETLY BACKEND APIs
  // =========================

  Future<void> addProduct({
    required String name,
    required String description,
    required String nameArabic,
    required String descriptionArabic,
    required String coverPictureUrl,
    required double price,
    required int stock,
    required double weight,
    required String color,
    required String sellerId,
    required List<String> categories,
  }) async {
    final uri = Uri.parse('$marketlyBaseUrl/api/products');

    final body = {
      'name': name,
      'description': description,
      'nameArabic': nameArabic,
      'descriptionArabic': descriptionArabic,
      'coverPictureUrl': coverPictureUrl,
      'price': price,
      'stock': stock,
      'weight': weight,
      'color': color,
      'sellerId': sellerId,
      'categories': categories,
    };

    try {
      final headers = await _getHeaders();

      final response = await http
          .post(uri, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }

      throw Exception(
        'Failed to add product: ${response.statusCode} - ${response.body}',
      );
    } catch (e) {
      debugPrint('ADD PRODUCT ERROR: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    // If product ID is non-numeric, attempt Marketly backend deletion
    if (int.tryParse(productId) == null) {
      final uri = Uri.parse('$marketlyBaseUrl/api/products/$productId');

      try {
        final headers = await _getHeaders();
        final response = await http
            .delete(uri, headers: headers)
            .timeout(const Duration(seconds: 20));
        if (response.statusCode == 200 || response.statusCode == 204) {
          return;
        }
      } catch (e) {
        debugPrint('DELETE PRODUCT ERROR: $e');
      }
    }
  }
}
