import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../presentation/theme/app_theme.dart';
import '../../../presentation/theme/colors.dart';
import '../../../presentation/theme/text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoAnimationController;
  late AnimationController _particleAnimationController;
  late AnimationController _glowAnimationController;
  late AnimationController _progressAnimationController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _progressAnimation;
  late Animation<Offset> _particleAnimation1;
  late Animation<Offset> _particleAnimation2;
  late Animation<Offset> _particleAnimation3;

  bool _isInitialized = false;
  String _loadingText = 'Initialisation de FACAM Maintenance...';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startSplashSequence();
  }

  void _initializeAnimations() {
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _particleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    
    _glowAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );
    
    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: Curves.elasticOut,
      ),
    );
    
    _logoOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );
    
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _glowAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _progressAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _particleAnimation1 = Tween<Offset>(
      begin: const Offset(-2.0, 2.0),
      end: const Offset(2.0, -2.0),
    ).animate(
      CurvedAnimation(
        parent: _particleAnimationController,
        curve: Curves.linear,
      ),
    );
    
    _particleAnimation2 = Tween<Offset>(
      begin: const Offset(2.0, -1.0),
      end: const Offset(-2.0, 1.0),
    ).animate(
      CurvedAnimation(
        parent: _particleAnimationController,
        curve: Curves.linear,
      ),
    );
    
    _particleAnimation3 = Tween<Offset>(
      begin: const Offset(-1.0, -2.0),
      end: const Offset(1.0, 2.0),
    ).animate(
      CurvedAnimation(
        parent: _particleAnimationController,
        curve: Curves.linear,
      ),
    );
  }

  Future<void> _startSplashSequence() async {
    _logoAnimationController.forward();
    _glowAnimationController.repeat(reverse: true);
    _particleAnimationController.repeat();
    await _performInitialization();
    if (mounted) {
      await _navigateToNextScreen();
    }
  }

  Future<void> _performInitialization() async {
    final initializationSteps = [
      {'text': 'Vérification de l\'authentification...', 'duration': 900},
      {'text': 'Chargement des préférences utilisateur...', 'duration': 800},
      {'text': 'Récupération du catalogue des équipements...', 'duration': 1000},
      {'text': 'Préparation des données hors ligne...', 'duration': 900},
      {'text': 'Finalisation de la configuration...', 'duration': 700},
    ];
    
    _progressAnimationController.forward();
    
    for (int i = 0; i < initializationSteps.length; i++) {
      if (!mounted) return;
      
      setState(() {
        _loadingText = initializationSteps[i]['text'] as String;
        _progress = (i + 1) / initializationSteps.length;
      });
      
      await Future.delayed(
        Duration(milliseconds: initializationSteps[i]['duration'] as int),
      );
    }
    
    setState(() {
      _isInitialized = true;
      _loadingText = 'Bienvenue sur FACAM Maintenance';
    });
    
    await Future.delayed(const Duration(milliseconds: 700));
  }

  Future<void> _navigateToNextScreen() async {
    // HapticFeedback.lightImpact(); // Décommenter si vous avez le package haptic_feedback
    final isAuthenticated = await _checkAuthenticationStatus();
    
    if (mounted) {
      if (isAuthenticated) {
        Navigator.pushReplacementNamed(context, '/main-dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  Future<bool> _checkAuthenticationStatus() async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Ici vous devriez vérifier le statut d'authentification réel
    // Pour l'instant, on retourne false pour rediriger vers la page de login
    return false;
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _particleAnimationController.dispose();
    _glowAnimationController.dispose();
    _progressAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.background,
        ),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: _buildBackgroundDecoration(),
          child: SafeArea(
            child: Stack(
              children: [
                _buildParticleSystem(screenWidth, screenHeight),
                _buildMainContent(),
                _buildLoadingSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildBackgroundDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.primary.withOpacity(0.1),
          AppColors.secondary.withOpacity(0.05),
          AppColors.primary.withOpacity(0.1),
        ],
        stops: const [0.0, 0.5, 1.0],
      ),
    );
  }

  Widget _buildParticleSystem(double screenWidth, double screenHeight) {
    return AnimatedBuilder(
      animation: _particleAnimationController,
      builder: (context, child) {
        return Stack(
          children: [
            _buildParticle(_particleAnimation1, 0.6, screenWidth * 0.05, screenWidth, screenHeight),
            _buildParticle(_particleAnimation2, 0.4, screenWidth * 0.04, screenWidth, screenHeight),
            _buildParticle(_particleAnimation3, 0.8, screenWidth * 0.06, screenWidth, screenHeight),
          ],
        );
      },
    );
  }

  Widget _buildParticle(
    Animation<Offset> animation,
    double opacity,
    double size,
    double screenWidth,
    double screenHeight,
  ) {
    return Positioned(
      left: screenWidth * 0.5 + (animation.value.dx * screenWidth * 0.1),
      top: screenHeight * 0.4 + (animation.value.dy * screenHeight * 0.1),
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.primary.withOpacity(0.6),
                AppColors.primary.withOpacity(0.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildAnimatedLogo(),
          const SizedBox(height: 16),
          _buildAppTitle(),
          const SizedBox(height: 8),
          _buildSubtitle(),
        ],
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _logoAnimationController,
        _glowAnimationController,
      ]),
      builder: (context, child) {
        return Transform.scale(
          scale: _logoScaleAnimation.value,
          child: Opacity(
            opacity: _logoOpacityAnimation.value,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withOpacity(_glowAnimation.value * 0.8),
                    AppColors.primary.withOpacity(_glowAnimation.value * 0.4),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7, 1.0],
                ),
              ),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  border: Border.all(
                    color: AppColors.primary,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(_glowAnimation.value * 0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.settings,
                    color: AppColors.primary,
                    size: 50,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppTitle() {
    return AnimatedBuilder(
      animation: _logoOpacityAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _logoOpacityAnimation.value,
          child: Text(
            'FACAM Maintenance',
            style: AppTextStyles.headlineLarge.copyWith(
              color: AppColors.onBackground,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }

  Widget _buildSubtitle() {
    return AnimatedBuilder(
      animation: _logoOpacityAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _logoOpacityAnimation.value * 0.8,
          child: Text(
            'Gestion de la maintenance industrielle',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.onSurface.withOpacity(0.7),
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }

  Widget _buildLoadingSection() {
    return Positioned(
      bottom: 60,
      left: 24,
      right: 24,
      child: Column(
        children: [
          _buildProgressIndicator(),
          const SizedBox(height: 16),
          _buildLoadingText(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        return Column(
          children: [
            Container(
              width: double.infinity,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _progress,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(_progress * 100).toInt()}%',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_isInitialized)
                  Icon(
                    Icons.check_circle,
                    color: AppColors.success,
                    size: 16,
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingText() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        _loadingText,
        key: ValueKey(_loadingText),
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.onSurface.withOpacity(0.8),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
