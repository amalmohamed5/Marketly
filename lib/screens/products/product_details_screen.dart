import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/product_model.dart';
import '../../services/cart_service.dart';
import '../../services/favorites_service.dart';
import '../../services/product_service.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  int _selectedImageIndex = 0;
  bool _isDeleting = false;

  List<String> get _allImages {
    final list = <String>[];
    if (widget.product.coverPictureUrl.isNotEmpty) {
      list.add(widget.product.coverPictureUrl);
    }
    for (final pic in widget.product.productPictures) {
      if (pic.isNotEmpty && !list.contains(pic)) {
        list.add(pic);
      }
    }
    return list;
  }

  Future<void> _deleteProduct() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Product',
          style: GoogleFonts.crimsonPro(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete "${widget.product.name}"?',
          style: GoogleFonts.commissioner(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await ProductService().deleteProduct(widget.product.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product deleted successfully.'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context, true); // return true to indicate deletion
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final images = _allImages;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.softCream,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Image Header with overlay buttons
                    Stack(
                      children: [
                        Container(
                          height: 320,
                          width: double.infinity,
                          color: isDark
                              ? AppColors.darkSurface
                              : AppColors.warmBeige,
                          child: images.isNotEmpty
                              ? Image.network(
                                  images[_selectedImageIndex],
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _buildPlaceholder(),
                                )
                              : _buildPlaceholder(),
                        ),
                        // Back Button
                        Positioned(
                          top: 16,
                          left: 16,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new,
                                color: AppColors.primaryDarkOlive,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        // Favorite & Delete Buttons
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Row(
                            children: [
                              ListenableBuilder(
                                listenable: FavoritesService.instance,
                                builder: (context, _) {
                                  final isFav = FavoritesService.instance
                                      .isFavorite(widget.product.id);
                                  return GestureDetector(
                                    onTap: () {
                                      FavoritesService.instance.toggleFavorite(
                                        widget.product,
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isFav
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: isFav
                                            ? AppColors.error
                                            : AppColors.primaryDarkOlive,
                                        size: 20,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: _isDeleting ? null : _deleteProduct,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: _isDeleting
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.delete_outline,
                                          color: AppColors.error,
                                          size: 20,
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Image thumbnails if multiple
                    if (images.length > 1) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 60,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: images.length,
                          itemBuilder: (context, index) {
                            final isSelected = index == _selectedImageIndex;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedImageIndex = index;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                width: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryDarkOlive
                                        : AppColors.warmBeige,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.network(
                                  images[index],
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _buildPlaceholder(),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Product Details Content
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Badge
                          if (widget.product.categories.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurfaceHigh
                                    : AppColors.warmBeige,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                widget.product.categories.first,
                                style: GoogleFonts.commissioner(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.warmBeige
                                      : AppColors.primaryDarkOlive,
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),

                          // Product Name
                          Text(
                            widget.product.name,
                            style: GoogleFonts.crimsonPro(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.darkPrimaryText
                                  : AppColors.primaryText,
                            ),
                          ),
                          if (widget.product.arabicName.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              widget.product.arabicName,
                              style: GoogleFonts.commissioner(
                                fontSize: 16,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],

                          const SizedBox(height: 14),

                          // Price & Discount Row
                          Row(
                            children: [
                              Text(
                                '\$${widget.product.discountedPrice.toStringAsFixed(2)}',
                                style: GoogleFonts.commissioner(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.warmBeige
                                      : AppColors.primaryDarkOlive,
                                ),
                              ),
                              if (widget.product.discountPercentage > 0) ...[
                                const SizedBox(width: 10),
                                Text(
                                  '\$${widget.product.price.toStringAsFixed(2)}',
                                  style: GoogleFonts.commissioner(
                                    fontSize: 16,
                                    color: AppColors.secondaryText,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.error,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${widget.product.discountPercentage.toStringAsFixed(0)}% OFF',
                                    style: GoogleFonts.commissioner(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              // Stock Status
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (widget.product.stock > 0
                                              ? AppColors.success
                                              : AppColors.error)
                                          .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  widget.product.stock > 0
                                      ? 'In Stock (${widget.product.stock})'
                                      : 'Out of Stock',
                                  style: GoogleFonts.commissioner(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: widget.product.stock > 0
                                        ? AppColors.success
                                        : AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Attributes (Color, Weight, Rating)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurface
                                  : AppColors.pureWhite,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkSurfaceHigh
                                    : AppColors.warmBeige,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildAttributeItem(
                                  'Color',
                                  widget.product.color.isEmpty
                                      ? 'N/A'
                                      : widget.product.color,
                                  isDark,
                                ),
                                _buildAttributeItem(
                                  'Weight',
                                  '${widget.product.weight} kg',
                                  isDark,
                                ),
                                _buildAttributeItem(
                                  'Rating',
                                  '${widget.product.rating.toStringAsFixed(1)} ★',
                                  isDark,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Description
                          Text(
                            'Description',
                            style: GoogleFonts.crimsonPro(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.darkPrimaryText
                                  : AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.product.description.isEmpty
                                ? 'No description available for this product.'
                                : widget.product.description,
                            style: GoogleFonts.commissioner(
                              fontSize: 14,
                              height: 1.5,
                              color: isDark
                                  ? AppColors.darkPrimaryText
                                  : AppColors.secondaryText,
                            ),
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Add To Cart & Quantity Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? AppColors.darkSurfaceHigh
                        : AppColors.warmBeige,
                  ),
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Quantity Selector
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceHigh
                            : AppColors.softCream,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _quantity > 1
                                ? () {
                                    setState(() {
                                      _quantity--;
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          Text(
                            '$_quantity',
                            style: GoogleFonts.commissioner(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: _quantity < widget.product.stock
                                ? () {
                                    setState(() {
                                      _quantity++;
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Add To Cart Button
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: widget.product.stock <= 0
                              ? null
                              : () {
                                  CartService.instance.addToCart(
                                    widget.product,
                                    quantity: _quantity,
                                  );

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Added ${widget.product.name} to Cart!',
                                      ),
                                      backgroundColor: AppColors.success,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                          child: Text(
                            widget.product.stock > 0
                                ? 'Add to Cart'
                                : 'Out of Stock',
                            style: GoogleFonts.commissioner(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.warmBeige,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 50,
          color: AppColors.secondaryOlive,
        ),
      ),
    );
  }

  Widget _buildAttributeItem(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.commissioner(
            fontSize: 11,
            color: AppColors.secondaryText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.commissioner(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
          ),
        ),
      ],
    );
  }
}
