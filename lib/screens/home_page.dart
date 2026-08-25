import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'dart:ui';

import '../api_service.dart';
import '../widgets/find_route_button.dart';
import '../widgets/location_input.dart';
import 'route_screen.dart';

// ignore_for_file: directives_ordering

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final currentController = TextEditingController();
  final destinationController = TextEditingController();

  bool isLoading = false;
  double _heroProgress = 0;

  String safetyScore = '--';
  String nodesTraversed = '--';
  String distance = '--';
  String estimatedTime = '--';
  String riskLevel = '--';
  String streetLights = '--';
  String policeNearby = '--';
  String hospitalsNearby = '--';

  double? startLat;
  double? startLon;
  double? endLat;
  double? endLon;

  List<LatLng> routePoints = [];
  Map<String, dynamic> routeData = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _heroProgress = 1;
      });
    });
  }

  Future<void> getRoute() async {
    try {
      setState(() {
        isLoading = true;
      });

      final start = await ApiService.searchLocation(
        currentController.text,
      );
      final end = await ApiService.searchLocation(
        destinationController.text,
      );

      startLat = start['lat'];
      startLon = start['lon'];
      endLat = end['lat'];
      endLon = end['lon'];

      final route = await ApiService.getSafestRoute(
        startLat!,
        startLon!,
        endLat!,
        endLon!,
      );
      routeData = route;
      final List<Map<String, dynamic>> safetyPoints =
          List<Map<String, dynamic>>.from(route['safety_points'] ?? []);

      routePoints = [];
      for (var point in route['route']) {
        routePoints.add(
          LatLng(
            point['lat'],
            point['lon'],
          ),
        );
      }

      safetyScore = route['average_safety'].toString();
      nodesTraversed = route['nodes_traversed'].toString();
      distance = route['distance_km'].toString();
      estimatedTime = route['estimated_time'].toString();
      riskLevel = route['risk_level'].toString();
      streetLights = route['street_lights'].toString();
      policeNearby = route['police_nearby'].toString();
      hospitalsNearby = route['hospitals_nearby'].toString();

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      if (!mounted) {
        return;
      }

      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 650),
          pageBuilder: (_, animation, secondaryAnimation) => RouteScreen(
            routePoints: routePoints,
            startLat: startLat,
            startLon: startLon,
            endLat: endLat,
            endLon: endLon,
            routeData: routeData,
            safetyScore: safetyScore,
            nodesTraversed: nodesTraversed,
            distance: distance,
            estimatedTime: estimatedTime,
            riskLevel: riskLevel,
            streetLights: streetLights,
            policeNearby: policeNearby,
            hospitalsNearby: hospitalsNearby,
            safetyPoints: safetyPoints,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.06, 0.04),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
  void dispose() {
    currentController.dispose();
    destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 840;
    final padding = width > 1200 ? 40.0 : 20.0;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _HomeBackdrop(),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: AnimatedOpacity(
                    opacity: _heroProgress,
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOut,
                    child: AnimatedSlide(
                      offset: Offset(0, _heroProgress == 1 ? 0 : 0.04),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      child: isWide
                          ? _buildWideLayout(context)
                          : _buildNarrowLayout(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNarrowLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeroPanel(
          currentController: currentController,
          destinationController: destinationController,
        ),
        const SizedBox(height: 20),
        _SearchCard(
          currentController: currentController,
          destinationController: destinationController,
          isLoading: isLoading,
          onPressed: getRoute,
        ),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 11,
          child: _HeroPanel(
            currentController: currentController,
            destinationController: destinationController,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 8,
          child: _SearchCard(
            currentController: currentController,
            destinationController: destinationController,
            isLoading: isLoading,
            onPressed: getRoute,
          ),
        ),
      ],
    );
  }
}

class _HomeBackdrop extends StatelessWidget {
  const _HomeBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8FBFF),
            Color(0xFFEFF4FF),
            Color(0xFFF7F0FF),
            Color(0xFFFDFDFE),
          ],
          stops: [0.0, 0.34, 0.74, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -140,
            left: -120,
            child: _BackdropOrb(
              size: 280,
              color: const Color(0xFF7C3AED).withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            top: 120,
            right: -140,
            child: _BackdropOrb(
              size: 260,
              color: const Color(0xFF06B6D4).withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            bottom: -100,
            left: 40,
            child: _BackdropOrb(
              size: 220,
              color: const Color(0xFFF472B6).withValues(alpha: 0.08),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackdropOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _BackdropOrb({
    required this.size,
    required this.color,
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
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  final TextEditingController currentController;
  final TextEditingController destinationController;

  const _HeroPanel({
    required this.currentController,
    required this.destinationController,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.88),
                Colors.white.withValues(alpha: 0.70),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.8),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
                blurRadius: 34,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Hero(
                    tag: 'guardian-shield-hero',
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF5B4BFF),
                            Color(0xFF06B6D4),
                            Color(0xFFF472B6),
                          ],
                        ),
                      ),
                      child: const Icon(
                        Icons.shield_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guardian Map',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.8,
                                color: const Color(0xFF0F172A),
                              ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Premium route intelligence for safer journeys.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF475569),
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: const [
                  _StatusChip(icon: Icons.lock_rounded, label: 'Safe by design'),
                  _StatusChip(icon: Icons.route_rounded, label: 'Fastest safe route'),
                  _StatusChip(icon: Icons.location_on_rounded, label: 'Live map ready'),
                ],
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 460;
                  return compact
                      ? Column(
                          children: [
                            _HeroMetric(
                              value: '24/7',
                              label: 'live monitoring',
                              accent: Color(0xFF7C3AED),
                            ),
                            const SizedBox(height: 12),
                            _HeroMetric(
                              value: '60 FPS',
                              label: 'smooth visuals',
                              accent: Color(0xFF06B6D4),
                            ),
                          ],
                        )
                      : const Row(
                          children: [
                            Expanded(
                              child: _HeroMetric(
                                value: '24/7',
                                label: 'live monitoring',
                                accent: Color(0xFF7C3AED),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _HeroMetric(
                                value: '60 FPS',
                                label: 'smooth visuals',
                                accent: Color(0xFF06B6D4),
                              ),
                            ),
                          ],
                        );
                },
              ),
              const SizedBox(height: 20),
              Text(
                'The redesigned shell keeps the map and route logic intact while presenting a more premium, futuristic navigation experience.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF475569),
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchCard extends StatelessWidget {
  final TextEditingController currentController;
  final TextEditingController destinationController;
  final bool isLoading;
  final VoidCallback onPressed;

  const _SearchCard({
    required this.currentController,
    required this.destinationController,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.92),
                Colors.white.withValues(alpha: 0.78),
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.76),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF5B4BFF), Color(0xFF06B6D4)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.explore_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Plan a route',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Enter your start and destination to generate the safest route.',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LocationInput(
                controller: currentController,
                icon: Icons.my_location_rounded,
                label: 'Current Location',
              ),
              const SizedBox(height: 16),
              LocationInput(
                controller: destinationController,
                icon: Icons.location_on_rounded,
                label: 'Destination',
              ),
              const SizedBox(height: 18),
              FindRouteButton(
                isLoading: isLoading,
                onPressed: onPressed,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF0F172A).withValues(alpha: 0.05),
                      const Color(0xFF7C3AED).withValues(alpha: 0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5B4BFF).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 18,
                        color: Color(0xFF5B4BFF),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Glass UI, animated surfaces, and responsive layout are enabled across devices.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatusChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF5B4BFF)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String value;
  final String label;
  final Color accent;

  const _HeroMetric({
    required this.value,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.72),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}



