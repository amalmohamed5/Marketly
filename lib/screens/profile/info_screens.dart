import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          'Privacy Policy',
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Privacy Matters',
                style: GoogleFonts.crimsonPro(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'At Marketly, we are committed to protecting your personal information and your right to privacy. This policy covers how we handle personal data collected when you use our mobile application.',
                style: GoogleFonts.commissioner(
                  fontSize: 14,
                  height: 1.6,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Information We Collect',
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
                '• Account Information: Name, email address, and encrypted credentials.\n'
                '• Order & Delivery Details: Shipping addresses, contact numbers, and transaction history.\n'
                '• Device & Analytics: Device type and application usage for experience improvement.',
                style: GoogleFonts.commissioner(
                  fontSize: 14,
                  height: 1.6,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
          'About Marketly',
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
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface
                      : AppColors.primaryDarkOlive,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  size: 48,
                  color: AppColors.warmBeige,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Marketly',
                style: GoogleFonts.crimsonPro(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.primaryDarkOlive,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Shop smart. Live better.',
                style: GoogleFonts.commissioner(
                  fontSize: 14,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Version 1.0.0',
                style: GoogleFonts.commissioner(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Marketly is a modern e-commerce mobile application built with Flutter, offering a seamless online shopping experience with rich product categories, real-time search, cart management, and secure order checkout.',
                textAlign: TextAlign.center,
                style: GoogleFonts.commissioner(
                  fontSize: 14,
                  height: 1.6,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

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
          'Contact Us',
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
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Get in Touch',
                style: GoogleFonts.crimsonPro(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'We would love to hear from you! Reach out to us through any of the channels below.',
                style: GoogleFonts.commissioner(
                  fontSize: 14,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 24),
              _buildContactCard(
                Icons.email_outlined,
                'Email',
                'support@marketly.com',
                isDark,
              ),
              const SizedBox(height: 12),
              _buildContactCard(
                Icons.phone_outlined,
                'Phone',
                '+1 (800) 123-4567',
                isDark,
              ),
              const SizedBox(height: 12),
              _buildContactCard(
                Icons.location_on_outlined,
                'Address',
                '123 Market Street, Tech City',
                isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(
    IconData icon,
    String label,
    String value,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
        borderRadius: BorderRadius.circular(14),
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
            child: Icon(icon, color: AppColors.primaryDarkOlive),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.commissioner(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.commissioner(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.primaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
