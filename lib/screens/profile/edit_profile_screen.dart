import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? initialProfile;

  const EditProfileScreen({super.key, this.initialProfile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;

  String? _imagePath;
  bool _isSaving = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(
      text: widget.initialProfile?['firstName'] ?? '',
    );
    _lastNameController = TextEditingController(
      text: widget.initialProfile?['lastName'] ?? '',
    );
    _emailController = TextEditingController(
      text: widget.initialProfile?['email'] ?? '',
    );
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final savedPath = await AuthService.getProfileImagePath();
    if (savedPath != null && mounted) {
      setState(() {
        _imagePath = savedPath;
      });
    }
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.primaryDarkOlive,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final file = await _picker.pickImage(
                    source: ImageSource.gallery,
                  );
                  if (file != null) {
                    setState(() {
                      _imagePath = file.path;
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.primaryDarkOlive,
                ),
                title: const Text('Take a Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final file = await _picker.pickImage(
                    source: ImageSource.camera,
                  );
                  if (file != null) {
                    setState(() {
                      _imagePath = file.path;
                    });
                  }
                },
              ),
              if (_imagePath != null && _imagePath!.isNotEmpty)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _imagePath = null;
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final updatedProfile = {
      if (widget.initialProfile != null) ...widget.initialProfile!,
      'firstName': _firstNameController.text.trim(),
      'lastName': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
    };

    await AuthService.saveLocalProfile(updatedProfile);
    await AuthService.saveProfileImagePath(_imagePath);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: AppColors.success,
      ),
    );

    Navigator.pop(context, updatedProfile);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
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
          'Edit Profile',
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
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Stack(
                      children: [
                        Container(
                          width: 105,
                          height: 105,
                          decoration: BoxDecoration(
                            color: AppColors.warmBeige,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryDarkOlive,
                              width: 2.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child:
                              _imagePath != null &&
                                  _imagePath!.isNotEmpty &&
                                  File(_imagePath!).existsSync()
                              ? Image.file(File(_imagePath!), fit: BoxFit.cover)
                              : const Icon(
                                  Icons.person,
                                  size: 54,
                                  color: AppColors.primaryDarkOlive,
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryDarkOlive,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                _buildLabel('First Name', isDark),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _firstNameController,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildInputDecoration(
                    'First Name',
                    Icons.person_outline,
                    isDark,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter first name'
                      : null,
                ),
                const SizedBox(height: 18),
                _buildLabel('Last Name', isDark),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _lastNameController,
                  style: GoogleFonts.commissioner(
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.primaryText,
                    fontSize: 15,
                  ),
                  decoration: _buildInputDecoration(
                    'Last Name',
                    Icons.person_outline,
                    isDark,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter last name'
                      : null,
                ),
                const SizedBox(height: 18),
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
                  decoration: _buildInputDecoration(
                    'Email',
                    Icons.email_outlined,
                    isDark,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Please enter email';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim()))
                      return 'Invalid email';
                    return null;
                  },
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Save Changes',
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
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
      ),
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
