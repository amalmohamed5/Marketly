import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../services/cart_service.dart';
import '../../services/favorites_service.dart';
import '../../services/product_service.dart';
import '../favorites/favorites_screen.dart';
import '../products/all_products_screen.dart';
import '../products/product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductService productService = ProductService();

  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<Product> products = [];
  List<Category> categories = [];

  int selectedCategory = 0;

  int currentPage = 1;
  final int pageSize = 10;

  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasNextPage = false;
  bool isLoadingCategories = true;

  String? errorMessage;
  Timer? searchDebounce;

  @override
  void initState() {
    super.initState();

    scrollController.addListener(_onScroll);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      isLoading = true;
      isLoadingCategories = true;
      errorMessage = null;
    });

    try {
      final loadedCategories = await productService.getCategories();

      if (!mounted) return;

      setState(() {
        categories = loadedCategories;
        isLoadingCategories = false;
      });
    } catch (e) {
      debugPrint('CATEGORIES ERROR: $e');

      if (!mounted) return;

      setState(() {
        categories = [];
        isLoadingCategories = false;
      });
    }

    await _loadProducts();
  }

  Future<void> _loadProducts({bool loadMore = false}) async {
    if (isLoadingMore) return;

    if (loadMore && (isLoading || !hasNextPage)) return;

    if (loadMore) {
      setState(() {
        isLoadingMore = true;
      });
    } else {
      setState(() {
        isLoading = true;
        errorMessage = null;
        currentPage = 1;
        hasNextPage = false;
      });
    }

    try {
      final selectedCatSlug = selectedCategory == 0
          ? null
          : (categories[selectedCategory - 1].slug.isNotEmpty
                ? categories[selectedCategory - 1].slug
                : categories[selectedCategory - 1].name);

      final result = await productService.getProducts(
        page: loadMore ? currentPage + 1 : 1,
        pageSize: pageSize,
        category: selectedCatSlug,
        searchTerm: searchController.text.trim(),
      );

      if (!mounted) return;

      final newProducts = result['items'] as List<Product>;

      setState(() {
        if (loadMore) {
          products.addAll(newProducts);
          currentPage++;
        } else {
          products = newProducts;
          currentPage = 1;
        }

        hasNextPage = result['hasNextPage'] as bool? ?? false;
        isLoading = false;
        isLoadingMore = false;
      });
    } catch (e) {
      debugPrint('PRODUCTS ERROR: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        isLoadingMore = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (isLoading || isLoadingMore) return;

    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 300) {
      _loadProducts(loadMore: true);
    }
  }

  void _onSearchChanged(String value) {
    searchDebounce?.cancel();

    searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _loadProducts();
    });
  }

  void _selectCategory(int index) {
    if (selectedCategory == index) return;

    setState(() {
      selectedCategory = index;
    });

    _loadProducts();
  }

  @override
  void dispose() {
    searchDebounce?.cancel();
    searchController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.softCream,
      body: SafeArea(
        child: CustomScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: _buildHeader(isDark),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildSearchBar(isDark),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: _buildBanner(),
              ),
            ),

            SliverToBoxAdapter(child: _buildCategories(isDark)),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
                child: _buildSectionTitle(isDark),
              ),
            ),

            if (isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryDarkOlive,
                  ),
                ),
              )
            else if (errorMessage != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildError(isDark),
              )
            else if (products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    'No products found.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 16,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return _buildProductCard(products[index], isDark);
                  }, childCount: products.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 18,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.58,
                  ),
                ),
              ),

            if (isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryDarkOlive,
                    ),
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 25)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Row(
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: AppColors.primaryDarkOlive,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.shopping_bag_outlined,
            color: AppColors.warmBeige,
            size: 23,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Marketly',
          style: GoogleFonts.crimsonPro(
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryDarkOlive,
            fontSize: 29,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () {
            if (widget.onNavigateToTab != null) {
              widget.onNavigateToTab!(2); // Switch to Favorites tab
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            }
          },
          icon: Icon(
            Icons.favorite_border,
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryDarkOlive,
            size: 25,
          ),
        ),
        IconButton(
          onPressed: () {
            if (widget.onNavigateToTab != null) {
              widget.onNavigateToTab!(3); // Switch to Cart tab
            }
          },
          icon: Icon(
            Icons.shopping_bag_outlined,
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryDarkOlive,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? AppColors.darkSurfaceHigh : AppColors.warmBeige,
        ),
      ),
      child: TextField(
        controller: searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search products...',
          hintStyle: GoogleFonts.commissioner(
            color: AppColors.secondaryText,
            fontSize: 13,
          ),
          prefixIcon: const Icon(Icons.search, color: AppColors.secondaryOlive),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    _loadProducts();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      height: 165,
      decoration: BoxDecoration(
        color: AppColors.primaryDarkOlive,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -10,
            bottom: -10,
            child: Image.network(
              'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
              width: 180,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(width: 140);
              },
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: 0.58,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Subtle Marketly Brand Logo Overlay
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: AppColors.warmBeige,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: const Icon(
                                Icons.shopping_bag_outlined,
                                size: 12,
                                color: AppColors.primaryDarkOlive,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Marketly',
                              style: GoogleFonts.crimsonPro(
                                color: AppColors.warmBeige,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Discover Your Style',
                          style: GoogleFonts.crimsonPro(
                            color: AppColors.warmBeige,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Find something special for every day.',
                          style: GoogleFonts.commissioner(
                            color: AppColors.warmBeige,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(bool isDark) {
    // Show top 6 categories preview for Home
    final previewCategories = categories.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shop by Category',
                style: GoogleFonts.crimsonPro(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.primaryDarkOlive,
                ),
              ),
              GestureDetector(
                onTap: () {
                  if (widget.onNavigateToTab != null) {
                    widget.onNavigateToTab!(1); // Switch to Categories tab
                  }
                },
                child: Text(
                  'View All',
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.warmBeige
                        : AppColors.secondaryOlive,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 95,
          child: isLoadingCategories
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryDarkOlive,
                  ),
                )
              : previewCategories.isEmpty
              ? Center(
                  child: Text(
                    'No categories available',
                    style: GoogleFonts.commissioner(
                      color: AppColors.secondaryText,
                      fontSize: 11,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  scrollDirection: Axis.horizontal,
                  itemCount: previewCategories.length + 1,
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final isSelected = selectedCategory == index;

                    final categoryName = isAll
                        ? 'All'
                        : previewCategories[index - 1].name;
                    final categoryCover = isAll
                        ? ''
                        : previewCategories[index - 1].coverPictureUrl;

                    return GestureDetector(
                      onTap: () => _selectCategory(index),
                      child: Container(
                        width: 76,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryDarkOlive
                                    : isDark
                                    ? AppColors.darkSurface
                                    : AppColors.warmBeige,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryDarkOlive
                                      : isDark
                                      ? AppColors.darkSurfaceHigh
                                      : AppColors.warmBeige,
                                  width: 2,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: !isAll && categoryCover.isNotEmpty
                                  ? Image.network(
                                      categoryCover,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.category_outlined,
                                        color: isSelected
                                            ? AppColors.warmBeige
                                            : AppColors.primaryDarkOlive,
                                        size: 24,
                                      ),
                                    )
                                  : Icon(
                                      isAll
                                          ? Icons.grid_view_rounded
                                          : Icons.category_outlined,
                                      color: isSelected
                                          ? AppColors.warmBeige
                                          : AppColors.primaryDarkOlive,
                                      size: 24,
                                    ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.commissioner(
                                fontSize: 10,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isDark
                                    ? AppColors.darkPrimaryText
                                    : AppColors.primaryDarkOlive,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(bool isDark) {
    final categoryTitle =
        selectedCategory == 0 || selectedCategory > categories.length
        ? 'Featured Products'
        : categories[selectedCategory - 1].name;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                categoryTitle,
                style: GoogleFonts.crimsonPro(
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.primaryDarkOlive,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Explore our latest collection',
                style: GoogleFonts.commissioner(
                  color: AppColors.secondaryText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AllProductsScreen(
                  initialCategory: selectedCategory == 0
                      ? null
                      : categories[selectedCategory - 1].name,
                ),
              ),
            );
          },
          child: Text(
            'See All',
            style: GoogleFonts.commissioner(
              color: isDark ? AppColors.warmBeige : AppColors.secondaryOlive,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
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
          _loadProducts(); // Refresh list if product deleted
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          borderRadius: BorderRadius.circular(17),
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
                            errorBuilder: (context, error, stackTrace) =>
                                _imagePlaceholder(),
                          )
                        : _imagePlaceholder(),
                  ),
                  if (product.discountPercentage > 0)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDarkOlive,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${product.discountPercentage.toStringAsFixed(0)}% OFF',
                          style: GoogleFonts.commissioner(
                            color: AppColors.warmBeige,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 7,
                    right: 7,
                    child: ListenableBuilder(
                      listenable: FavoritesService.instance,
                      builder: (context, _) {
                        final isFavorite = FavoritesService.instance.isFavorite(
                          product.id,
                        );
                        return GestureDetector(
                          onTap: () {
                            FavoritesService.instance.toggleFavorite(product);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: const BoxDecoration(
                              color: AppColors.pureWhite,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavorite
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
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.categories.isNotEmpty
                          ? product.categories.first
                          : 'Product',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.commissioner(
                        color: AppColors.secondaryOlive,
                        fontSize: 9,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.crimsonPro(
                        color: isDark
                            ? AppColors.darkPrimaryText
                            : AppColors.primaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Color(0xFFE2B75B),
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: GoogleFonts.commissioner(
                            color: AppColors.secondaryText,
                            fontSize: 10,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          product.stock > 0 ? 'In Stock' : 'Out of Stock',
                          style: GoogleFonts.commissioner(
                            color: product.stock > 0
                                ? AppColors.success
                                : AppColors.error,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        if (product.discountPercentage > 0)
                          Text(
                            '\$${product.price.toStringAsFixed(0)}',
                            style: GoogleFonts.commissioner(
                              color: AppColors.secondaryText,
                              fontSize: 10,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        if (product.discountPercentage > 0)
                          const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '\$${product.discountedPrice.toStringAsFixed(0)}',
                            maxLines: 1,
                            style: GoogleFonts.commissioner(
                              color: isDark
                                  ? AppColors.warmBeige
                                  : AppColors.primaryDarkOlive,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ListenableBuilder(
                          listenable: CartService.instance,
                          builder: (context, _) {
                            final isInCart = CartService.instance.isInCart(
                              product.id,
                            );
                            return GestureDetector(
                              onTap: product.stock <= 0
                                  ? null
                                  : () {
                                      if (isInCart) {
                                        CartService.instance.removeFromCart(
                                          product.id,
                                        );
                                      } else {
                                        CartService.instance.addToCart(product);
                                      }
                                    },
                              child: Container(
                                width: 29,
                                height: 29,
                                decoration: BoxDecoration(
                                  color: product.stock <= 0
                                      ? AppColors.secondaryText
                                      : AppColors.primaryDarkOlive,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Icon(
                                  isInCart ? Icons.check : Icons.add,
                                  color: AppColors.warmBeige,
                                  size: 18,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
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
        child: Icon(
          Icons.image_outlined,
          color: AppColors.secondaryOlive,
          size: 35,
        ),
      ),
    );
  }

  Widget _buildError(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off_outlined,
              size: 45,
              color: AppColors.secondaryOlive,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: GoogleFonts.commissioner(
                color: isDark
                    ? AppColors.darkPrimaryText
                    : AppColors.primaryDarkOlive,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _loadInitialData,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
