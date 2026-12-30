import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../services/cart_service.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.softCream,
      appBar: AppBar(
        title: Text(
          'My Cart',
          style: GoogleFonts.crimsonPro(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryDarkOlive,
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          ListenableBuilder(
            listenable: CartService.instance,
            builder: (context, _) {
              if (CartService.instance.items.isEmpty)
                return const SizedBox.shrink();
              return TextButton(
                onPressed: () {
                  CartService.instance.clearCart();
                },
                child: Text(
                  'Clear All',
                  style: GoogleFonts.commissioner(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: CartService.instance,
          builder: (context, _) {
            final items = CartService.instance.items;

            if (items.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurface
                              : AppColors.warmBeige,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          size: 54,
                          color: AppColors.primaryDarkOlive,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Your Cart is Empty',
                        style: GoogleFonts.crimsonPro(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkPrimaryText
                              : AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Explore our products and find something you love!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.commissioner(
                          fontSize: 14,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurface
                              : AppColors.pureWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.warmBeige,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Thumbnail
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: isDark
                                    ? AppColors.darkSurfaceHigh
                                    : AppColors.warmBeige,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: item.product.coverPictureUrl.isNotEmpty
                                  ? Image.network(
                                      item.product.coverPictureUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.image_outlined,
                                        color: AppColors.secondaryOlive,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.image_outlined,
                                      color: AppColors.secondaryOlive,
                                    ),
                            ),
                            const SizedBox(width: 14),

                            // Info & Quantity
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.crimsonPro(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? AppColors.darkPrimaryText
                                          : AppColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${item.product.discountedPrice.toStringAsFixed(2)}',
                                    style: GoogleFonts.commissioner(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? AppColors.warmBeige
                                          : AppColors.primaryDarkOlive,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      // Quantity controls
                                      Container(
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.darkSurfaceHigh
                                              : AppColors.softCream,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                CartService.instance
                                                    .updateQuantity(
                                                      item.product.id,
                                                      -1,
                                                    );
                                              },
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),
                                                child: Icon(
                                                  Icons.remove,
                                                  size: 16,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${item.quantity}',
                                              style: GoogleFonts.commissioner(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                CartService.instance
                                                    .updateQuantity(
                                                      item.product.id,
                                                      1,
                                                    );
                                              },
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),
                                                child: Icon(
                                                  Icons.add,
                                                  size: 16,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Spacer(),
                                      // Remove Item
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: AppColors.error,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          CartService.instance.removeFromCart(
                                            item.product.id,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Order Summary Footer
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.warmBeige,
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          'Subtotal',
                          '\$${CartService.instance.subtotal.toStringAsFixed(2)}',
                          isDark,
                        ),
                        const SizedBox(height: 8),
                        _buildSummaryRow(
                          'Shipping',
                          '\$${CartService.instance.shippingCost.toStringAsFixed(2)}',
                          isDark,
                        ),
                        const Divider(height: 24),
                        _buildSummaryRow(
                          'Total',
                          '\$${CartService.instance.total.toStringAsFixed(2)}',
                          isDark,
                          isTotal: true,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CheckoutScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'Proceed to Checkout',
                              style: GoogleFonts.commissioner(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String amount,
    bool isDark, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.commissioner(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
          ),
        ),
        Text(
          amount,
          style: GoogleFonts.commissioner(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isTotal
                ? isDark
                      ? AppColors.warmBeige
                      : AppColors.primaryDarkOlive
                : isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryText,
          ),
        ),
      ],
    );
  }
}
