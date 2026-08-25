import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../widgets/map_widget.dart';

class SafetyDashboardPage extends StatefulWidget {
  final Map<String, dynamic> routeData;
  final List<LatLng> routePoints;
  final double? startLat;
  final double? startLon;
  final double? endLat;
  final double? endLon;
  final LatLng? currentLocation;
  final String safetyScore;
  final String distance;
  final String estimatedTime;
  final String riskLevel;
  final String streetLights;
  final String policeNearby;
  final String hospitalsNearby;
  final String nodesTraversed;
  final List<Map<String, dynamic>> safetyPoints;
  final String remainingDistance;
  final String remainingEta;

  const SafetyDashboardPage({
    super.key,
    required this.routeData,
    required this.routePoints,
    required this.startLat,
    required this.startLon,
    required this.endLat,
    required this.endLon,
    required this.currentLocation,
    required this.safetyScore,
    required this.distance,
    required this.estimatedTime,
    required this.riskLevel,
    required this.streetLights,
    required this.policeNearby,
    required this.hospitalsNearby,
    required this.nodesTraversed,
    required this.safetyPoints,
    required this.remainingDistance,
    required this.remainingEta,
  });

  @override
  State<SafetyDashboardPage> createState() => _SafetyDashboardPageState();
}

class _SafetyDashboardPageState extends State<SafetyDashboardPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _ready = false;
  int _refreshTick = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _ready = true);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() => _refreshTick += 1);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final contentWidth = width > 1440 ? 1380.0 : width - 32;
    final isDesktop = width >= 1100;
    final isTablet = width >= 720 && width < 1100;
    final gap = width >= 1100 ? 16.0 : 14.0;
    final score = _routeScoreValue();
    final risk = _routeRiskLabel();

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF040816),
              Color(0xFF071126),
              Color(0xFF0B1C3A),
              Color(0xFF101A33),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -120,
              left: -80,
              child: _GlowOrb(
                size: 260,
                colors: [
                  const Color(0xFF7C3AED).withValues(alpha: 0.22),
                  Colors.transparent,
                ],
              ),
            ),
            Positioned(
              top: 100,
              right: -110,
              child: _GlowOrb(
                size: 280,
                colors: [
                  const Color(0xFF06B6D4).withValues(alpha: 0.20),
                  Colors.transparent,
                ],
              ),
            ),
            SafeArea(
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  child: KeyedSubtree(
                    key: ValueKey(_refreshTick),
                    child: AnimatedOpacity(
                      opacity: _ready ? 1 : 0,
                      duration: const Duration(milliseconds: 500),
                      child: AnimatedSlide(
                        offset: Offset(0, _ready ? 0 : 0.03),
                        duration: const Duration(milliseconds: 620),
                        curve: Curves.easeOutCubic,
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            16,
                            16,
                            24 + mq.padding.bottom,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: contentWidth),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _HeaderCard(
                                  pulse: _pulseController,
                                  routeLabel: _routeLabel(),
                                  routeSummary: _routeSummary(),
                                  onBack: () => Navigator.pop(context),
                                  onRefresh: _refresh,
                                ),
                                const SizedBox(height: 18),
                                _HeroCard(
                                  score: score,
                                  riskLabel: risk,
                                  safetyScoreText: _safetyScoreText(),
                                  aiHint: _aiHint(),
                                  hasAiData: _hasAiData(),
                                  routeData: widget.routeData,
                                ),
                                const SizedBox(height: 16),
                                const _SectionTitle(
                                  icon: Icons.grid_view_rounded,
                                  title: 'KPI Overview',
                                  subtitle:
                                      'Actual route values from the current backend response',
                                ),
                                const SizedBox(height: 12),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final tileWidth = _metricTileWidth(
                                      constraints.maxWidth,
                                      isDesktop: isDesktop,
                                      isTablet: isTablet,
                                    );
                                    return Wrap(
                                      spacing: gap,
                                      runSpacing: gap,
                                      children: _metrics()
                                          .map((metric) => SizedBox(
                                                width: tileWidth,
                                                child: _MetricCard(metric: metric),
                                              ))
                                          .toList(growable: false),
                                    );
                                  },
                                ),
                                const SizedBox(height: 18),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final halfWidth = constraints.maxWidth >= 960
                                        ? (constraints.maxWidth - gap) / 2
                                        : constraints.maxWidth;
                                    return Wrap(
                                      spacing: gap,
                                      runSpacing: gap,
                                      children: [
                                        SizedBox(
                                          width: halfWidth,
                                          child: _GlassPanel(
                                            title: 'Safety Factor Analysis',
                                            subtitle:
                                                'Animated bars derived from the current route snapshot',
                                            icon: Icons.bar_chart_rounded,
                                            child: Column(
                                              children: [
                                                ..._factorRows().map(
                                                  (row) => Padding(
                                                    padding: const EdgeInsets.only(
                                                      bottom: 14,
                                                    ),
                                                    child: _FactorBar(row: row),
                                                  ),
                                                ),
                                                Row(
                                                  children: const [
                                                    _MiniLegendChip(
                                                      color: Color(0xFF34D399),
                                                      label: 'High',
                                                    ),
                                                    SizedBox(width: 8),
                                                    _MiniLegendChip(
                                                      color: Color(0xFFFBBF24),
                                                      label: 'Medium',
                                                    ),
                                                    SizedBox(width: 8),
                                                    _MiniLegendChip(
                                                      color: Color(0xFFF87171),
                                                      label: 'Low',
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: halfWidth,
                                          child: _RiskDistributionCard(
                                            safetyPoints: widget.safetyPoints,
                                            fallbackRisk: widget.riskLevel,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 18),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final halfWidth = constraints.maxWidth >= 960
                                        ? (constraints.maxWidth - gap) / 2
                                        : constraints.maxWidth;
                                    return Wrap(
                                      spacing: gap,
                                      runSpacing: gap,
                                      children: [
                                        SizedBox(
                                          width: halfWidth,
                                          child: _RouteAnalyticsCard(
                                            distance: widget.distance,
                                            estimatedTime: widget.estimatedTime,
                                            remainingDistance: widget.remainingDistance,
                                            remainingEta: widget.remainingEta,
                                          ),
                                        ),
                                        SizedBox(
                                          width: halfWidth,
                                          child: _FacilitiesCard(
                                            streetLights: widget.streetLights,
                                            policeNearby: widget.policeNearby,
                                            hospitalsNearby: widget.hospitalsNearby,
                                            routeData: widget.routeData,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 18),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final halfWidth = constraints.maxWidth >= 960
                                        ? (constraints.maxWidth - gap) / 2
                                        : constraints.maxWidth;
                                    return Wrap(
                                      spacing: gap,
                                      runSpacing: gap,
                                      children: [
                                        SizedBox(
                                          width: halfWidth,
                                          child: _CrimeAnalyticsCard(
                                            routeData: widget.routeData,
                                            riskLevel: widget.riskLevel,
                                          ),
                                        ),
                                        SizedBox(
                                          width: halfWidth,
                                          child: _AiInsightCard(
                                            routeData: widget.routeData,
                                            safetyScore: widget.safetyScore,
                                            riskLevel: widget.riskLevel,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 18),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final halfWidth = constraints.maxWidth >= 960
                                        ? (constraints.maxWidth - gap) / 2
                                        : constraints.maxWidth;
                                    return Wrap(
                                      spacing: gap,
                                      runSpacing: gap,
                                      children: [
                                        SizedBox(
                                          width: halfWidth,
                                          child: _RecommendationsCard(
                                            routeData: widget.routeData,
                                            safetyScore: widget.safetyScore,
                                            riskLevel: widget.riskLevel,
                                            streetLights: widget.streetLights,
                                            policeNearby: widget.policeNearby,
                                            hospitalsNearby: widget.hospitalsNearby,
                                            safetyPoints: widget.safetyPoints,
                                          ),
                                        ),
                                        SizedBox(
                                          width: halfWidth,
                                          child: _RoutePreviewCard(
                                            routePoints: widget.routePoints,
                                            startLat: widget.startLat,
                                            startLon: widget.startLon,
                                            endLat: widget.endLat,
                                            endLon: widget.endLon,
                                            currentLocation: widget.currentLocation,
                                            safetyPoints: widget.safetyPoints,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 18),
                                _BackToMapButton(onPressed: () => Navigator.pop(context)),
                              ],
                            ),
                          ),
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
    );
  }
  double _routeScoreValue() {
    final score = _firstDouble([
      'predicted_safety_score',
      'safety_score',
      'average_safety',
    ]);
    if (score != null) {
      return score.clamp(0, 100).toDouble();
    }
    return _parseScore(widget.safetyScore);
  }

  String _safetyScoreText() {
    final raw = _firstString([
      'predicted_safety_score',
      'safety_score',
      'average_safety',
    ]);
    return raw != null && raw.isNotEmpty ? raw : widget.safetyScore;
  }

  String _routeRiskLabel() {
    final raw = _firstString(['risk_level', 'risk', 'riskLevel']);
    if (raw != null && raw.isNotEmpty) {
      return raw.toUpperCase();
    }
    return widget.riskLevel.isNotEmpty ? widget.riskLevel : 'N/A';
  }

  String _routeLabel() {
    final current = _coordinateLabel(
      widget.currentLocation?.latitude,
      widget.currentLocation?.longitude,
    );
    final start = _coordinateLabel(widget.startLat, widget.startLon);
    final end = _coordinateLabel(widget.endLat, widget.endLon);

    if (current != null) {
      return 'Current location: $current';
    }
    if (start != null && end != null) {
      return '$start to $end';
    }
    return 'Selected route snapshot';
  }

  String _routeSummary() {
    return 'Distance ${_displayValue(widget.distance, suffix: ' km')} | Remaining ${_displayValue(widget.remainingDistance, suffix: ' km')} | ETA ${_displayValue(widget.remainingEta, suffix: ' min')}';
  }

  bool _hasAiData() {
    return _firstString(['predicted_safety_score', 'safety_score', 'risk_level']) !=
        null;
  }

  String _aiHint() {
    final predictedScore = _firstString(['predicted_safety_score', 'safety_score']);
    final risk = _firstString(['risk_level']);
    if (predictedScore != null || risk != null) {
      return 'AI-ready route snapshot: ${predictedScore ?? _safetyScoreText()}, ${risk ?? _routeRiskLabel()}';
    }
    return 'AI insight will appear after route analysis.';
  }

  List<_MetricData> _metrics() {
    return [
      _MetricData(
        title: 'Safety Score',
        value: _formatPercent(_routeScoreValue()),
        detail: _routeRiskLabel(),
        icon: Icons.shield_rounded,
        accent: const Color(0xFF22D3EE),
      ),
      _MetricData(
        title: 'Risk Level',
        value: _routeRiskLabel(),
        detail: 'Current route profile',
        icon: Icons.warning_rounded,
        accent: _riskAccent(_routeRiskLabel()),
      ),
      _MetricData(
        title: 'Hospitals Nearby',
        value: _displayValue(widget.hospitalsNearby),
        detail: 'Support facilities',
        icon: Icons.local_hospital_rounded,
        accent: const Color(0xFFF472B6),
      ),
      _MetricData(
        title: 'Police Proximity',
        value: _displayValue(widget.policeNearby),
        detail: 'Nearest support',
        icon: Icons.local_police_rounded,
        accent: const Color(0xFF60A5FA),
      ),
      _MetricData(
        title: 'Streetlights',
        value: _displayValue(widget.streetLights),
        detail: 'Along route',
        icon: Icons.lightbulb_rounded,
        accent: const Color(0xFFFBBF24),
      ),
      _MetricData(
        title: 'Bus Stops',
        value: _displayValue(_firstString(['bus_stops', 'busstop_count', 'busstop_distance'])),
        detail: 'Nearby stops',
        icon: Icons.directions_bus_rounded,
        accent: const Color(0xFF34D399),
      ),
      _MetricData(
        title: 'Crime Score',
        value: _displayValue(_firstString(['crime_score'])),
        detail: 'Current route only',
        icon: Icons.gpp_maybe_rounded,
        accent: const Color(0xFFF87171),
      ),
      _MetricData(
        title: 'Route Distance',
        value: _displayValue(widget.distance, suffix: ' km'),
        detail: 'Current journey',
        icon: Icons.route_rounded,
        accent: const Color(0xFFA78BFA),
      ),
    ];
  }

  List<_FactorRowData> _factorRows() {
    return [
      _FactorRowData(
        label: 'Streetlights',
        displayValue: _displayValue(widget.streetLights),
        score: _countBasedScore(widget.streetLights, scale: 40),
      ),
      _FactorRowData(
        label: 'Police',
        displayValue: _displayValue(widget.policeNearby),
        score: _distanceOrCountScore(widget.policeNearby),
      ),
      _FactorRowData(
        label: 'Hospitals',
        displayValue: _displayValue(widget.hospitalsNearby),
        score: _distanceOrCountScore(widget.hospitalsNearby),
      ),
      _FactorRowData(
        label: 'Bus Stops',
        displayValue: _displayValue(_firstString(['bus_stops', 'busstop_count', 'busstop_distance'])),
        score: _distanceOrCountScore(_firstString(['bus_stops', 'busstop_count', 'busstop_distance'])),
      ),
      _FactorRowData(
        label: 'Crime Safety',
        displayValue: _crimeSafetyDisplay(),
        score: _crimeSafetyScore(),
      ),
      _FactorRowData(
        label: 'Shop Proximity',
        displayValue: _displayValue(_firstString(['shop_distance', 'shop_nearby'])),
        score: _distanceScore(_firstString(['shop_distance', 'shop_nearby'])),
      ),
      _FactorRowData(
        label: 'Restaurant Proximity',
        displayValue: _displayValue(_firstString(['restaurant_distance', 'restaurant_nearby'])),
        score: _distanceScore(_firstString(['restaurant_distance', 'restaurant_nearby'])),
      ),
    ];
  }

  String _crimeSafetyDisplay() {
    final score = _firstDouble(['crime_score']);
    if (score == null) {
      return 'N/A';
    }
    return _formatPercent((100 - score).clamp(0, 100).toDouble());
  }

  double? _crimeSafetyScore() {
    final score = _firstDouble(['crime_score']);
    if (score == null) {
      return null;
    }
    return (100 - score).clamp(0, 100).toDouble();
  }

  double? _countBasedScore(String? raw, {double scale = 100}) {
    final value = _firstDoubleFromRaw(raw);
    if (value == null) {
      return null;
    }
    return (value / scale * 100).clamp(0, 100).toDouble();
  }

  double? _distanceOrCountScore(String? raw) {
    final value = _firstDoubleFromRaw(raw);
    if (value == null) {
      return null;
    }
    if (_looksLikeDistance(raw)) {
      return (100 - (value * 20)).clamp(0, 100).toDouble();
    }
    return (value * 12).clamp(0, 100).toDouble();
  }

  double? _distanceScore(String? raw) {
    final value = _firstDoubleFromRaw(raw);
    if (value == null) {
      return null;
    }
    return (100 - (value * 20)).clamp(0, 100).toDouble();
  }

  bool _looksLikeDistance(String? raw) {
    if (raw == null) {
      return false;
    }
    final lower = raw.toLowerCase();
    return lower.contains('km') || lower.contains('m') || lower.contains('meter');
  }

  String _displayValue(String? value, {String suffix = ''}) {
    final cleaned = value?.trim() ?? '';
    if (cleaned.isEmpty || cleaned.toUpperCase() == 'N/A') {
      return 'N/A';
    }
    if (suffix.isNotEmpty && RegExp(r'^-?\d+(\.\d+)?$').hasMatch(cleaned)) {
      return '$cleaned$suffix';
    }
    return cleaned;
  }

  String _formatPercent(double score) {
    return '${score.toStringAsFixed(score % 1 == 0 ? 0 : 1)}%';
  }

  Color _riskAccent(String risk) {
    final normalized = risk.toLowerCase();
    if (normalized.contains('high')) {
      return const Color(0xFFF87171);
    }
    if (normalized.contains('moderate') || normalized.contains('medium')) {
      return const Color(0xFFFBBF24);
    }
    if (normalized.contains('safe') || normalized.contains('low')) {
      return const Color(0xFF34D399);
    }
    return const Color(0xFF94A3B8);
  }

  String? _firstString(List<String> keys) {
    for (final key in keys) {
      final value = widget.routeData[key];
      if (value == null) {
        continue;
      }
      final text = value.toString().trim();
      if (text.isNotEmpty) {
        return text;
      }
    }
    return null;
  }

  double? _firstDouble(List<String> keys) {
    for (final key in keys) {
      final value = widget.routeData[key];
      final parsed = _toDouble(value);
      if (parsed != null) {
        return parsed;
      }
    }
    return null;
  }

  double? _firstDoubleFromRaw(String? raw) {
    return _toDouble(raw);
  }

  double? _toDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is num) {
      return value.toDouble();
    }
    final text = value.toString().replaceAll(',', '');
    final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(text);
    if (match == null) {
      return null;
    }
    return double.tryParse(match.group(0)!);
  }

  double _parseScore(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned)?.clamp(0, 100).toDouble() ?? 0;
  }

  String? _coordinateLabel(double? lat, double? lon) {
    if (lat == null || lon == null) {
      return null;
    }
    return '${lat.toStringAsFixed(4)}, ${lon.toStringAsFixed(4)}';
  }

  double _metricTileWidth(
    double maxWidth, {
    required bool isDesktop,
    required bool isTablet,
  }) {
    if (isDesktop) {
      return (maxWidth - 3 * 16) / 4;
    }
    if (isTablet) {
      return (maxWidth - 14) / 2;
    }
    return maxWidth;
  }
}
class _HeaderCard extends StatelessWidget {
  final Animation<double> pulse;
  final String routeLabel;
  final String routeSummary;
  final VoidCallback onBack;
  final VoidCallback onRefresh;

  const _HeaderCard({
    required this.pulse,
    required this.routeLabel,
    required this.routeSummary,
    required this.onBack,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      title: 'GUARDIAN MAP',
      subtitle: 'Safety Intelligence Dashboard',
      icon: Icons.shield_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 780;
          final status = AnimatedBuilder(
            animation: pulse,
            builder: (context, child) {
              final glow = 0.18 + (pulse.value * 0.24);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF22D3EE).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: const Color(0xFF22D3EE).withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF22D3EE),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF22D3EE).withValues(alpha: glow),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'System Active',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              );
            },
          );

          final texts = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AI-powered insights for safer journeys',
                style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13.5),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  status,
                  _PillTag(icon: Icons.route_rounded, label: routeLabel),
                  _PillTag(icon: Icons.query_stats_rounded, label: routeSummary),
                ],
              ),
            ],
          );

          final controls = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _GlassSquareButton(icon: Icons.arrow_back_rounded, label: 'Back', onPressed: onBack),
              const SizedBox(width: 10),
              _GlassSquareButton(icon: Icons.refresh_rounded, label: 'Refresh', onPressed: onRefresh),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: texts),
                    const SizedBox(width: 10),
                    controls,
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: texts),
              const SizedBox(width: 16),
              controls,
            ],
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final double score;
  final String riskLabel;
  final String safetyScoreText;
  final String aiHint;
  final bool hasAiData;
  final Map<String, dynamic> routeData;

  const _HeroCard({
    required this.score,
    required this.riskLabel,
    required this.safetyScoreText,
    required this.aiHint,
    required this.hasAiData,
    required this.routeData,
  });

  @override
  Widget build(BuildContext context) {
    final scoreColor = _scoreColor(score);
    final riskColor = _riskAccent(riskLabel);
    final routeHintColor = hasAiData ? const Color(0xFF22D3EE) : const Color(0xFF94A3B8);
    final compact = MediaQuery.sizeOf(context).width < 850;
    final gaugeSize = compact ? 180.0 : 240.0;

    return _GlassPanel(
      title: 'Safety Score',
      subtitle: 'Current safety signal from the live route snapshot',
      icon: Icons.shield_moon_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final centered = constraints.maxWidth < 850;
          final gauge = TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: score / 100),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return SizedBox(
                width: gaugeSize,
                height: gaugeSize,
                child: CustomPaint(
                  painter: _GaugePainter(progress: value),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatScore(score),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 32 : 42,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          riskLabel,
                          style: TextStyle(
                            color: scoreColor,
                            fontSize: compact ? 13 : 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );

          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFF06B6D4)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.shield_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Main Safety Score',
                          style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          safetyScoreText,
                          style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          aiHint,
                          style: TextStyle(
                            color: routeHintColor,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _InlineStatPill(label: 'Risk level', value: riskLabel, accent: riskColor),
                  _InlineStatPill(
                    label: 'AI safety',
                    value: hasAiData ? 'Available' : 'Pending',
                    accent: routeHintColor,
                  ),
                  _InlineStatPill(
                    label: 'Route state',
                    value: routeData.isNotEmpty ? 'Live data' : 'Snapshot',
                    accent: const Color(0xFF38BDF8),
                  ),
                ],
              ),
            ],
          );

          if (centered) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                gauge,
                const SizedBox(height: 18),
                info,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              gauge,
              const SizedBox(width: 18),
              Expanded(child: info),
            ],
          );
        },
      ),
    );
  }

  Color _scoreColor(double score) {
    if (score >= 80) return const Color(0xFF34D399);
    if (score >= 60) return const Color(0xFFFBBF24);
    return const Color(0xFFF87171);
  }

  Color _riskAccent(String risk) {
    final normalized = risk.toLowerCase();
    if (normalized.contains('high')) return const Color(0xFFF87171);
    if (normalized.contains('moderate') || normalized.contains('medium')) return const Color(0xFFFBBF24);
    if (normalized.contains('safe') || normalized.contains('low')) return const Color(0xFF34D399);
    return const Color(0xFF94A3B8);
  }

  String _formatScore(double score) {
    return '${score.toStringAsFixed(score % 1 == 0 ? 0 : 1)}%';
  }
}

class _MetricCard extends StatefulWidget {
  final _MetricData metric;

  const _MetricCard({required this.metric});

  @override
  State<_MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<_MetricCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final metric = widget.metric;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        scale: _hovered ? 1.02 : 1,
        child: _GlassPanel(
          title: metric.title,
          subtitle: metric.detail,
          icon: metric.icon,
          dense: true,
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: metric.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(metric.icon, color: metric.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      metric.detail,
                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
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

class _GlassPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;
  final bool dense;

  const _GlassPanel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: EdgeInsets.all(dense ? 16 : 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.05),
                const Color(0xFF0F172A).withValues(alpha: 0.24),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.16),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFF06B6D4)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
class _FactorBar extends StatelessWidget {
  final _FactorRowData row;

  const _FactorBar({required this.row});

  @override
  Widget build(BuildContext context) {
    final hasValue = row.score != null;
    final progress = (row.score ?? 0).clamp(0, 100).toDouble() / 100;
    final barColor = hasValue ? _factorColor(row.score!) : const Color(0xFF475569).withValues(alpha: 0.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                row.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              row.displayValue,
              style: TextStyle(
                color: hasValue ? barColor : const Color(0xFF94A3B8),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 10,
            color: const Color(0xFF1E293B),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    widthFactor: value,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            barColor.withValues(alpha: 0.95),
                            const Color(0xFF22D3EE).withValues(alpha: 0.9),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
class _RiskDistributionCard extends StatelessWidget {
  final List<Map<String, dynamic>> safetyPoints;
  final String fallbackRisk;

  const _RiskDistributionCard({
    required this.safetyPoints,
    required this.fallbackRisk,
  });

  @override
  Widget build(BuildContext context) {
    final slices = _slices();
    return _GlassPanel(
      title: 'Risk Distribution',
      subtitle: 'Current route composition based on available safety data',
      icon: Icons.donut_large_rounded,
      child: slices.isEmpty
          ? const _EmptyStateCard(
              message: 'No route risk composition is available for this snapshot.',
            )
          : Row(
              children: [
                SizedBox(
                  width: 180,
                  height: 180,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return CustomPaint(
                        painter: _RiskDonutPainter(slices: slices, animation: value),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Route mix',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${slices.fold<int>(0, (sum, item) => sum + item.count)} points',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: slices
                        .map(
                          (slice) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _LegendRow(
                              color: slice.color,
                              title: slice.label,
                              value: '${slice.count}',
                            ),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ),
              ],
            ),
    );
  }

  List<_RiskSlice> _slices() {
    if (safetyPoints.isEmpty) {
      if (fallbackRisk.trim().isEmpty) {
        return const [];
      }
      return [
        _RiskSlice(
          label: fallbackRisk,
          count: 1,
          color: _riskColor(fallbackRisk),
        ),
      ];
    }

    final counts = <String, int>{
      'Very Safe': 0,
      'Safe': 0,
      'Moderate': 0,
      'High Risk': 0,
    };

    for (final point in safetyPoints) {
      final raw = point['level'] ?? point['risk_level'] ?? point['risk'];
      final label = _normalize(raw?.toString());
      counts[label] = (counts[label] ?? 0) + 1;
    }

    return counts.entries
        .where((entry) => entry.value > 0)
        .map(
          (entry) => _RiskSlice(
            label: entry.key,
            count: entry.value,
            color: _riskColor(entry.key),
          ),
        )
        .toList(growable: false);
  }

  String _normalize(String? raw) {
    final value = raw?.trim().toLowerCase() ?? '';
    if (value.contains('very') || value.contains('excellent')) return 'Very Safe';
    if (value.contains('safe') || value.contains('low')) return 'Safe';
    if (value.contains('moderate') || value.contains('medium')) return 'Moderate';
    if (value.contains('high') || value.contains('danger') || value.contains('unsafe')) return 'High Risk';
    return 'Moderate';
  }

  Color _riskColor(String label) {
    final value = label.toLowerCase();
    if (value.contains('very') || value.contains('safe')) return const Color(0xFF34D399);
    if (value.contains('moderate')) return const Color(0xFFFBBF24);
    return const Color(0xFFF87171);
  }
}

class _RouteAnalyticsCard extends StatelessWidget {
  final String distance;
  final String estimatedTime;
  final String remainingDistance;
  final String remainingEta;

  const _RouteAnalyticsCard({
    required this.distance,
    required this.estimatedTime,
    required this.remainingDistance,
    required this.remainingEta,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      title: 'Route Intelligence',
      subtitle: 'Connected to the current route state',
      icon: Icons.route_rounded,
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _MiniMetricBox(label: 'Distance', value: _fmt(distance, 'km')),
          _MiniMetricBox(label: 'Estimated Time', value: _fmt(estimatedTime, 'min')),
          _MiniMetricBox(label: 'Remaining Distance', value: _fmt(remainingDistance, 'km')),
          _MiniMetricBox(label: 'Remaining ETA', value: _fmt(remainingEta, 'min')),
        ],
      ),
    );
  }

  String _fmt(String raw, String suffix) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty || cleaned.toUpperCase() == 'N/A') {
      return 'N/A';
    }
    if (cleaned.toLowerCase().contains(suffix.toLowerCase())) {
      return cleaned;
    }
    return '$cleaned $suffix';
  }
}

class _FacilitiesCard extends StatelessWidget {
  final String streetLights;
  final String policeNearby;
  final String hospitalsNearby;
  final Map<String, dynamic> routeData;

  const _FacilitiesCard({
    required this.streetLights,
    required this.policeNearby,
    required this.hospitalsNearby,
    required this.routeData,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      title: 'Nearby Safety Facilities',
      subtitle: 'Presence and proximity indicators from the live route',
      icon: Icons.health_and_safety_rounded,
      child: Column(
        children: [
          _FacilityRow(
            icon: Icons.local_hospital_rounded,
            title: 'Hospitals',
            value: hospitalsNearby,
            accent: const Color(0xFFF472B6),
            score: _score(hospitalsNearby, distanceSensitive: true),
          ),
          const SizedBox(height: 12),
          _FacilityRow(
            icon: Icons.local_police_rounded,
            title: 'Police Stations',
            value: policeNearby,
            accent: const Color(0xFF60A5FA),
            score: _score(policeNearby, distanceSensitive: true),
          ),
          const SizedBox(height: 12),
          _FacilityRow(
            icon: Icons.lightbulb_rounded,
            title: 'Streetlights',
            value: streetLights,
            accent: const Color(0xFFFBBF24),
            score: _score(streetLights),
          ),
          const SizedBox(height: 12),
          _FacilityRow(
            icon: Icons.directions_bus_rounded,
            title: 'Bus Stops',
            value: _routeValue(['bus_stops', 'busstop_count', 'busstop_distance']),
            accent: const Color(0xFF34D399),
            score: _score(_routeValue(['bus_stops', 'busstop_count', 'busstop_distance'])),
          ),
        ],
      ),
    );
  }

  String _routeValue(List<String> keys) {
    for (final key in keys) {
      final value = routeData[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return 'N/A';
  }

  double? _score(String raw, {bool distanceSensitive = false}) {
    final value = _toDouble(raw);
    if (value == null) {
      return null;
    }
    if (distanceSensitive) {
      return (100 - (value * 20)).clamp(0, 100).toDouble();
    }
    return (value * 12).clamp(0, 100).toDouble();
  }

  double? _toDouble(String raw) {
    final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(raw.replaceAll(',', ''));
    if (match == null) return null;
    return double.tryParse(match.group(0)!);
  }
}

class _CrimeAnalyticsCard extends StatelessWidget {
  final Map<String, dynamic> routeData;
  final String riskLevel;

  const _CrimeAnalyticsCard({
    required this.routeData,
    required this.riskLevel,
  });

  @override
  Widget build(BuildContext context) {
    final crimeScore = _double(['crime_score']);
    final crimeDistance = _string(['crime_distance', 'crime_distance_km']);
    final routeRisk = riskLevel.trim().isEmpty ? 'N/A' : riskLevel;

    return _GlassPanel(
      title: 'Crime Intelligence',
      subtitle: 'Uses only the available current-route crime fields',
      icon: Icons.security_rounded,
      child: Column(
        children: [
          _InlineMetricRow(
            icon: Icons.gpp_maybe_rounded,
            label: 'Crime Score',
            value: crimeScore == null ? 'N/A' : crimeScore.toStringAsFixed(crimeScore % 1 == 0 ? 0 : 1),
            accent: const Color(0xFFF87171),
          ),
          const SizedBox(height: 10),
          _InlineMetricRow(
            icon: Icons.place_rounded,
            label: 'Crime Distance',
            value: crimeDistance ?? 'N/A',
            accent: const Color(0xFF60A5FA),
          ),
          const SizedBox(height: 10),
          _InlineMetricRow(
            icon: Icons.warning_amber_rounded,
            label: 'Risk Indicator',
            value: routeRisk,
            accent: _riskAccent(routeRisk),
          ),
          const SizedBox(height: 12),
          const _EmptyStateCard(
            message: 'If crime history is not provided by the backend, the dashboard keeps this section limited to the current snapshot.',
          ),
        ],
      ),
    );
  }

  String? _string(List<String> keys) {
    for (final key in keys) {
      final value = routeData[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  double? _double(List<String> keys) {
    for (final key in keys) {
      final value = routeData[key];
      if (value is num) return value.toDouble();
      final parsed = _toDouble(value?.toString() ?? '');
      if (parsed != null) return parsed;
    }
    return null;
  }

  double? _toDouble(String value) {
    final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(value.replaceAll(',', ''));
    if (match == null) return null;
    return double.tryParse(match.group(0)!);
  }

  Color _riskAccent(String risk) {
    final normalized = risk.toLowerCase();
    if (normalized.contains('high')) return const Color(0xFFF87171);
    if (normalized.contains('moderate') || normalized.contains('medium')) return const Color(0xFFFBBF24);
    if (normalized.contains('safe') || normalized.contains('low')) return const Color(0xFF34D399);
    return const Color(0xFF94A3B8);
  }
}

class _AiInsightCard extends StatelessWidget {
  final Map<String, dynamic> routeData;
  final String safetyScore;
  final String riskLevel;

  const _AiInsightCard({
    required this.routeData,
    required this.safetyScore,
    required this.riskLevel,
  });

  @override
  Widget build(BuildContext context) {
    final hasAiData = routeData.containsKey('predicted_safety_score') ||
        routeData.containsKey('safety_score') ||
        routeData.containsKey('risk_level');
    final scoreText = _string(['predicted_safety_score', 'safety_score']) ?? safetyScore;
    final riskText = _string(['risk_level']) ?? riskLevel;

    return _GlassPanel(
      title: 'AI Safety Insight',
      subtitle: 'Frontend adapter for the existing prediction response',
      icon: Icons.auto_awesome_rounded,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF7C3AED).withValues(alpha: 0.12),
              const Color(0xFF06B6D4).withValues(alpha: 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF22D3EE).withValues(alpha: 0.12)),
        ),
        child: hasAiData
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current route is being evaluated by the available AI snapshot.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _InlineStatPill(
                        label: 'Predicted score',
                        value: scoreText,
                        accent: const Color(0xFF22D3EE),
                      ),
                      _InlineStatPill(
                        label: 'Risk level',
                        value: riskText,
                        accent: _riskAccent(riskText),
                      ),
                    ],
                  ),
                ],
              )
            : const Text(
                'AI insight will appear after route analysis.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                ),
              ),
      ),
    );
  }

  String? _string(List<String> keys) {
    for (final key in keys) {
      final value = routeData[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  Color _riskAccent(String risk) {
    final normalized = risk.toLowerCase();
    if (normalized.contains('high')) return const Color(0xFFF87171);
    if (normalized.contains('moderate') || normalized.contains('medium')) return const Color(0xFFFBBF24);
    if (normalized.contains('safe') || normalized.contains('low')) return const Color(0xFF34D399);
    return const Color(0xFF94A3B8);
  }
}

class _RecommendationsCard extends StatelessWidget {
  final Map<String, dynamic> routeData;
  final String safetyScore;
  final String riskLevel;
  final String streetLights;
  final String policeNearby;
  final String hospitalsNearby;
  final List<Map<String, dynamic>> safetyPoints;

  const _RecommendationsCard({
    required this.routeData,
    required this.safetyScore,
    required this.riskLevel,
    required this.streetLights,
    required this.policeNearby,
    required this.hospitalsNearby,
    required this.safetyPoints,
  });

  @override
  Widget build(BuildContext context) {
    final items = _items();
    return _GlassPanel(
      title: 'Guardian Recommendations',
      subtitle: 'Generated only from available route values',
      icon: Icons.recommend_rounded,
      child: Column(
        children: items.isEmpty
            ? [const _EmptyStateCard(message: 'No recommendations could be generated from the current snapshot.')]
            : items
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RecommendationItem(
                      icon: item.icon,
                      text: item.text,
                      accent: item.accent,
                    ),
                  ),
                )
                .toList(growable: false),
      ),
    );
  }

  List<_RecommendationItemData> _items() {
    final items = <_RecommendationItemData>[];

    if (_double(streetLights) != null && _double(streetLights)! > 0) {
      items.add(const _RecommendationItemData(
        icon: Icons.lightbulb_rounded,
        text: 'Well-lit route detected',
        accent: Color(0xFFFBBF24),
      ));
    }

    if (_hasText(policeNearby)) {
      items.add(const _RecommendationItemData(
        icon: Icons.local_police_rounded,
        text: 'Police support available nearby',
        accent: Color(0xFF60A5FA),
      ));
    }

    if (_hasText(hospitalsNearby)) {
      items.add(const _RecommendationItemData(
        icon: Icons.local_hospital_rounded,
        text: 'Hospital support available nearby',
        accent: Color(0xFFF472B6),
      ));
    }

    final score = _double(safetyScore);
    final risk = riskLevel.toLowerCase();
    if ((score != null && score < 65) || risk.contains('moderate') || risk.contains('high')) {
      items.add(const _RecommendationItemData(
        icon: Icons.warning_rounded,
        text: 'Crime score or route risk requires attention',
        accent: Color(0xFFF87171),
      ));
    }

    if (safetyPoints.isNotEmpty) {
      items.add(const _RecommendationItemData(
        icon: Icons.insights_rounded,
        text: 'Current route safety data is available for review',
        accent: Color(0xFF22D3EE),
      ));
    }

    return items;
  }

  bool _hasText(String value) {
    final cleaned = value.trim();
    return cleaned.isNotEmpty && cleaned.toUpperCase() != 'N/A';
  }

  double? _double(String value) {
    final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(value.replaceAll(',', ''));
    if (match == null) return null;
    return double.tryParse(match.group(0)!);
  }
}

class _RoutePreviewCard extends StatelessWidget {
  final List<LatLng> routePoints;
  final double? startLat;
  final double? startLon;
  final double? endLat;
  final double? endLon;
  final LatLng? currentLocation;
  final List<Map<String, dynamic>> safetyPoints;

  const _RoutePreviewCard({
    required this.routePoints,
    required this.startLat,
    required this.startLon,
    required this.endLat,
    required this.endLon,
    required this.currentLocation,
    required this.safetyPoints,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      title: 'Map Preview',
      subtitle: 'Mini route snapshot using the existing map widget',
      icon: Icons.map_rounded,
      child: SizedBox(
        height: 310,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              MapWidget(
                mapController: MapController(),
                routePoints: routePoints,
                startLat: startLat,
                startLon: startLon,
                endLat: endLat,
                endLon: endLon,
                currentLocation: currentLocation,
                extraMarkers: const [],
                safetyPoints: safetyPoints,
                isNavigationMode: false,
                cameraFitPadding: const EdgeInsets.all(36),
              ),
              IgnorePointer(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x22000000),
                        Colors.transparent,
                        Colors.transparent,
                        Color(0x33000000),
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 14,
                top: 14,
                child: _PillTag(icon: Icons.route_rounded, label: 'Live route'),
              ),
              const Positioned(
                right: 14,
                bottom: 14,
                child: _PillTag(icon: Icons.shield_rounded, label: 'Safety overlays'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackToMapButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _BackToMapButton({required this.onPressed});

  @override
  State<_BackToMapButton> createState() => _BackToMapButtonState();
}

class _BackToMapButtonState extends State<_BackToMapButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 160),
          scale: _pressed ? 0.97 : (_hovered ? 1.01 : 1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF2563EB).withValues(alpha: 0.9),
                      const Color(0xFF7C3AED).withValues(alpha: 0.88),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_back_rounded, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      'Back to Map',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class _MiniMetricBox extends StatelessWidget {
  final String label;
  final String value;

  const _MiniMetricBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _FacilityRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accent;
  final double? score;

  const _FacilityRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (score ?? 0).clamp(0, 100).toDouble() / 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value.trim().isEmpty ? 'N/A' : value,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: score == null ? 0.08 : progress,
            minHeight: 9,
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
      ],
    );
  }
}

class _InlineMetricRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _InlineMetricRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    color: accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color accent;

  const _RecommendationItem({
    required this.icon,
    required this.text,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final String message;

  const _EmptyStateCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFFCBD5E1),
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.45,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: const Color(0xFF22D3EE), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniLegendChip extends StatelessWidget {
  final Color color;
  final String label;

  const _MiniLegendChip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String title;
  final String value;

  const _LegendRow({
    required this.color,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PillTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PillTag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 0),
          Icon(icon, size: 14, color: const Color(0xFF22D3EE)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassSquareButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _GlassSquareButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_GlassSquareButton> createState() => _GlassSquareButtonState();
}

class _GlassSquareButtonState extends State<_GlassSquareButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 160),
          scale: _pressed ? 0.96 : (_hovered ? 1.03 : 1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.11),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                child: Tooltip(
                  message: widget.label,
                  child: Icon(widget.icon, color: Colors.white, size: 20),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineStatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _InlineStatPill({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: accent,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskSlice {
  final String label;
  final int count;
  final Color color;

  const _RiskSlice({
    required this.label,
    required this.count,
    required this.color,
  });
}

class _RiskDonutPainter extends CustomPainter {
  final List<_RiskSlice> slices;
  final double animation;

  _RiskDonutPainter({required this.slices, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide / 2) - 12;
    final total = slices.fold<int>(0, (sum, slice) => sum + slice.count).toDouble();
    if (total <= 0) {
      return;
    }

    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..color = const Color(0xFF1E293B);
    canvas.drawCircle(center, radius - 2, bg);

    var startAngle = -1.57079632679;
    final sweepScale = animation.clamp(0.0, 1.0);
    for (final slice in slices) {
      final sweep = (slice.count / total) * 6.28318 * sweepScale;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round
        ..color = slice.color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += (slice.count / total) * 6.28318;
    }

    final inner = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF0B1220);
    canvas.drawCircle(center, radius - 18, inner);
  }

  @override
  bool shouldRepaint(covariant _RiskDonutPainter oldDelegate) {
    return oldDelegate.animation != animation || oldDelegate.slices != slices;
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;

  _GaugePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: radius - 18);
    const startAngle = 3.14159265359 * 0.78;
    const sweepAngle = 3.14159265359 * 1.44;

    final background = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF1E293B);
    canvas.drawArc(rect, startAngle, sweepAngle, false, background);

    final danger = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFF87171).withValues(alpha: 0.35);
    final caution = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFBBF24).withValues(alpha: 0.38);
    final safe = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF34D399).withValues(alpha: 0.42);

    canvas.drawArc(rect, startAngle, sweepAngle * 0.35, false, danger);
    canvas.drawArc(rect, startAngle + sweepAngle * 0.35, sweepAngle * 0.25, false, caution);
    canvas.drawArc(rect, startAngle + sweepAngle * 0.6, sweepAngle * 0.4, false, safe);

    final valuePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [Color(0xFF7C3AED), Color(0xFF2563EB), Color(0xFF22D3EE), Color(0xFF34D399)],
      ).createShader(rect);
    canvas.drawArc(rect, startAngle, sweepAngle * progress, false, valuePaint);

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 34
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF22D3EE).withValues(alpha: 0.06);
    canvas.drawArc(rect, startAngle, sweepAngle * progress, false, glow);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final List<Color> colors;

  const _GlowOrb({required this.size, required this.colors});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}

class _MetricData {
  final String title;
  final String value;
  final String detail;
  final IconData icon;
  final Color accent;

  const _MetricData({
    required this.title,
    required this.value,
    required this.detail,
    required this.icon,
    required this.accent,
  });
}

class _FactorRowData {
  final String label;
  final String displayValue;
  final double? score;

  const _FactorRowData({
    required this.label,
    required this.displayValue,
    required this.score,
  });
}

class _RecommendationItemData {
  final IconData icon;
  final String text;
  final Color accent;

  const _RecommendationItemData({
    required this.icon,
    required this.text,
    required this.accent,
  });
}

Color _factorColor(double score) {
  if (score >= 75) return const Color(0xFF34D399);
  if (score >= 50) return const Color(0xFFFBBF24);
  return const Color(0xFFF87171);
}








