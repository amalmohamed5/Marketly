import 'package:flutter_test/flutter_test.dart';
import 'package:marketly/models/product_model.dart';
import 'package:marketly/models/category_model.dart';
import 'package:marketly/services/cart_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  test('Product model calculates discounted price correctly', () {
    final product = Product(
      id: '1',
      productCode: 'P1',
      name: 'Test Product',
      description: 'Test Description',
      arabicName: 'منتج تجريبي',
      arabicDescription: 'وصف تجريبي',
      coverPictureUrl: 'https://example.com/img.jpg',
      productPictures: [],
      price: 100.0,
      stock: 5,
      weight: 1.0,
      color: 'Red',
      rating: 4.5,
      reviewsCount: 10,
      discountPercentage: 20.0,
      sellerId: 's1',
      categories: ['Category 1'],
    );

    expect(product.discountedPrice, 80.0);
    expect(product.isInStock, isTrue);
  });

  test('CartService calculates totals correctly', () {
    final product = Product(
      id: '1',
      productCode: 'P1',
      name: 'Test Product',
      description: 'Test Description',
      arabicName: 'منتج تجريبي',
      arabicDescription: 'وصف تجريبي',
      coverPictureUrl: 'https://example.com/img.jpg',
      productPictures: [],
      price: 100.0,
      stock: 5,
      weight: 1.0,
      color: 'Red',
      rating: 4.5,
      reviewsCount: 10,
      discountPercentage: 0.0,
      sellerId: 's1',
      categories: [],
    );

    CartService.instance.clearCart();
    CartService.instance.addToCart(product, quantity: 2);

    expect(CartService.instance.itemCount, 2);
    expect(CartService.instance.subtotal, 200.0);
    expect(CartService.instance.total, 215.0); // 200 + 15 shipping
  });
}
