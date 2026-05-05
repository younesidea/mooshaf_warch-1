import 'dart:math';
import 'package:flutter/material.dart';
import '../core/database_helper.dart';
import 'home_screen.dart';
import 'full_quran_screen.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const SplashScreen({super.key, required this.toggleTheme});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _shimmerController;
  late AnimationController _particleController;

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _logoController,
          curve: const Interval(0.0, 0.4, curve: Curves.easeIn)),
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );
    _textSlide =
        Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );
    _shimmerAnim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _textController.forward();
    });

    _navigateAfterSplash();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _shimmerController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _navigateAfterSplash() async {
    try {
      final progress = await DatabaseHelper().getProgress();
      await Future.delayed(const Duration(milliseconds: 3000));
      if (!mounted) return;

      if (progress != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => FullQuranScreen(
              surahNumber: progress.surahNumber,
              initialAyah: progress.ayahNumber,
              toggleTheme: widget.toggleTheme,
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(toggleTheme: widget.toggleTheme),
          ),
        );
      }
    } catch (e) {
      debugPrint("Splash Navigation Error: $e");
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(toggleTheme: widget.toggleTheme),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A2E18), Color(0xFF0F3D22), Color(0xFF1A6B3C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // خلفية نجمية متحركة
            AnimatedBuilder(
              animation: _particleController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _StarsPainter(_particleController.value),
                  size: MediaQuery.of(context).size,
                );
              },
            ),

            // الزخارف الإسلامية
            Positioned(
              top: -80,
              right: -80,
              child: Opacity(
                opacity: 0.06,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -60,
              child: Opacity(
                opacity: 0.06,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ),

            // المحتوى المركزي
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // الشعار
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: _buildLogo(),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // النصوص
                  SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        children: [
                           // اسم التطبيق بتأثير شيمر
                          AnimatedBuilder(
                            animation: _shimmerAnim,
                            builder: (context, child) {
                              return ShaderMask(
                                shaderCallback: (bounds) {
                                  return LinearGradient(
                                    colors: const [
                                      Colors.white,
                                      Color(0xFFD4AF37),
                                      Colors.white,
                                    ],
                                    stops: [
                                      (_shimmerAnim.value - 0.3).clamp(0.0, 1.0),
                                      _shimmerAnim.value.clamp(0.0, 1.0),
                                      (_shimmerAnim.value + 0.3).clamp(0.0, 1.0),
                                    ],
                                  ).createShader(bounds);
                                },
                                child: const Text(
                                  'مصحف ورش',
                                  style: TextStyle(
                                    fontSize: 42,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Amiri',
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 8), // فراغ بسيط

                          const Text(
                            'برواية ورش عن نافع',
                            style: TextStyle(
                              fontSize: 18,
                              color: Color(0xFFD4AF37),
                              fontFamily: 'Amiri',
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 80), // زيادة المسافة قبل المؤشر

                  // مؤشر تحميل أنيق
                  FadeTransition(
                    opacity: _textFade,
                    child: _buildLoadingIndicator(),
                  ),
                ],
              ),
            ),

            // النص السفلي
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _textFade,
                child: Column(
                  children: [
                    Text(
                      'صدقة جارية',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.45),
                        fontSize: 13,
                        fontFamily: 'Amiri',
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'إسلام سعدان',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFFD4AF37).withOpacity(0.6),
                        fontSize: 14,
                        fontFamily: 'Amiri',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF2E8B57), Color(0xFF1A6B3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: const Color(0xFFD4AF37),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withOpacity(0.35),
            blurRadius: 30,
            spreadRadius: 4,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.menu_book_rounded,
          size: 58,
          color: Color(0xFFD4AF37),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Column(
      children: [
        SizedBox(
          width: 180,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AnimatedBuilder(
              animation: _shimmerController,
              builder: (context, _) {
                return LinearProgressIndicator(
                  backgroundColor: Colors.white.withOpacity(0.15),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFD4AF37),
                  ),
                  minHeight: 3,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'جاري التحميل...',
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 13,
            fontFamily: 'Amiri',
          ),
        ),
      ],
    );
  }
}

class _StarsPainter extends CustomPainter {
  final double progress;
  static final List<_Star> _stars = List.generate(
    50,
    (i) => _Star(
      x: Random(i * 17).nextDouble(),
      y: Random(i * 31).nextDouble(),
      size: Random(i * 7).nextDouble() * 2.5 + 0.5,
      phase: Random(i * 13).nextDouble() * 2 * pi,
    ),
  );

  _StarsPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    for (final star in _stars) {
      final opacity = (sin(progress * 2 * pi + star.phase) * 0.3 + 0.4)
          .clamp(0.1, 0.7);
      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _Star {
  final double x, y, size, phase;
  const _Star(
      {required this.x,
      required this.y,
      required this.size,
      required this.phase});
}
