import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../auth/auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  int _currentPage = 0;
  final int _totalPages = 5;
  
  late final AnimationController _fadeController;
  late final AnimationController _slideController;
  late final AnimationController _buttonScaleController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  
  // For button pulse animation
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _buttonScaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeController.forward();
    _slideController.forward();
  }
  
  void _animatePageTransition() {
    _fadeController.reset();
    _slideController.reset();
    _fadeController.forward();
    _slideController.forward();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      setState(() {
        _currentPage++;
      });
      _animatePageTransition();
      // Trigger button press animation
      _buttonScaleController.forward().then((_) => _buttonScaleController.reverse());
    } else {
      _skipOnboarding();
    }
  }

  void _skipOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _buttonScaleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131315), // surface
      body: Stack(
        children: [
          // Atmospheric glow effects using design system colors
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB4AA).withOpacity(0.08), // primary
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: const Color(0xFFADC6FF).withOpacity(0.06), // secondary
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 200,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB874).withOpacity(0.05), // tertiary
                shape: BoxShape.circle,
              ),
            ),
          ),
          
          // Main content
          SafeArea(
            child: Column(
              children: [
                // App bar with glassmorphic effect
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, // margin-mobile
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFFFB4AA).withOpacity(0.2),
                              const Color(0xFFFFB4AA).withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFFB4AA).withOpacity(0.15),
                            width: 0.5,
                          ),
                        ),
                        child: Icon(
                          Icons.emergency,
                          color: const Color(0xFFFFB4AA), // primary
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'ResQLink',
                        style: TextStyle(
                          color: const Color(0xFFE4E2E4), // on-surface
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Main card
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20), // margin-mobile
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  const Color(0xFF1F1F21).withOpacity(0.9), // surface-container
                                  const Color(0xFF1B1B1D).withOpacity(0.7), // surface-container-low
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24), // rounded-xl
                              border: Border.all(
                                color: const Color(0xFF5D3F3B).withOpacity(0.3), // outline-variant
                                width: 0.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.4),
                                  blurRadius: 30,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(height: 32),
                                
                                // Dynamic icon with pulse animation
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    // Outer glow ring
                                    AnimatedBuilder(
                                      animation: _pulseController,
                                      builder: (context, child) {
                                        return Container(
                                          width: 140,
                                          height: 140,
                                          decoration: BoxDecoration(
                                            gradient: RadialGradient(
                                              colors: [
                                                const Color(0xFFFFB4AA).withOpacity(0.3 - _pulseController.value * 0.15),
                                                Colors.transparent,
                                              ],
                                              stops: const [0.3, 1.0],
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: child,
                                        );
                                      },
                                      child: Container(
                                        width: 130,
                                        height: 130,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              const Color(0xFFFFB4AA).withOpacity(0.2), // primary
                                              const Color(0xFFFFB874).withOpacity(0.1), // tertiary
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: TweenAnimationBuilder(
                                          tween: Tween<double>(begin: 0, end: 1),
                                          duration: const Duration(milliseconds: 500),
                                          curve: Curves.elasticOut,
                                          builder: (context, value, child) {
                                            return Transform.scale(
                                              scale: value,
                                              child: child,
                                            );
                                          },
                                          child: Icon(
                                            _getIconForPage(),
                                            size: 64,
                                            color: const Color(0xFFFFB4AA), // primary
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Checkmark badge
                                    Positioned(
                                      bottom: -6,
                                      right: -6,
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: const [
                                              Color(0xFFADC6FF), // secondary
                                              Color(0xFF4B8EFF), // secondary-container
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFADC6FF).withOpacity(0.4),
                                              blurRadius: 12,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.check_circle,
                                          size: 20,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                
                                const SizedBox(height: 32),
                                
                                // Dynamic title
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 28),
                                  child: Text(
                                    _getTitleForPage(),
                                    style: const TextStyle(
                                      color: Color(0xFFE4E2E4), // on-surface
                                      fontSize: 28, // headline-lg-mobile
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.5,
                                      fontFamily: 'Inter',
                                      height: 1.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                
                                const SizedBox(height: 16),
                                
                                // Dynamic description
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 32),
                                  child: Text(
                                    _getDescriptionForPage(),
                                    style: const TextStyle(
                                      color: Color(0xFFE7BDB7), // on-surface-variant
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      fontFamily: 'Inter',
                                      height: 1.5,
                                      letterSpacing: 0.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                
                                const SizedBox(height: 40),
                                
                                // Page indicator with design system colors
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    _totalPages,
                                    (index) {
                                      final isActive = index == _currentPage;
                                      return AnimatedContainer(
                                        duration: const Duration(milliseconds: 250),
                                        margin: const EdgeInsets.symmetric(horizontal: 5),
                                        width: isActive ? 32 : 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          gradient: isActive
                                              ? const LinearGradient(
                                                  colors: [
                                                    Color(0xFFFFB4AA), // primary
                                                    Color(0xFFFFB874), // tertiary
                                                  ],
                                                )
                                              : null,
                                          color: isActive
                                              ? null
                                              : const Color(0xFF5D3F3B).withOpacity(0.5), // outline-variant
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                
                                const SizedBox(height: 40),
                                
                                // Next button - taller and more aesthetic
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 28),
                                  child: AnimatedBuilder(
                                    animation: _buttonScaleController,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: 1 - (_buttonScaleController.value * 0.03),
                                        child: child,
                                      );
                                    },
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: 64, // taller button (was 56)
                                      child: ElevatedButton(
                                        onPressed: _nextPage,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: Colors.white,
                                          shadowColor: Colors.transparent,
                                          elevation: 0,
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(32), // rounded-full style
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
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                _currentPage == _totalPages - 1 ? 'GET STARTED' : 'NEXT',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 1.2,
                                                  fontFamily: 'Inter',
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              AnimatedContainer(
                                                duration: const Duration(milliseconds: 200),
                                                transform: _currentPage == _totalPages - 1 
                                                    ? Matrix4.identity()
                                                    : Matrix4.rotationZ(0),
                                                child: Icon(
                                                  _currentPage == _totalPages - 1 
                                                      ? Icons.check_circle_rounded 
                                                      : Icons.arrow_forward_rounded,
                                                  size: 22,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(height: 16),
                                
                                // Skip button with subtle design
                                TextButton(
                                  onPressed: _skipOnboarding,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    minimumSize: const Size(44, 44), // touch-target-min
                                  ),
                                  child: Text(
                                    'Skip Introduction',
                                    style: TextStyle(
                                      color: const Color(0xFFE7BDB7).withOpacity(0.7), // on-surface-variant
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.5,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForPage() {
    const icons = [
      Icons.shield_rounded,
      Icons.flash_on_rounded,
      Icons.location_on_rounded,
      Icons.people_rounded,
      Icons.verified_rounded,
    ];
    return icons[_currentPage % icons.length];
  }

  String _getTitleForPage() {
    const titles = [
      'Emergency Ready',
      'Lightning Fast',
      'Pinpoint Accurate',
      'Community Driven',
      'Always Protected',
    ];
    return titles[_currentPage];
  }

  String _getDescriptionForPage() {
    const descriptions = [
      'Instant access to emergency services when you need them most. Your safety is our priority, 24/7.',
      'Connect with responders in seconds. Every moment counts, and we\'ve optimized for maximum speed.',
      'Share your exact location automatically. Help arrives precisely where you need it, every time.',
      'Join a network of trained responders in your area. Together, we respond faster and save lives.',
      'Your safety is our mission. Real-time updates and monitoring keep you informed and protected.',
    ];
    return descriptions[_currentPage];
  }
}