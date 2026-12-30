import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import 'login_screen.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  // =========================
  // REGISTER
  // =========================

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final fullName = _nameController.text.trim();
    final nameParts = fullName.split(RegExp(r'\s+'));

    final firstName = nameParts.first;
    final lastName = nameParts.skip(1).join(' ');
    final email = _emailController.text.trim();

    if (lastName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: _passwordController.text,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OtpScreen(email: email)),
      );
    } catch (error) {
      if (!mounted) return;

      final errorMessage = error.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.softCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // BACK BUTTON
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryDarkOlive,
                  ),
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),

                const SizedBox(height: 28),

                // TITLE
                Text(
                  'Create Account',
                  style: GoogleFonts.crimsonPro(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Create your Marketly account and start shopping.',
                  style: GoogleFonts.commissioner(
                    fontSize: 14,
                    color: AppColors.secondaryText,
                  ),
                ),

                const SizedBox(height: 32),

                // FULL NAME
                _buildLabel('Full Name', isDark),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildDecoration(
                    hint: 'Enter your full name',
                    icon: Icons.person_outline,
                    isDark: isDark,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your full name.';
                    }

                    if (value.trim().split(RegExp(r'\s+')).length < 2) {
                      return 'Please enter first and last name.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // EMAIL
                _buildLabel('Email Address', isDark),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildDecoration(
                    hint: 'Enter your email',
                    icon: Icons.email_outlined,
                    isDark: isDark,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email.';
                    }

                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                        .hasMatch(value.trim())) {
                      return 'Please enter a valid email.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // PASSWORD
                _buildLabel('Password', isDark),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildDecoration(
                    hint: 'Create a password',
                    icon: Icons.lock_outline,
                    isDark: isDark,
                    suffix: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password.';
                    }

                    if (value.length < 6) {
                      return 'Password must be at least 6 characters.';
                    }

                    if (!RegExp(r'[A-Z]').hasMatch(value)) {
                      return 'Password needs an uppercase letter.';
                    }

                    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
                      return 'Password needs a special character.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // CONFIRM PASSWORD
                _buildLabel('Confirm Password', isDark),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildDecoration(
                    hint: 'Confirm your password',
                    icon: Icons.lock_outline,
                    isDark: isDark,
                    suffix: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password.';
                    }

                    if (value != _passwordController.text) {
                      return 'Passwords do not match.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 32),

                // REGISTER BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDarkOlive,
                      foregroundColor: AppColors.pureWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: AppColors.pureWhite,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Create Account',
                            style: GoogleFonts.commissioner(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 24),

                // LOGIN LINK
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: GoogleFonts.commissioner(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Login',
                        style: GoogleFonts.commissioner(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryOlive,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // LABEL
  // =========================

  Widget _buildLabel(String text, bool isDark) {
    return Text(
      text,
      style: GoogleFonts.commissioner(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
      ),
    );
  }

  // =========================
  // INPUT DECORATION
  // =========================

  InputDecoration _buildDecoration({
    required String hint,
    required IconData icon,
    required bool isDark,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.commissioner(
        fontSize: 13,
        color: AppColors.secondaryText,
      ),
      prefixIcon: Icon(icon, color: AppColors.secondaryOlive),
      suffixIcon: suffix,
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : AppColors.pureWhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkSurfaceHigh : AppColors.warmBeige,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.secondaryOlive,
          width: 1.5,
        ),
      ),
    );
  }
}
