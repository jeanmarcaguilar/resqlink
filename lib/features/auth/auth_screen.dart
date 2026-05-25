import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'role_selection_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutCubic),
    );
    
    _fadeController.forward();
    _scaleController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF131315), // surface
              Color(0xFF1F1F21), // surface-container
              Color(0xFF1B1B1D), // surface-container-low
            ],
          ),
        ),
        child: Stack(
          children: [
            // Atmospheric glow effects
            Positioned(
              top: -150,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB4AA).withOpacity(0.08), // primary
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFB4AA).withOpacity(0.08),
                      blurRadius: 120,
                      spreadRadius: 60,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  color: const Color(0xFFADC6FF).withOpacity(0.06), // secondary
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFADC6FF).withOpacity(0.06),
                      blurRadius: 100,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 200,
              right: -50,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB874).withOpacity(0.05), // tertiary
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFB874).withOpacity(0.05),
                      blurRadius: 80,
                      spreadRadius: 40,
                    ),
                  ],
                ),
              ),
            ),
            
            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20), // margin-mobile
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Logo and brand section
                          _buildBrandSection(),
                          
                          const SizedBox(height: 40),
                          
                          // Glassmorphic card
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  const Color(0xFF1F1F21).withOpacity(0.7), // surface-container
                                  const Color(0xFF1B1B1D).withOpacity(0.5), // surface-container-low
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24), // rounded-xl
                              border: Border.all(
                                color: const Color(0xFF5D3F3B).withOpacity(0.3), // outline-variant
                                width: 0.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 30,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Sign In button
                                _buildSignInButton(),
                                
                                const SizedBox(height: 16),
                                
                                // Create Account button
                                _buildSignUpButton(),
                                
                                const SizedBox(height: 24),
                                
                                // Divider
                                _buildDivider(),
                                
                                const SizedBox(height: 24),
                                
                                // Social login options
                                _buildSocialLoginSection(),
                                
                                const SizedBox(height: 20),
                                
                                // Emergency override hint
                                _buildEmergencyHint(),
                              ],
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
      ),
    );
  }
  
  Widget _buildBrandSection() {
    return Column(
      children: [
        // Animated logo container
        TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFB4AA), // primary
                      Color(0xFFFFB874), // tertiary
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFB4AA).withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.emergency,
                  size: 50,
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
        
        const SizedBox(height: 24),
        
        // Brand name with gradient
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Color(0xFFFFB4AA), // primary
              Color(0xFFFFB874), // tertiary
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Text(
            'ResQLink',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              fontFamily: 'Inter',
            ),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Tagline
        const Text(
          'Fast Help. Smart Rescue. Real-Time Safety.',
          style: TextStyle(
            color: Color(0xFFE7BDB7), // on-surface-variant
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
            fontFamily: 'Inter',
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildSignInButton() {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0.1, 0), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                );
              },
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32), // rounded-full
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFB4AA), // primary
                Color(0xFFFFB874), // tertiary
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFB4AA).withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.login_rounded, size: 22),
              SizedBox(width: 12),
              Text(
                'SIGN IN',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSignUpButton() {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        onPressed: () {
          Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) => const RoleSelectionScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0.1, 0), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                );
              },
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFFFB4AA),
          side: const BorderSide(color: Color(0xFFFFB4AA), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add_rounded, size: 22),
            SizedBox(width: 12),
            Text(
              'CREATE ACCOUNT',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: const Color(0xFF5D3F3B).withOpacity(0.3),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR CONTINUE WITH',
            style: TextStyle(
              color: const Color(0xFFAD8883).withOpacity(0.7), // outline
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              fontFamily: 'Inter',
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: const Color(0xFF5D3F3B).withOpacity(0.3),
          ),
        ),
      ],
    );
  }
  
  Widget _buildSocialLoginSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Biometric / Face ID
        _buildSocialButton(
          icon: Icons.face_rounded,
          onPressed: () {
            // Handle biometric authentication
            _authenticateWithBiometrics();
          },
        ),
        const SizedBox(width: 16),
        
        // Google
        _buildSocialButton(
          isImage: true,
          imagePath: 'assets/icons/google.png',
          onPressed: () {
            // Handle Google Sign In
          },
        ),
        const SizedBox(width: 16),
        
        // Facebook
        _buildSocialButton(
          icon: Icons.facebook,
          onPressed: () {
            // Handle Facebook Sign In
          },
        ),
      ],
    );
  }
  
  Widget _buildSocialButton({
    IconData? icon,
    bool isImage = false,
    String? imagePath,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2C), // surface-container-high
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF5D3F3B).withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: isImage && imagePath != null
            ? Image.asset(imagePath, width: 28, height: 28)
            : Icon(icon, size: 28, color: const Color(0xFFADC6FF)), // secondary
        padding: EdgeInsets.zero,
      ),
    );
  }
  
  Widget _buildEmergencyHint() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xFFFFB4AB), // error
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamily: 'Inter',
                letterSpacing: 0.3,
              ),
              children: [
                const TextSpan(
                  text: 'Need immediate help? ',
                  style: TextStyle(
                    color: Color(0xFFAD8883), // outline
                  ),
                ),
                TextSpan(
                  text: 'Emergency Override',
                  style: TextStyle(
                    color: const Color(0xFFFFB4AB), // error
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Future<void> _authenticateWithBiometrics() async {
    final localAuth = LocalAuthentication();
    try {
      final authenticated = await localAuth.authenticate(
        localizedReason: 'Verify your identity to access ResQLink securely',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      
      if (authenticated && mounted) {
        // Handle successful biometric authentication
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication successful!'),
            backgroundColor: Color(0xFF4B8EFF),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric authentication not available'),
            backgroundColor: Color(0xFF93000A),
          ),
        );
      }
    }
  }
}