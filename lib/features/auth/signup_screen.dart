import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  // Field Controllers
  final _institutionController = TextEditingController();
  final _nameController = TextEditingController(); // Added
  final _enrollmentIdController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // State Variables
  String? _institutionType; // 'school' or 'college'
  String? _institutionName;
  String _role = 'student'; // 'student' or 'parent'
  String _studentDetailType =
      'username'; // 'username' or 'email' for school students

  bool _section2Visible = false;
  bool _section3Visible = false;
  bool _section4Visible = false;
  bool _allValid = false;
  bool _isObscurePass = true;
  bool _isObscureConfirm = true;

  // Animation opacity trackers (start at 0, set to 1 when section is revealed)
  double _section2Opacity = 0.0;
  double _section3Opacity = 0.0;
  double _section4Opacity = 0.0;

  @override
  void dispose() {
    _institutionController.dispose();
    _nameController.dispose(); // Added
    _enrollmentIdController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateSection1(String val) {
    if (val.isEmpty) return;
    final inst = ref.read(authServiceProvider).validateInstitution(val);
    if (inst != null) {
      setState(() {
        _institutionType = inst['type'];
        _institutionName = inst['name'];
        _section2Visible = true;
        _section2Opacity = 1.0;
        // If college, auto-lock to student role
        if (_institutionType == 'college') {
          _role = 'student';
          _section3Visible = true;
          _section3Opacity = 1.0;
        }
      });
    } else {
      setState(() {
        _section2Visible = false;
        _section2Opacity = 0.0;
        _section3Visible = false;
        _section3Opacity = 0.0;
        _section4Visible = false;
        _section4Opacity = 0.0;
      });
    }
  }

  double _calculatePasswordStrength(String password) {
    if (password.isEmpty) return 0.0;
    double strength = 0;
    if (password.length >= 8) strength += 0.25;
    if (password.contains(RegExp(r'[0-9]'))) strength += 0.25;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.25;
    if (password.contains(RegExp(r'[A-Z]'))) strength += 0.25;
    return strength;
  }

  String _getStrengthLabel(double strength) {
    if (strength <= 0.25) return 'Weak';
    if (strength <= 0.5) return 'Fair';
    if (strength <= 0.75) return 'Strong';
    return 'Very Strong';
  }

  Color _getStrengthColor(double strength) {
    if (strength <= 0.25) return Colors.red;
    if (strength <= 0.5) return Colors.orange;
    if (strength <= 0.75) return AppColors.amberGold;
    return AppColors.success;
  }

  void _checkAllSectionsValid() {
    bool valid = _section2Visible && _section3Visible && _section4Visible;
    if (valid) {
      bool passValid =
          _passwordController.text.length >= 8 &&
          _passwordController.text == _confirmPasswordController.text;
      valid = passValid;
    }
    setState(() => _allValid = valid);
  }

  Future<void> _handleCreateAccount() async {
    if (!_formKey.currentState!.validate()) return;

    final userData = UserModel(
      name: _nameController.text.trim(),
      email: _emailController.text,
      username: _usernameController.text,
      phone: _phoneController.text,
      role: _role,
      institutionType: _institutionType ?? 'school',
      institutionName: _institutionName ?? 'Default school',
      enrollmentId: _enrollmentIdController.text,
      hashedPassword: '', // Will be hashed in service
      childEnrollmentId: _role == 'parent'
          ? _enrollmentIdController.text
          : null,
    );

    final result = await ref
        .read(authStateProvider.notifier)
        .signup(userData, _passwordController.text);
    if (result.success && mounted) {
      context.go('/signup-success', extra: _role);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Signup failed'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  // --- UI Components ---

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        label,
        style: GoogleFonts.inter(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    IconData? prefixIcon,
    String? helperText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: AppColors.amberGold)
          : null,
      helperText: helperText,
      helperStyle: GoogleFonts.inter(
        fontSize: 12,
        color: AppColors.textSecondary,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.warmGrey,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // TOP SECTION (40% roughly)
            _buildHeader(),

            // BOTTOM SHEET SECTION
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.warmWhite,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                onChanged: _checkAllSectionsValid,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SECTION 1
                    _buildSectionLabel("YOUR INSTITUTION"),
                    TextFormField(
                      controller: _institutionController,
                      decoration: _inputDecoration(
                        label: "School Name or Institution Code",
                        prefixIcon: Icons.business,
                        helperText: "School? Enter name · College? Enter code",
                      ),
                      onChanged: _validateSection1,
                      validator: (val) {
                        if (val == null || val.isEmpty) return "Field required";
                        if (ref
                                .read(authServiceProvider)
                                .validateInstitution(val) ==
                            null)
                          return "Institution not found";
                        return null;
                      },
                    ),

                    // SECTION 2
                    AnimatedSize(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      child: _section2Visible
                          ? AnimatedOpacity(
                              opacity: _section2Opacity,
                              duration: const Duration(milliseconds: 400),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionLabel("ROLE"),
                                  if (_institutionType == 'school')
                                    _buildRoleToggle()
                                  else
                                    _buildCollegePill(),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // SECTION 3
                    AnimatedSize(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      child: _section3Visible
                          ? AnimatedOpacity(
                              opacity: _section3Opacity,
                              duration: const Duration(milliseconds: 400),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionLabel("YOUR DETAILS"),
                                  _buildDetailsFields(),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // SECTION 4
                    AnimatedSize(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      child: _section4Visible
                          ? AnimatedOpacity(
                              opacity: _section4Opacity,
                              duration: const Duration(milliseconds: 400),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionLabel("SET YOUR PASSWORD"),
                                  _buildPasswordFields(),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    const SizedBox(height: 48),

                    // Create Account Button
                    _buildSubmitBtn(),

                    const SizedBox(height: 24),

                    // Footer
                    Center(
                      child: GestureDetector(
                        onTap: () => context.go('/login'),
                        child: RichText(
                          text: TextSpan(
                            text: "Already have an account? ",
                            style: GoogleFonts.inter(
                              color: AppColors.textSecondary,
                            ),
                            children: [
                              TextSpan(
                                text: 'Sign In',
                                style: GoogleFonts.inter(
                                  color: AppColors.amberGold,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        left: 24,
        right: 24,
        bottom: 48,
      ),
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Text(
                  "Create Account",
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Set up your RiseAcademy access",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.warmGrey,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(child: _roleBtn('student', 'Student')),
          Expanded(child: _roleBtn('parent', 'Parent')),
        ],
      ),
    );
  }

  Widget _roleBtn(String role, String title) {
    bool isSelected = _role == role;
    return GestureDetector(
      onTap: () {
        setState(() {
          _role = role;
          _section3Visible = true;
          _section3Opacity = 1.0;
        });
        _checkAllSectionsValid();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryDark : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected)
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.amberGold,
                  shape: BoxShape.circle,
                ),
              ),
            if (isSelected) const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.inter(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollegePill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warmGrey,
        border: Border.all(color: AppColors.amberGold),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          "STUDENT ACCOUNT",
          style: GoogleFonts.poppins(
            color: AppColors.amberGold,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsFields() {
    if (_role == 'student') {
      return Column(
        children: [
          TextFormField(
            controller: _nameController,
            decoration: _inputDecoration(
              label: "Full Name",
              prefixIcon: Icons.badge_outlined,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _enrollmentIdController,
            decoration: _inputDecoration(
              label: "School Enrollment ID",
              prefixIcon: Icons.person_outline,
              helperText: "Provided by your admin",
            ),
            onChanged: (v) {
              if (v.isNotEmpty) {
                setState(() {
                  _section4Visible = true;
                  _section4Opacity = 1.0;
                });
              }
              _checkAllSectionsValid();
            },
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _typeChip('username', 'Username'),
              const SizedBox(width: 12),
              _typeChip('email', 'Email'),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _studentDetailType == 'username'
                ? _usernameController
                : _emailController,
            decoration: _inputDecoration(
              label: _studentDetailType == 'username'
                  ? "Enter your username"
                  : "Enter your school email",
              prefixIcon: _studentDetailType == 'username'
                  ? Icons.person_outline
                  : Icons.mail_outline,
            ),
          ),
        ],
      );
    } else {
      // Parent
      return Column(
        children: [
          TextFormField(
            controller: _nameController,
            decoration: _inputDecoration(
              label: "Parent Full Name",
              prefixIcon: Icons.badge_outlined,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _enrollmentIdController, // child enrollment id
            decoration: _inputDecoration(
              label: "Child's Enrollment ID",
              prefixIcon: Icons.info_outline,
              helperText: "Links you to your child's profile",
            ),
            onChanged: (v) {
              if (v.isNotEmpty) {
                setState(() {
                  _section4Visible = true;
                  _section4Opacity = 1.0;
                });
              }
              _checkAllSectionsValid();
            },
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _emailController,
            decoration: _inputDecoration(
              label: "Email Address",
              prefixIcon: Icons.mail_outline,
            ),
          ),
        ],
      );
    }
  }

  Widget _typeChip(String type, String title) {
    bool selected = _studentDetailType == type;
    return GestureDetector(
      onTap: () => setState(() => _studentDetailType = type),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              color: selected ? AppColors.amberGold : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (selected)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 2,
              width: 20,
              color: AppColors.amberGold,
            ),
        ],
      ),
    );
  }

  Widget _buildPasswordFields() {
    double strength = _calculatePasswordStrength(_passwordController.text);
    return Column(
      children: [
        TextFormField(
          controller: _passwordController,
          obscureText: _isObscurePass,
          decoration: _inputDecoration(
            label: "Create Password",
            prefixIcon: Icons.lock_outline,
            suffixIcon: IconButton(
              icon: Icon(
                _isObscurePass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () => setState(() => _isObscurePass = !_isObscurePass),
            ),
          ),
          onChanged: (v) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Row(
                children: List.generate(4, (index) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: index == 3 ? 0 : 4),
                      decoration: BoxDecoration(
                        color: strength > (index * 0.25)
                            ? _getStrengthColor(strength)
                            : Colors.grey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _getStrengthLabel(strength),
              style: GoogleFonts.inter(
                fontSize: 10,
                color: _getStrengthColor(strength),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: _isObscureConfirm,
          decoration: _inputDecoration(
            label: "Confirm Password",
            prefixIcon: Icons.lock_outline,
            suffixIcon: IconButton(
              icon: Icon(
                _isObscureConfirm
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () =>
                  setState(() => _isObscureConfirm = !_isObscureConfirm),
            ),
          ),
          validator: (val) {
            if (val != _passwordController.text)
              return "Passwords do not match";
            return null;
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _ruleItem(_passwordController.text.length >= 8, "8 characters"),
            const SizedBox(width: 12),
            _ruleItem(
              _passwordController.text.contains(RegExp(r'\d')),
              "1 number",
            ),
            const SizedBox(width: 12),
            _ruleItem(
              _passwordController.text.contains(
                RegExp(r'[!@#$%^&*(),.?":{}|<>]'),
              ),
              "1 special character",
            ),
          ],
        ),
      ],
    );
  }

  Widget _ruleItem(bool valid, String text) {
    return Row(
      children: [
        Icon(
          Icons.check_circle,
          size: 10,
          color: valid ? AppColors.success : AppColors.textSecondary,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitBtn() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _allValid ? _handleCreateAccount : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.amberGold,
          foregroundColor: AppColors.primaryDark,
          // Visible disabled state — grey background with readable text
          disabledBackgroundColor: AppColors.warmGrey,
          disabledForegroundColor: AppColors.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Create Account',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_forward, size: 20),
          ],
        ),
      ),
    );
  }
}
