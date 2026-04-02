import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/colors.dart';
import '../../data/providers/auth_provider.dart';
import 'widgets/forgot_password_form.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _credentialController = TextEditingController();
  final _passwordController = TextEditingController();
  static const _secureStorage = FlutterSecureStorage();

  String _selectedRole = 'student'; // Default role
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _credentialController.text = 'student@gmail.com';
    _passwordController.text = 'student123';
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final role = await _secureStorage.read(key: 'saved_role');
    final credential = await _secureStorage.read(key: 'saved_credential');

    if (role != null && credential != null) {
      setState(() {
        _selectedRole = role;
        _credentialController.text = credential;
        _rememberMe = true;
      });
    }
  }

  @override
  void dispose() {
    _credentialController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final result = await ref
        .read(authStateProvider.notifier)
        .login(
          _selectedRole,
          _credentialController.text.trim(),
          _passwordController.text,
        );

    if (result.success) {
      if (_rememberMe) {
        await _secureStorage.write(key: 'saved_role', value: _selectedRole);
        await _secureStorage.write(
          key: 'saved_credential',
          value: _credentialController.text.trim(),
        );
      } else {
        await _secureStorage.delete(key: 'saved_role');
        await _secureStorage.delete(key: 'saved_credential');
      }

      if (mounted) {
        if (_selectedRole == 'student') {
          context.go('/student-dashboard');
        } else {
          context.go('/parent-dashboard');
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid credentials, please try again'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }

    setState(() => _isSubmitting = false);
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData prefixIcon,
    Color? prefixColor,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
      prefixIcon: Icon(prefixIcon, color: prefixColor ?? AppColors.amberGold),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.warmGrey,
      // Constraints ensure exactly 56px height including padding
      constraints: const BoxConstraints(minHeight: 56, maxHeight: 60),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.amberGold, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      errorStyle: GoogleFonts.inter(color: AppColors.error, fontSize: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmWhite,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Text(
                  'Welcome Back!',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Sign in to continue',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),

                // Role Selection
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.warmGrey,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _roleButton('student', 'Student')),
                      Expanded(child: _roleButton('parent', 'Parent')),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Field 1: Dynamic by role
                TextFormField(
                  controller: _credentialController,
                  decoration: _inputDecoration(
                    label: _selectedRole == 'student'
                        ? 'Username or Email'
                        : 'Email or Phone',
                    prefixIcon: _selectedRole == 'student'
                        ? Icons.person_outline
                        : Icons.mail_outline,
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'This field is required'
                      : null,
                ),
                const SizedBox(height: 20),

                // Field 2: Password
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: _inputDecoration(
                    label: 'Password',
                    prefixIcon: Icons.lock_outline,
                    prefixColor: Colors.grey, // Grey lock as per requirement
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'This field is required'
                      : null,
                ),

                const SizedBox(height: 12),

                // Remember Me Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: _rememberMe,
                            activeColor: AppColors.amberGold,
                            onChanged: (val) =>
                                setState(() => _rememberMe = val ?? false),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Remember me',
                          style: GoogleFonts.inter(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                          builder: (context) => const ForgotPasswordForm(),
                        );
                      },
                      child: Text(
                        'Forgot Password?',
                        style: GoogleFonts.inter(
                          color: AppColors.amberGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Sign In Button & Biometrics
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _handleSignIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: _isSubmitting
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Sign In',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.arrow_forward, size: 20),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _BiometricMockBtn(
                      onSuccess: () {
                        HapticFeedback.mediumImpact();
                        _handleSignIn();
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // OR Divider
                Row(
                  children: [
                    const Expanded(
                      child: Divider(color: AppColors.warmGrey, thickness: 1.5),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Divider(color: AppColors.warmGrey, thickness: 1.5),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Google Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Google Sign-In integration pending...',
                          ),
                          backgroundColor: AppColors.primaryDark,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(
                        color: AppColors.warmGrey,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: const Center(
                            child: Text(
                              'G',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4285F4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Continue with Google',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Signup link removed for now
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleButton(String role, String title) {
    bool isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedRole = role;
        if (role == 'student') {
          _credentialController.text = 'student@gmail.com';
          _passwordController.text = 'student123';
        } else {
          _credentialController.text = 'parent@gmail.com';
          _passwordController.text = 'parent123';
        }
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _BiometricMockBtn extends StatelessWidget {
  final VoidCallback onSuccess;
  const _BiometricMockBtn({required this.onSuccess});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.warmGrey,
        borderRadius: BorderRadius.circular(14),
      ),
      child: IconButton(
        icon: const Icon(Icons.fingerprint, size: 28, color: AppColors.primaryDark),
        onPressed: () {
          // Simulate scanning delay
          showDialog(
            context: context,
            barrierColor: Colors.black.withOpacity(0.4),
            builder: (ctx) {
              Future.delayed(const Duration(milliseconds: 1200), () {
                Navigator.pop(ctx);
                onSuccess();
              });
              return Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.face, size: 64, color: AppColors.amberGold),
                      const SizedBox(height: 16),
                      Text(
                        'Scanning...',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          decoration: TextDecoration.none,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
