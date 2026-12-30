import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';
import '../../services/theme_service.dart';
import '../auth/login_screen.dart';
import '../favorites/favorites_screen.dart';
import '../products/add_product_screen.dart';
import 'edit_profile_screen.dart';
import 'info_screens.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userProfile;
  String? _profileImagePath;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profile = await AuthService.getProfile();
      final imagePath = await AuthService.getProfileImagePath();

      if (!mounted) return;
      setState(() {
        _userProfile = profile;
        _profileImagePath = imagePath;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        var _ = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: GoogleFonts.crimsonPro(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to log out?',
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
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final firstName = _userProfile?['firstName'] ?? 'User';
    final lastName = _userProfile?['lastName'] ?? '';
    final email = _userProfile?['email'] ?? 'user@marketly.com';
    final fullName = '$firstName $lastName'.trim();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.softCream,
      appBar: AppBar(
        title: Text(
          'My Profile',
          style: GoogleFonts.crimsonPro(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isDark
                ? AppColors.darkPrimaryText
                : AppColors.primaryDarkOlive,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // User Info Header Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkSurfaceHigh
                        : AppColors.warmBeige,
                  ),
                ),
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryDarkOlive,
                        ),
                      )
                    : Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceHigh
                                  : AppColors.warmBeige,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primaryDarkOlive,
                                width: 1.5,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child:
                                _profileImagePath != null &&
                                    _profileImagePath!.isNotEmpty &&
                                    File(_profileImagePath!).existsSync()
                                ? Image.file(
                                    File(_profileImagePath!),
                                    fit: BoxFit.cover,
                                  )
                                : Center(
                                    child: Text(
                                      firstName.isNotEmpty
                                          ? firstName[0].toUpperCase()
                                          : 'U',
                                      style: GoogleFonts.crimsonPro(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryDarkOlive,
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fullName.isEmpty ? 'User Profile' : fullName,
                                  style: GoogleFonts.crimsonPro(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppColors.darkPrimaryText
                                        : AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  email,
                                  style: GoogleFonts.commissioner(
                                    fontSize: 13,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppColors.secondaryOlive,
                            ),
                            onPressed: () async {
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditProfileScreen(
                                    initialProfile: _userProfile,
                                  ),
                                ),
                              );
                              if (updated != null && mounted) {
                                _loadProfile();
                              }
                            },
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 24),

              // Seller Management Section
              _buildSectionTitle('Management', isDark),
              const SizedBox(height: 8),
              _buildOptionTile(
                icon: Icons.add_box_outlined,
                title: 'Add New Product',
                subtitle: 'Add seller item to catalog',
                isDark: isDark,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddProductScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Favorites & Features
              _buildSectionTitle('Shortcuts', isDark),
              const SizedBox(height: 8),
              _buildOptionTile(
                icon: Icons.favorite_border,
                title: 'My Favorites',
                subtitle: 'View saved wishlist items',
                isDark: isDark,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FavoritesScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // App Settings
              _buildSectionTitle('Settings', isDark),
              const SizedBox(height: 8),
              ListenableBuilder(
                listenable: ThemeService.instance,
                builder: (context, _) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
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
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.warmBeige,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isDark
                                ? Icons.dark_mode_outlined
                                : Icons.light_mode_outlined,
                            color: AppColors.primaryDarkOlive,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dark Mode',
                                style: GoogleFonts.crimsonPro(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.darkPrimaryText
                                      : AppColors.primaryText,
                                ),
                              ),
                              Text(
                                'Toggle dark / light appearance',
                                style: GoogleFonts.commissioner(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: ThemeService.instance.isDarkMode,
                          onChanged: (val) {
                            ThemeService.instance.toggleTheme(val);
                          },
                          activeThumbColor: AppColors.warmBeige,
                          activeTrackColor: AppColors.primaryDarkOlive,
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 10),

              // Language Switcher Tile
              ListenableBuilder(
                listenable: LanguageService.instance,
                builder: (context, _) {
                  final isAr = LanguageService.instance.isArabic;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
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
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceHigh
                                : AppColors.warmBeige,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.language_outlined,
                            color: AppColors.primaryDarkOlive,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAr ? 'اللغة (Language)' : 'Language',
                                style: GoogleFonts.crimsonPro(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.darkPrimaryText
                                      : AppColors.primaryText,
                                ),
                              ),
                              Text(
                                isAr
                                    ? 'English / العربية'
                                    : 'Select app language',
                                style: GoogleFonts.commissioner(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SegmentedButton<String>(
                          style: ButtonStyle(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          segments: const [
                            ButtonSegment(value: 'en', label: Text('EN')),
                            ButtonSegment(value: 'ar', label: Text('عربي')),
                          ],
                          selected: {LanguageService.instance.currentLanguage},
                          onSelectionChanged: (newSelection) {
                            if (newSelection.isNotEmpty) {
                              LanguageService.instance.setLanguage(
                                newSelection.first,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Legal & Information
              _buildSectionTitle('About & Policy', isDark),
              const SizedBox(height: 8),
              _buildOptionTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                subtitle: 'Read our data privacy policy',
                isDark: isDark,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildOptionTile(
                icon: Icons.info_outline,
                title: 'About Marketly',
                subtitle: 'App version and company information',
                isDark: isDark,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AboutScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildOptionTile(
                icon: Icons.headset_mic_outlined,
                title: 'Contact Support',
                subtitle: 'Get help or send feedback',
                isDark: isDark,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ContactScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // Logout Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: Text(
                    'Logout',
                    style: GoogleFonts.commissioner(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.crimsonPro(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isDark
              ? AppColors.darkPrimaryText
              : AppColors.primaryDarkOlive,
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkSurfaceHigh : AppColors.warmBeige,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceHigh : AppColors.warmBeige,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primaryDarkOlive, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.crimsonPro(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkPrimaryText
                          : AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.commissioner(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark
                  ? AppColors.secondaryText
                  : AppColors.secondaryOlive,
            ),
          ],
        ),
      ),
    );
  }
}
