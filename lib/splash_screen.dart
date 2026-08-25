import 'dart:async';
import 'dart:math' as math;

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';

import 'screens/home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _timer = Timer(const Duration(seconds: 4), () {
      if (!mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 700),
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomePage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _SplashBackdrop(),
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final pulse = 0.5 + (controller.value * 0.5);
              final floatOffset = math.sin(controller.value * math.pi * 2) * 8;
              return Stack(
                children: [
                  Positioned(
                    top: size.height * 0.12,
                    left: size.width * 0.08,
                    child: _GlowOrb(
                      size: 140,
                      opacity: 0.26 + (pulse * 0.1),
                    ),
                  ),
                  Positioned(
                    right: size.width * 0.05,
                    top: size.height * 0.18,
                    child: _GlowOrb(
                      size: 96,
                      opacity: 0.18 + (pulse * 0.08),
                    ),
                  ),
                  Positioned(
                    bottom: size.height * 0.18,
                    left: size.width * 0.12,
                    child: _GlowOrb(
                      size: 110,
                      opacity: 0.16 + (pulse * 0.08),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.translate(
                          offset: Offset(0, floatOffset),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.75, end: 1.0),
                            duration: const Duration(milliseconds: 1200),
                            curve: Curves.easeOutBack,
                            builder: (context, scale, child) {
                              return Transform.scale(scale: scale, child: child);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  colors: [
                                    const Color(0xFF06B6D4).withValues(alpha: 0.88),
                                    const Color(0xFF7C3AED).withValues(alpha: 0.92),
                                    const Color(0xFFF472B6).withValues(alpha: 0.9),
                                    const Color(0xFF06B6D4).withValues(alpha: 0.88),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF7C3AED)
                                        .withValues(alpha: 0.32),
                                    blurRadius: 36,
                                    offset: const Offset(0, 18),
                                  ),
                                ],
                              ),
                              child: Container(
                                width: 138,
                                height: 138,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.34),
                                      Colors.white.withValues(alpha: 0.06),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.38),
                                    width: 1.4,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.shield_rounded,
                                  size: 72,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        AnimatedTextKit(
                          totalRepeatCount: 1,
                          animatedTexts: [
                            TyperAnimatedText(
                              'GUARDIAN MAP',
                              speed: const Duration(milliseconds: 90),
                              textStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 35,
                                letterSpacing: 3.0,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AnimatedOpacity(
                          opacity: controller.value > 0.15 ? 1 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: const Text(
                            'Safer roads, smarter navigation, premium calm',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFD6E2FF),
                              fontSize: 15,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        _LoadingRail(progress: controller.value),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SplashBackdrop extends StatelessWidget {
  const _SplashBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF050816),
            Color(0xFF101A3A),
            Color(0xFF331B63),
            Color(0xFF0B1224),
          ],
          stops: [0.0, 0.36, 0.72, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ParticlePainter(),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.15, -0.25),
                    radius: 1.2,
                    colors: [
                      const Color(0xFF7C3AED).withValues(alpha: 0.16),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final double opacity;

  const _GlowOrb({
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              const Color(0xFF8B5CF6).withValues(alpha: opacity),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingRail extends StatelessWidget {
  final double progress;

  const _LoadingRail({
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 2.8,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF8BE9FD),
              ),
              backgroundColor: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Booting premium navigation',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final particles = <Offset>[
      Offset(size.width * 0.16, size.height * 0.22),
      Offset(size.width * 0.74, size.height * 0.12),
      Offset(size.width * 0.84, size.height * 0.58),
      Offset(size.width * 0.28, size.height * 0.74),
      Offset(size.width * 0.56, size.height * 0.82),
      Offset(size.width * 0.92, size.height * 0.28),
      Offset(size.width * 0.08, size.height * 0.62),
    ];

    for (var index = 0; index < particles.length; index++) {
      final radius = 1.8 + (index % 3) * 1.2;
      paint.color = Colors.white.withValues(alpha: 0.08 + (index % 4) * 0.02);
      canvas.drawCircle(particles[index], radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
