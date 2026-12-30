import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/category_model.dart';
import '../../services/product_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _nameArabicController = TextEditingController();
  final _descriptionArabicController = TextEditingController();
  final _coverUrlController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _weightController = TextEditingController();
  final _colorController = TextEditingController();
  final _sellerIdController = TextEditingController();

  List<Category> _categories = [];
  String? _selectedCategory;
  bool _isLoadingCategories = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _coverUrlController.addListener(_onUrlChanged);
    _fetchCategories();
  }

  void _onUrlChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await ProductService().getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoadingCategories = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
    }
  }

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await ProductService().addProduct(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        nameArabic: _nameArabicController.text.trim(),
        descriptionArabic: _descriptionArabicController.text.trim(),
        coverPictureUrl: _coverUrlController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        stock: int.parse(_stockController.text.trim()),
        weight: double.parse(_weightController.text.trim()),
        color: _colorController.text.trim(),
        sellerId: _sellerIdController.text.trim().isEmpty
            ? 'seller_default'
            : _sellerIdController.text.trim(),
        categories: _selectedCategory != null ? [_selectedCategory!] : [],
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added successfully!'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context, true);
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
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _coverUrlController.removeListener(_onUrlChanged);
    _nameController.dispose();
    _descriptionController.dispose();
    _nameArabicController.dispose();
    _descriptionArabicController.dispose();
    _coverUrlController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _weightController.dispose();
    _colorController.dispose();
    _sellerIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final coverUrlText = _coverUrlController.text.trim();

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
          'Add New Product',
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
                _buildLabel('Product Name (English)', isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameController,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildInputDecoration(
                    'e.g. Cotton T-Shirt',
                    isDark,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Product name is required'
                      : null,
                ),
                const SizedBox(height: 16),

                _buildLabel('Product Name (Arabic)', isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameArabicController,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildInputDecoration('e.g. تيشيرت قطني', isDark),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Arabic name is required'
                      : null,
                ),
                const SizedBox(height: 16),

                _buildLabel('Description (English)', isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildInputDecoration(
                    'Enter product description...',
                    isDark,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Description is required'
                      : null,
                ),
                const SizedBox(height: 16),

                _buildLabel('Description (Arabic)', isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descriptionArabicController,
                  maxLines: 3,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildInputDecoration(
                    'أدخل وصف المنتج باللغة العربية...',
                    isDark,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Arabic description is required'
                      : null,
                ),
                const SizedBox(height: 16),

                _buildLabel('Cover Image URL', isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _coverUrlController,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildInputDecoration(
                    'https://example.com/image.jpg',
                    isDark,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Cover picture URL is required';
                    }
                    final url = v.trim().toLowerCase();
                    final uri = Uri.tryParse(v.trim());
                    if (uri == null ||
                        !uri.isAbsolute ||
                        (!url.startsWith('http://') &&
                            !url.startsWith('https://'))) {
                      return 'Must be a valid HTTP or HTTPS URL';
                    }
                    if (url.contains('google.com/imgres') ||
                        url.contains('google.com/search')) {
                      return 'Please enter a direct image URL (ending in .jpg, .png, etc.), not a Google search webpage link.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),

                // Live Image Preview Box
                if (coverUrlText.isNotEmpty &&
                    coverUrlText.startsWith('http') &&
                    !coverUrlText.contains('google.com/imgres')) ...[
                  Container(
                    height: 150,
                    width: double.infinity,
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
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.network(
                            coverUrlText,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.secondaryOlive,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.broken_image_outlined,
                                        color: AppColors.error,
                                        size: 32,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Failed to load image preview. Verify direct image link.',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.commissioner(
                                          fontSize: 11,
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Live Preview',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Price (\$)', isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: GoogleFonts.commissioner(
                              color: isDark
                                  ? AppColors.darkPrimaryText
                                  : AppColors.primaryText,
                              fontSize: 15,
                            ),
                            decoration: _buildInputDecoration('29.99', isDark),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Price required';
                              }
                              final parsed = double.tryParse(v.trim());
                              if (parsed == null || parsed <= 0) {
                                return 'Must be > 0';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Stock Quantity', isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _stockController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.commissioner(
                              color: isDark
                                  ? AppColors.darkPrimaryText
                                  : AppColors.primaryText,
                              fontSize: 15,
                            ),
                            decoration: _buildInputDecoration('10', isDark),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Stock required';
                              }
                              if (int.tryParse(v.trim()) == null) {
                                return 'Must be integer';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Color', isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _colorController,
                            style: GoogleFonts.commissioner(
                              color: isDark
                                  ? AppColors.darkPrimaryText
                                  : AppColors.primaryText,
                              fontSize: 15,
                            ),
                            decoration: _buildInputDecoration(
                              'e.g. White',
                              isDark,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Color is required'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Weight (kg)', isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: GoogleFonts.commissioner(
                              color: isDark
                                  ? AppColors.darkPrimaryText
                                  : AppColors.primaryText,
                              fontSize: 15,
                            ),
                            decoration: _buildInputDecoration('0.5', isDark),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Weight required';
                              }
                              if (double.tryParse(v.trim()) == null) {
                                return 'Must be number';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildLabel('Category', isDark),
                const SizedBox(height: 6),
                _isLoadingCategories
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: _buildInputDecoration(
                          'Select Category',
                          isDark,
                        ),
                        items: _categories.map((c) {
                          return DropdownMenuItem(
                            value: c.name,
                            child: Text(c.name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedCategory = val;
                          });
                        },
                      ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitProduct,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Add Product',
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

  Widget _buildLabel(String text, bool isDark) {
    return Text(
      text,
      style: GoogleFonts.commissioner(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, bool isDark) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.commissioner(
        fontSize: 13,
        color: AppColors.secondaryText,
      ),
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : AppColors.pureWhite,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
