import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../services/cart_service.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _phoneController = TextEditingController();
  final _couponController = TextEditingController();

  String _selectedPaymentMethod = 'Cash on Delivery';
  double _promoDiscount = 0.0;
  bool _isSubmitting = false;

  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();
    if (code == 'MARKETLY10') {
      final cartSubtotal = CartService.instance.subtotal;
      setState(() {
        _promoDiscount = cartSubtotal * 0.10;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('10% Promo Discount Applied!'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (code.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid coupon code. Try MARKETLY10'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;

    final orderId =
        'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    // Calculate final total
    final cartItems = CartService.instance.items;
    double subtotalOriginal = 0;
    double productDiscounts = 0;

    for (final item in cartItems) {
      subtotalOriginal += item.product.price * item.quantity;
      productDiscounts +=
          (item.product.price * (item.product.discountPercentage / 100)) *
          item.quantity;
    }

    const shipping = 15.0;
    final totalPayable =
        (subtotalOriginal - productDiscounts - _promoDiscount) + shipping;

    CartService.instance.clearCart();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) =>
            OrderSuccessScreen(orderId: orderId, totalAmount: totalPayable),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartItems = CartService.instance.items;

    // Detailed Price Calculations
    double totalOriginalPrice = 0.0;
    double totalProductDiscount = 0.0;

    for (final item in cartItems) {
      final originalItemTotal = item.product.price * item.quantity;
      final discountUnit =
          item.product.price * (item.product.discountPercentage / 100);
      final discountItemTotal = discountUnit * item.quantity;

      totalOriginalPrice += originalItemTotal;
      totalProductDiscount += discountItemTotal;
    }

    final totalDiscountAll = totalProductDiscount + _promoDiscount;
    const shippingFee = 15.0;
    final finalTotalPayable =
        (totalOriginalPrice - totalDiscountAll) + shippingFee;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.softCream,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryDarkOlive,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Checkout & Price Breakdown',
          style: GoogleFonts.crimsonPro(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryDarkOlive,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Order Items Summary Section
                Text(
                  'Order Items (${cartItems.length})',
                  style: GoogleFonts.crimsonPro(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.warmBeige,
                    ),
                  ),
                  child: Column(
                    children: List.generate(cartItems.length, (index) {
                      final item = cartItems[index];
                      final origPrice = item.product.price;
                      final discPct = item.product.discountPercentage;
                      final finalPrice = item.product.discountedPrice;
                      final itemSubtotal = finalPrice * item.quantity;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.quantity}x',
                              style: GoogleFonts.commissioner(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppColors.primaryDarkOlive,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: GoogleFonts.crimsonPro(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? AppColors.darkPrimaryText
                                          : AppColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      if (discPct > 0) ...[
                                        Text(
                                          '\$${origPrice.toStringAsFixed(2)}',
                                          style: GoogleFonts.commissioner(
                                            fontSize: 11,
                                            color: AppColors.secondaryText,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.error,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            '${discPct.toStringAsFixed(0)}% OFF',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Text(
                                        '\$${finalPrice.toStringAsFixed(2)} each',
                                        style: GoogleFonts.commissioner(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.darkPrimaryText
                                              : AppColors.secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '\$${itemSubtotal.toStringAsFixed(2)}',
                              style: GoogleFonts.commissioner(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppColors.warmBeige
                                    : AppColors.primaryDarkOlive,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 24),

                // 2. Shipping Address Section
                Text(
                  'Shipping Address',
                  style: GoogleFonts.crimsonPro(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: _buildInputDecoration(
                    'Street Address',
                    Icons.home_outlined,
                    isDark,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter street address'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityController,
                        decoration: _buildInputDecoration(
                          'City',
                          Icons.location_city_outlined,
                          isDark,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter city'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: _buildInputDecoration(
                          'Phone Number',
                          Icons.phone_outlined,
                          isDark,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter phone'
                            : null,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // 3. Payment Method Section
                Text(
                  'Payment Method',
                  style: GoogleFonts.crimsonPro(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPaymentOption(
                  'Cash on Delivery',
                  Icons.payments_outlined,
                  isDark,
                ),
                const SizedBox(height: 10),
                _buildPaymentOption(
                  'Credit / Debit Card',
                  Icons.credit_card_outlined,
                  isDark,
                ),

                const SizedBox(height: 24),

                // 4. Promo Code
                Text(
                  'Promo Code',
                  style: GoogleFonts.crimsonPro(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponController,
                        decoration: _buildInputDecoration(
                          'Enter Promo (e.g. MARKETLY10)',
                          Icons.local_offer_outlined,
                          isDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _applyCoupon,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(90, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // 5. Complete Price Breakdown Card
                Text(
                  'Payment Summary',
                  style: GoogleFonts.crimsonPro(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkSurfaceHigh
                          : AppColors.warmBeige,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildPriceRow(
                        'Original Subtotal',
                        '\$${totalOriginalPrice.toStringAsFixed(2)}',
                        isDark,
                      ),
                      if (totalProductDiscount > 0) ...[
                        const SizedBox(height: 8),
                        _buildPriceRow(
                          'Product Discounts',
                          '-\$${totalProductDiscount.toStringAsFixed(2)}',
                          isDark,
                          color: AppColors.success,
                        ),
                      ],
                      if (_promoDiscount > 0) ...[
                        const SizedBox(height: 8),
                        _buildPriceRow(
                          'Promo Code (10%)',
                          '-\$${_promoDiscount.toStringAsFixed(2)}',
                          isDark,
                          color: AppColors.success,
                        ),
                      ],
                      const SizedBox(height: 8),
                      _buildPriceRow(
                        'Shipping Fee',
                        '\$${shippingFee.toStringAsFixed(2)}',
                        isDark,
                      ),
                      const Divider(height: 24),
                      _buildPriceRow(
                        'Total Amount Payable',
                        '\$${finalTotalPayable.toStringAsFixed(2)}',
                        isDark,
                        isBold: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitOrder,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Place Order (\$${finalTotalPayable.toStringAsFixed(2)})',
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
      ),
    );
  }

  Widget _buildPaymentOption(String title, IconData icon, bool isDark) {
    final isSelected = _selectedPaymentMethod == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryDarkOlive
                : isDark
                ? AppColors.darkSurfaceHigh
                : AppColors.warmBeige,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.primaryDarkOlive
                  : AppColors.secondaryOlive,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: GoogleFonts.commissioner(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isDark
                    ? AppColors.darkPrimaryText
                    : AppColors.primaryText,
              ),
            ),
            const Spacer(),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected
                  ? AppColors.primaryDarkOlive
                  : AppColors.secondaryOlive,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(
    String label,
    String val,
    bool isDark, {
    bool isBold = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.commissioner(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
          ),
        ),
        Text(
          val,
          style: GoogleFonts.commissioner(
            fontSize: isBold ? 18 : 14,
            fontWeight: FontWeight.bold,
            color:
                color ??
                (isDark ? AppColors.warmBeige : AppColors.primaryDarkOlive),
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(
    String hint,
    IconData icon,
    bool isDark,
  ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.secondaryOlive),
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : AppColors.pureWhite,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
