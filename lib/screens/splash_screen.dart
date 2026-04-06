import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/painters.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _fadeCtrl;
  late AnimationController _ecgCtrl;
  late AnimationController _exitCtrl;

  late Animation<double> _pulseAnim;
  late Animation<double> _innerGlow;
  late Animation<double> _fadeIn;
  late Animation<double> _ecgAnim;
  late Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _ecgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _pulseAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut),
    );

    _innerGlow = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut),
    );

    _ecgAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ecgCtrl, curve: Curves.easeInOut),
    );

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _fadeCtrl, curve: Curves.elasticOut),
    );

    // Sequence: fade in → ECG draw → wait → navigate
    Future.delayed(const Duration(milliseconds: 300), () {
      _fadeCtrl.forward();
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      _ecgCtrl.forward();
    });

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/landing');
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _fadeCtrl.dispose();
    _ecgCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SC.bg,
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => CustomPaint(
              painter: SenseBackgroundPainter(animValue: _pulseAnim.value),
              size: MediaQuery.of(context).size,
            ),
          ),

          // Main content
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_fadeCtrl, _pulseCtrl, _ecgCtrl]),
              builder: (_, __) {
                return Opacity(
                  opacity: _fadeIn.value,
                  child: Transform.scale(
                    scale: _logoScale.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo mark
                        _buildLogoMark(),
                        const SizedBox(height: 32),
                        // Brand name
                        _buildBrandName(),
                        const SizedBox(height: 12),
                        // Tagline
                        _buildTagline(),
                        const SizedBox(height: 48),
                        // ECG line
                        _buildEcgLine(),
                        const SizedBox(height: 24),
                        // Loading dots
                        _buildLoadingDots(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoMark() {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer pulse rings
          CustomPaint(
            size: const Size(120, 120),
            painter: PulsePainter(
              animValue: _pulseAnim.value,
              color: SC.cyan,
              ringCount: 3,
            ),
          ),
          // Glow background
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  SC.indigo.withOpacity(0.15 * _innerGlow.value),
                  SC.violet.withOpacity(0.08 * _innerGlow.value),
                  SC.cyan.withOpacity(0.04 * _innerGlow.value),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: SC.indigo.withOpacity(0.2 * _innerGlow.value),
                  blurRadius: 30,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: SC.cyan.withOpacity(0.15 * _innerGlow.value),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
              ],
            ),
          ),
          // Inner circle with gradient border
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SG.violetIndigo,
              boxShadow: SShadow.glow(SC.indigo),
            ),
            child: Center(
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.95),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.6),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandName() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo image
        SizedBox(
          width: 60,
          height: 60,
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(
                'assets/icons/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback text
                  return Center(
                    child: Text(
                      'SENSE',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: SC.indigo,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ShaderMask(
          shaderCallback: (bounds) => SG.brand.createShader(bounds),
          child: Text(
            'SENSE',
            style: GoogleFonts.outfit(
              fontSize: 52,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 8,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTagline() {
    return Text(
      'Neuro-Emotion Monitoring',
      style: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: SC.textMuted,
        letterSpacing: 2.5,
      ),
    );
  }

  Widget _buildEcgLine() {
    return SizedBox(
      width: 200,
      height: 32,
      child: CustomPaint(
        painter: EcgPainter(
          progress: _ecgAnim.value,
          color: SC.cyan,
          strokeWidth: 2.0,
        ),
      ),
    );
  }

  Widget _buildLoadingDots() {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final offset = i / 3;
            final v = (((_pulseCtrl.value + offset) % 1.0 < 0.5) ? 1.0 : 0.3);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SC.cyan.withOpacity(v * 0.8),
              ),
            );
          }),
        );
      },
    );
  }
}
