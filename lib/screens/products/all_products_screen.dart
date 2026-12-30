import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/cart_service.dart';
import '../../services/favorites_service.dart';
import '../../services/product_service.dart';
import 'product_details_screen.dart';

class AllProductsScreen extends StatefulWidget {
  final String? initialCategory;

  const AllProductsScreen({super.key, this.initialCategory});

  @override
  State<AllProductsScreen> createState() => _AllProductsScreenState();
}

class _AllProductsScreenState extends State<AllProductsScreen> {
  final ProductService _productService = ProductService();

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Product> _products = [];
  List<Category> _categories = [];

  String? _selectedCategory;
  String _sortBy = 'default'; // 'default', 'price_asc', 'price_desc', 'rating'

  int _currentPage = 1;
  final int _pageSize = 10;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasNextPage = false;
  String? _errorMessage;

  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final categories = await _productService.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
        });
      }
    } catch (_) {}

    _fetchProducts();
  }

  Future<void> _fetchProducts({bool loadMore = false}) async {
    if (_isLoadingMore) return;
    if (loadMore && (!_hasNextPage || _isLoading)) return;

    if (loadMore) {
      setState(() {
        _isLoadingMore = true;
      });
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _currentPage = 1;
      });
    }

    try {
      final result = await _productService.getProducts(
        page: loadMore ? _currentPage + 1 : 1,
        pageSize: _pageSize,
        category: _selectedCategory,
        searchTerm: _searchController.text.trim(),
      );

      if (!mounted) return;

      var items = result['items'] as List<Product>;

      // Apply client-side sorting if needed
      if (_sortBy == 'price_asc') {
        items.sort((a, b) => a.discountedPrice.compareTo(b.discountedPrice));
      } else if (_sortBy == 'price_desc') {
        items.sort((a, b) => b.discountedPrice.compareTo(a.discountedPrice));
      } else if (_sortBy == 'rating') {
        items.sort((a, b) => b.rating.compareTo(a.rating));
      }

      setState(() {
        if (loadMore) {
          _products.addAll(items);
          _currentPage++;
        } else {
          _products = items;
          _currentPage = 1;
        }
        _hasNextPage = result['hasNextPage'] as bool? ?? false;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 250) {
      _fetchProducts(loadMore: true);
    }
  }

  void _onSearchChanged(String val) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _fetchProducts();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          'All Products',
          style: GoogleFonts.crimsonPro(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryDarkOlive,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(
              Icons.sort,
              color: isDark
                  ? AppColors.darkPrimaryText
                  : AppColors.primaryDarkOlive,
            ),
            onSelected: (val) {
              setState(() {
                _sortBy = val;
              });
              _fetchProducts();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'default',
                child: Text('Default Order'),
              ),
              const PopupMenuItem(
                value: 'price_asc',
                child: Text('Price: Low to High'),
              ),
              const PopupMenuItem(
                value: 'price_desc',
                child: Text('Price: High to Low'),
              ),
              const PopupMenuItem(
                value: 'rating',
                child: Text('Highest Rated'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkSurfaceHigh
                        : AppColors.warmBeige,
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    hintStyle: GoogleFonts.commissioner(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.secondaryOlive,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              _fetchProducts();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            // Horizontal Category Chips
            if (_categories.isNotEmpty)
              SizedBox(
                height: 44,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length + 1,
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final catName = isAll ? null : _categories[index - 1].name;
                    final isSelected = _selectedCategory == catName;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = catName;
                        });
                        _fetchProducts();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(
                          right: 8,
                          top: 4,
                          bottom: 4,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryDarkOlive
                              : isDark
                              ? AppColors.darkSurface
                              : AppColors.warmBeige,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isAll ? 'All' : _categories[index - 1].name,
                          style: GoogleFonts.commissioner(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? AppColors.warmBeige
                                : isDark
                                ? AppColors.darkPrimaryText
                                : AppColors.primaryDarkOlive,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 8),

            // Products Grid
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryDarkOlive,
                      ),
                    )
                  : _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_errorMessage!),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => _fetchProducts(),
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    )
                  : _products.isEmpty
                  ? Center(
                      child: Text(
                        'No products found.',
                        style: GoogleFonts.commissioner(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    )
                  : GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      itemCount: _products.length + (_isLoadingMore ? 1 : 0),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.58,
                          ),
                      itemBuilder: (context, index) {
                        if (index >= _products.length) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryDarkOlive,
                            ),
                          );
                        }
                        return _buildProductCard(_products[index], isDark);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product, bool isDark) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
        if (result == true) {
          _fetchProducts(); // Refresh if product was deleted
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkSurfaceHigh : AppColors.warmBeige,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: product.coverPictureUrl.isNotEmpty
                        ? Image.network(
                            product.coverPictureUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _imagePlaceholder(),
                          )
                        : _imagePlaceholder(),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: ListenableBuilder(
                      listenable: FavoritesService.instance,
                      builder: (context, _) {
                        final isFav = FavoritesService.instance.isFavorite(
                          product.id,
                        );
                        return GestureDetector(
                          onTap: () {
                            FavoritesService.instance.toggleFavorite(product);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav
                                  ? AppColors.error
                                  : AppColors.primaryDarkOlive,
                              size: 18,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.crimsonPro(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkPrimaryText
                            : AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${product.discountedPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.commissioner(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.warmBeige
                            : AppColors.primaryDarkOlive,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 32,
                      child: ElevatedButton(
                        onPressed: product.stock <= 0
                            ? null
                            : () {
                                CartService.instance.addToCart(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Added ${product.name} to Cart',
                                    ),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                        ),
                        child: Text(
                          product.stock > 0 ? 'Add to Cart' : 'Out of Stock',
                          style: GoogleFonts.commissioner(fontSize: 11),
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

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.warmBeige,
      child: const Center(
        child: Icon(Icons.image_outlined, color: AppColors.secondaryOlive),
      ),
    );
  }
}
