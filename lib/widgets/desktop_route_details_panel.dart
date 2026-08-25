import 'dart:ui';

import 'package:flutter/material.dart' hide NavigationMode;

import 'navigation_mode_widgets.dart';

class DesktopRouteDetailsPanel extends StatelessWidget {
  final String safetyScore;
  final String distance;
  final String estimatedTime;
  final String remainingDistance;
  final String remainingEta;
  final double routeProgress;
  final String riskLevel;
  final String streetLights;
  final String policeNearby;
  final String hospitalsNearby;
  final String nodesTraversed;
  final bool isNavigationMode;
  final NavigationMode? activeNavigationMode;
  final NavigationPlaybackState navigationPlaybackState;
  final String navigationStatus;
  final Future<void> Function() onNavigationPressed;
  final Future<void> Function()? onPausePressed;
  final Future<void> Function()? onResumePressed;
  final Future<void> Function()? onStopPressed;
  final Future<void> Function()? onRestartPressed;
  final VoidCallback onBackPressed;

  const DesktopRouteDetailsPanel({
    super.key,
    required this.safetyScore,
    required this.distance,
    required this.estimatedTime,
    required this.remainingDistance,
    required this.remainingEta,
    required this.routeProgress,
    required this.riskLevel,
    required this.streetLights,
    required this.policeNearby,
    required this.hospitalsNearby,
    required this.nodesTraversed,
    required this.isNavigationMode,
    required this.activeNavigationMode,
    required this.navigationPlaybackState,
    required this.navigationStatus,
    required this.onNavigationPressed,
    this.onPausePressed,
    this.onResumePressed,
    this.onStopPressed,
    this.onRestartPressed,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scoreValue = _parseScore(safetyScore);
    final scoreColor = _scoreColor(scoreValue);
    final riskColor = _riskColor(riskLevel);
    final progress = routeProgress.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.94),
                Colors.white.withValues(alpha: 0.82),
                const Color(0xFFF8FAFC).withValues(alpha: 0.96),
              ],
            ),
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: Colors.white.withValues(alpha: 0.62)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.18),
                blurRadius: 34,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF5B4BFF).withValues(alpha: 0.12),
                      const Color(0xFF06B6D4).withValues(alpha: 0.08),
                      Colors.white.withValues(alpha: 0.16),
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Hero(
                          tag: 'guardian-shield-hero',
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFF5B4BFF), Color(0xFF06B6D4)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: const Icon(
                              Icons.shield_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Guardian Route',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: -0.4,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _StatusChip(
                                    label: navigationStatus,
                                    accent: isNavigationMode
                                        ? const Color(0xFF2563EB)
                                        : const Color(0xFF0F172A),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Split-screen safety navigation overview',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade700,
                                  height: 1.35,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _GlassIconButton(
                          icon: Icons.arrow_back_rounded,
                          label: 'Back',
                          onPressed: onBackPressed,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _SafetyScoreHero(score: scoreValue, scoreColor: scoreColor),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(999),
                      backgroundColor: Colors.white.withValues(alpha: 0.7),
                      valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Scrollbar(
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(
                          icon: Icons.route_rounded,
                          title: 'Route Snapshot',
                        ),
                        const SizedBox(height: 12),
                        _StatsGrid(
                          children: [
                            _MetricTile(
                              icon: Icons.route_rounded,
                              title: 'Distance',
                              value: '$distance km',
                              accent: const Color(0xFF2563EB),
                            ),
                            _MetricTile(
                              icon: Icons.schedule_rounded,
                              title: 'Estimated Time',
                              value: '$estimatedTime min',
                              accent: const Color(0xFFF97316),
                            ),
                            _MetricTile(
                              icon: Icons.straighten_rounded,
                              title: 'Remaining Distance',
                              value: '$remainingDistance km',
                              accent: const Color(0xFF0EA5E9),
                            ),
                            _MetricTile(
                              icon: Icons.timer_rounded,
                              title: 'Remaining ETA',
                              value: '$remainingEta min',
                              accent: const Color(0xFF8B5CF6),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _SectionTitle(
                          icon: Icons.health_and_safety_rounded,
                          title: 'Safety Snapshot',
                        ),
                        const SizedBox(height: 12),
                        _StatsGrid(
                          children: [
                            _MetricTile(
                              icon: Icons.warning_amber_rounded,
                              title: 'Risk Level',
                              value: riskLevel,
                              accent: riskColor,
                            ),
                            _MetricTile(
                              icon: Icons.account_tree_rounded,
                              title: 'Nodes Traversed',
                              value: nodesTraversed,
                              accent: const Color(0xFF7C3AED),
                            ),
                            _MetricTile(
                              icon: Icons.local_police_rounded,
                              title: 'Police Nearby',
                              value: policeNearby,
                              accent: const Color(0xFF4F46E5),
                            ),
                            _MetricTile(
                              icon: Icons.local_hospital_rounded,
                              title: 'Hospitals Nearby',
                              value: hospitalsNearby,
                              accent: const Color(0xFFDC2626),
                            ),
                            _MetricTile(
                              icon: Icons.lightbulb_rounded,
                              title: 'Street Lights',
                              value: streetLights,
                              accent: const Color(0xFFF59E0B),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _SectionTitle(
                          icon: Icons.insights_rounded,
                          title: 'Route Progress',
                        ),
                        const SizedBox(height: 12),
                        _ProgressCard(
                          progress: progress,
                          label: navigationStatus,
                          scoreColor: scoreColor,
                        ),
                        const SizedBox(height: 16),
                        _SectionTitle(
                          icon: Icons.legend_toggle_rounded,
                          title: 'Route Legend',
                        ),
                        const SizedBox(height: 12),
                        const _RouteLegendCard(),
                        const SizedBox(height: 16),
                        _SectionTitle(
                          icon: Icons.navigation_rounded,
                          title: 'Navigation Status',
                        ),
                        const SizedBox(height: 12),
                        NavigationModeCard(
                          isNavigationActive: isNavigationMode,
                          activeMode: activeNavigationMode,
                          playbackState: navigationPlaybackState,
                          onPrimaryPressed: onNavigationPressed,
                          onPausePressed: onPausePressed,
                          onResumePressed: onResumePressed,
                          onStopPressed: onStopPressed,
                          onRestartPressed: onRestartPressed,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _parseScore(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned)?.clamp(0, 100).toDouble() ?? 0;
  }

  Color _scoreColor(double score) {
    if (score >= 80) {
      return const Color(0xFF16A34A);
    }
    if (score >= 60) {
      return const Color(0xFFF59E0B);
    }
    return const Color(0xFFDC2626);
  }

  Color _riskColor(String riskLevel) {
    final level = riskLevel.trim().toLowerCase();
    if (level.contains('low')) {
      return const Color(0xFF16A34A);
    }
    if (level.contains('medium') || level.contains('moderate')) {
      return const Color(0xFFF59E0B);
    }
    if (level.contains('high')) {
      return const Color(0xFFDC2626);
    }
    return const Color(0xFF64748B);
  }
}

class _SafetyScoreHero extends StatelessWidget {
  final double score;
  final Color scoreColor;

  const _SafetyScoreHero({required this.score, required this.scoreColor});

  @override
  Widget build(BuildContext context) {
    final label = score >= 80
        ? 'Very Safe'
        : score >= 60
        ? 'Moderately Safe'
        : score >= 40
        ? 'Caution'
        : 'High Risk';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scoreColor.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.68),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scoreColor.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scoreColor,
              boxShadow: [
                BoxShadow(
                  color: scoreColor.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safety Score',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.grey.shade800,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: scoreColor,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${score.toStringAsFixed(score % 1 == 0 ? 0 : 1)}%',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: scoreColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final List<Widget> children;

  const _StatsGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 540 ? 2 : 1;
        final spacing = 12.0;
        final childAspectRatio = crossAxisCount == 2 ? 2.4 : 3.8;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: childAspectRatio,
          children: children,
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accent;

  const _MetricTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.94),
            Colors.white.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.1,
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

class _ProgressCard extends StatelessWidget {
  final double progress;
  final String label;
  final Color scoreColor;

  const _ProgressCard({
    required this.progress,
    required this.label,
    required this.scoreColor,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scoreColor.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.84),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scoreColor.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scoreColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.route_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Route Progress',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: scoreColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: Colors.white.withValues(alpha: 0.8),
              valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationCard extends StatelessWidget {
  final bool isNavigationMode;
  final VoidCallback onPressed;

  const _NavigationCard({
    required this.isNavigationMode,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isNavigationMode
        ? const Color(0xFF2563EB)
        : const Color(0xFF0F172A);
    final gradient = isNavigationMode
        ? const LinearGradient(
            colors: [Color(0xFFE0F2FE), Color(0xFFDBEAFE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isNavigationMode
              ? const Color(0xFF60A5FA).withValues(alpha: 0.34)
              : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: isNavigationMode
                    ? const [Color(0xFF2563EB), Color(0xFF06B6D4)]
                    : const [Color(0xFF0F172A), Color(0xFF334155)],
              ),
            ),
            child: Icon(
              isNavigationMode
                  ? Icons.stop_circle_rounded
                  : Icons.directions_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isNavigationMode ? 'Navigation Active' : 'Ready to Navigate',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isNavigationMode
                      ? 'Live GPS tracking is following your position.'
                      : 'Open live navigation controls and start tracking.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: isNavigationMode
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: Icon(
              isNavigationMode ? Icons.stop_rounded : Icons.navigation_rounded,
              size: 18,
            ),
            label: Text(
              isNavigationMode ? 'Stop Navigation' : 'Show Directions',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteLegendCard extends StatelessWidget {
  const _RouteLegendCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.92),
            Colors.white.withValues(alpha: 0.76),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.54)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _LegendRow(color: Color(0xFF5B4BFF), label: 'Safe route'),
          SizedBox(height: 10),
          _LegendRow(color: Color(0xFF06B6D4), label: 'Live location'),
          SizedBox(height: 10),
          _LegendRow(color: Color(0xFF16A34A), label: 'Start'),
          SizedBox(height: 10),
          _LegendRow(color: Color(0xFFEF4444), label: 'Destination'),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendRow({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF4F46E5)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color accent;

  const _StatusChip({required this.label, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: accent,
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _GlassIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.96),
                      Colors.white.withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.1),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(icon, color: const Color(0xFF0F172A), size: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
