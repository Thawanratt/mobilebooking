import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with SingleTickerProviderStateMixin {
  // --- 🎨 Premium Color Palette (Matching Login Screen) ---
  static const Color kPrimaryDark = Color(0xFF0F172A); // Deep Slate Blue
  static const Color kAccentGold = Color(0xFFC4B5FD); // Soft Lavender/Gold vibe
  static const Color kTextSecondary = Color(0xFF94A3B8);
  static const Color kInputBackground = Color(0xFF1E293B);

  final _emailCtr = TextEditingController();
  final _passCtr = TextEditingController();
  final _confirmPassCtr = TextEditingController();
  final _auth = AuthService();
  
  bool _loading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _animationController.forward();
  }

  @override
  void dispose() {
    _emailCtr.dispose();
    _passCtr.dispose();
    _confirmPassCtr.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _register() async {
    FocusScope.of(context).unfocus();
    final email = _emailCtr.text.trim();
    final password = _passCtr.text.trim();
    final confirmPassword = _confirmPassCtr.text.trim();

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar('กรุณากรอกข้อมูลให้ครบทุกช่อง');
      return;
    }
    if (password != confirmPassword) {
      _showSnackBar('รหัสผ่านไม่ตรงกัน');
      return;
    }
    if (password.length < 8) {
      _showSnackBar('รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร');
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await _auth.register(email, password);
      if (!mounted) return;

      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'email': user.email,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } catch (e) {
      _showSnackBar('การลงทะเบียนล้มเหลว: $e');
    } finally {
      if(mounted) setState(() => _loading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryDark,
      body: Stack(
        children: [
          // Background Decor (วงกลมจางๆ ให้ดูมีมิติ)
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kAccentGold.withOpacity(0.03),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: kAccentGold.withOpacity(0.2)),
                      ),
                      child: const Icon(
                        Icons.person_add_rounded,
                        size: 45,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Create Account',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Join us and start booking today',
                      style: TextStyle(color: kTextSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 40),

                    // Input Fields
                    _buildTextField(
                      controller: _emailCtr,
                      hintText: 'Email Address',
                      icon: Icons.alternate_email_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _passCtr,
                      hintText: 'Password',
                      icon: Icons.lock_outline_rounded,
                      isPassword: true,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _confirmPassCtr,
                      hintText: 'Confirm Password',
                      icon: Icons.lock_reset_rounded,
                      isPassword: true,
                      isConfirm: true,
                    ),

                    const SizedBox(height: 40),

                    // Register Button
                    _buildRegisterButton(),

                    const SizedBox(height: 32),

                    // Back to Login
                    _buildLoginLink(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    bool isConfirm = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword 
        ? (isConfirm ? !_isConfirmPasswordVisible : !_isPasswordVisible) 
        : false,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: kTextSecondary, fontSize: 14),
        prefixIcon: Icon(icon, color: kTextSecondary, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  (isConfirm ? _isConfirmPasswordVisible : _isPasswordVisible) 
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                  color: kTextSecondary,
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    if (isConfirm) {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    } else {
                      _isPasswordVisible = !_isPasswordVisible;
                    }
                  });
                },
              )
            : null,
        filled: true,
        fillColor: kInputBackground,
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: kAccentGold, width: 1),
        ),
      ),
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _loading ? null : _register,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: kPrimaryDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _loading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: kPrimaryDark),
              )
            : const Text(
                'Register Now',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return TextButton(
      onPressed: () => Navigator.pop(context),
      child: RichText(
        text: const TextSpan(
          text: 'Already have an account? ',
          style: TextStyle(color: kTextSecondary, fontSize: 14),
          children: [
            TextSpan(
              text: 'Sign In',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}