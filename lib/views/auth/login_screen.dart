import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import 'signup_screen.dart';
import '../../controllers/auth/auth_controller.dart';
import '../widgets/core_button.dart';
import '../widgets/brand_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthController _authController = AuthController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_updateState);
    _passwordFocus.addListener(_updateState);
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _emailFocus.removeListener(_updateState);
    _passwordFocus.removeListener(_updateState);
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isFocused = _emailFocus.hasFocus || _passwordFocus.hasFocus;
    final bool keyboardOpen =
        MediaQuery.of(context).viewInsets.bottom > 15 || isFocused;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: BackgroundWrapper(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
            child: Column(
              children: [
                // Logo — shrinks when keyboard opens
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  height: keyboardOpen ? 40 : 140,
                  child: ShaderMask(
                    shaderCallback: (rect) {
                      return const RadialGradient(
                        center: Alignment.center,
                        radius: 0.5,
                        colors: [Colors.white, Colors.transparent],
                        stops: [0.7, 1.0],
                      ).createShader(rect);
                    },
                    blendMode: BlendMode.dstIn,
                    child: Image.asset(
                      'assets/images/bel_logo.PNG',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  height: keyboardOpen ? 6 : 10,
                ),
                // Brand header — hides when keyboard open
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: keyboardOpen ? 0.0 : 1.0,
                  child: const BrandHeader(),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: keyboardOpen ? 0 : 12,
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: keyboardOpen ? 0.0 : 1.0,
                  child: Text(
                    'The Human Operating System',
                    style: AppFonts.bodyRegular.copyWith(
                      color: Colors.white.withValues(alpha: 0.75),
                      letterSpacing: 2,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  height: keyboardOpen ? 16 : 48,
                ),
                // Extra gap — collapses with keyboard
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: keyboardOpen ? 0 : 32,
                ),

                // Login Form Panel (Glass Effect Card)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.panelElevated.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.accentTeal.withValues(alpha: 0.25),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _emailController,
                        focusNode: _emailFocus,
                        nextFocus: _passwordFocus,
                        hintText: 'Email address',
                        icon: Icons.email_outlined,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        hintText: 'Password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          _authController.login(
                            context,
                            _emailController.text.trim(),
                            _passwordController.text.trim(),
                          );
                        },
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.accentTeal.withValues(alpha: 0.7),
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 32),

                      // LOGIN BUTTON with Action Chain
                      ValueListenableBuilder<bool>(
                        valueListenable: _authController.isLoading,
                        builder: (context, isLoading, child) {
                          return CoreButton(
                            text: 'LOGIN',
                            isLoading: isLoading,
                            width: double.infinity,
                            height: 56,
                            onTap: () {
                              _authController.login(
                                context,
                                _emailController.text.trim(),
                                _passwordController.text.trim(),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Link to SignUp
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: AppFonts.bodyRegular.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "Sign Up",
                        style: AppFonts.bodyRegular.copyWith(
                          color: AppColors.accentTeal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                // Provide enough static padding so Flutter naturally scrolls the field up smoothly.
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    FocusNode? focusNode,
    FocusNode? nextFocus,
    TextInputAction textInputAction = TextInputAction.next,
    void Function(String)? onSubmitted,
    bool isPassword = false,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: isPassword ? obscureText : false,
      style: AppFonts.inputText,
      cursorColor: AppColors.accentTeal,
      textInputAction: textInputAction,
      onSubmitted:
          onSubmitted ??
          (nextFocus != null
              ? (_) => FocusScope.of(context).requestFocus(nextFocus)
              : null),
      decoration: InputDecoration(
        prefixIcon: Icon(
          icon,
          color: AppColors.accentTeal.withValues(alpha: 0.7),
        ),
        suffixIcon: suffixIcon,
        hintText: hintText,
        hintStyle: AppFonts.inputHint,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 20,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accentTeal, width: 1.5),
        ),
      ),
    );
  }
}
