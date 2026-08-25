import 'dart:ui';

import 'package:flutter/material.dart' hide NavigationMode;

import 'navigation_mode_widgets.dart';

class BottomSheetWidget extends StatelessWidget {
  final ScrollController scrollController;

  final String safetyScore;
  final String distance;
  final String estimatedTime;
  final String riskLevel;
  final String streetLights;
  final String policeNearby;
  final String hospitalsNearby;
  final String nodesTraversed;
  final bool isNavigationMode;
  final NavigationMode? activeNavigationMode;
  final NavigationPlaybackState navigationPlaybackState;
  final Future<void> Function() onNavigationPressed;
  final Future<void> Function()? onPausePressed;
  final Future<void> Function()? onResumePressed;
  final Future<void> Function()? onStopPressed;
  final Future<void> Function()? onRestartPressed;

  const BottomSheetWidget({
    super.key,
    required this.scrollController,
    required this.safetyScore,
    required this.distance,
    required this.estimatedTime,
    required this.riskLevel,
    required this.streetLights,
    required this.policeNearby,
    required this.hospitalsNearby,
    required this.nodesTraversed,
    required this.isNavigationMode,
    required this.activeNavigationMode,
    required this.navigationPlaybackState,
    required this.onNavigationPressed,
    this.onPausePressed,
    this.onResumePressed,
    this.onStopPressed,
    this.onRestartPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scoreValue = _parseScore(safetyScore);
    final scoreColor = _scoreColor(scoreValue);
    final scoreLabel = _scoreLabel(scoreValue);
    final riskColor = _riskColor(riskLevel);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.95),
                Colors.white.withValues(alpha: 0.88),
                const Color(0xFFF8FAFC).withValues(alpha: 0.96),
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF111827).withValues(alpha: 0.14),
                blurRadius: 30,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _HeaderBlock(
                nodesTraversed: nodesTraversed,
                scoreLabel: scoreLabel,
              ),
              const SizedBox(height: 14),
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
              const SizedBox(height: 14),
              _SafetyScoreCard(
                score: scoreValue,
                label: scoreLabel,
                color: scoreColor,
              ),
              const SizedBox(height: 14),
              _SectionTitle(
                icon: Icons.auto_graph_rounded,
                title: 'Route Snapshot',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.route_rounded,
                      title: 'Distance',
                      value: '$distance km',
                      accent: const Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.schedule_rounded,
                      title: 'Estimated Time',
                      value: '$estimatedTime min',
                      accent: const Color(0xFFF97316),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _SectionTitle(
                icon: Icons.shield_moon_rounded,
                title: 'Safety Details',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _PillMetric(
                    icon: Icons.warning_amber_rounded,
                    title: 'Risk',
                    value: riskLevel,
                    accent: riskColor,
                  ),
                  _PillMetric(
                    icon: Icons.local_police_rounded,
                    title: 'Police',
                    value: policeNearby,
                    accent: const Color(0xFF4F46E5),
                  ),
                  _PillMetric(
                    icon: Icons.local_hospital_rounded,
                    title: 'Hospital',
                    value: hospitalsNearby,
                    accent: const Color(0xFFDC2626),
                  ),
                  _PillMetric(
                    icon: Icons.lightbulb_rounded,
                    title: 'Lights',
                    value: streetLights,
                    accent: const Color(0xFFF59E0B),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF0F172A).withValues(alpha: 0.04),
                      const Color(0xFF4F46E5).withValues(alpha: 0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4F46E5).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.route_rounded,
                        color: Color(0xFF4F46E5),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Nodes traversed: $nodesTraversed',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade800,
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

  double _parseScore(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    final parsed = double.tryParse(cleaned) ?? 0;
    return parsed.clamp(0, 100).toDouble();
  }

  String _scoreLabel(double score) {
    if (score >= 80) {
      return 'Excellent safety';
    }
    if (score >= 60) {
      return 'Good safety';
    }
    if (score >= 40) {
      return 'Moderate safety';
    }
    return 'Needs caution';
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

  Color _riskColor(String risk) {
    final normalized = risk.trim().toUpperCase();
    if (normalized.contains('LOW')) {
      return const Color(0xFF16A34A);
    }
    if (normalized.contains('MEDIUM')) {
      return const Color(0xFFF59E0B);
    }
    return const Color(0xFFDC2626);
  }
}

class _NavigationModeCard extends StatelessWidget {
  final bool isNavigationMode;
  final VoidCallback onPressed;

  const _NavigationModeCard({
    required this.isNavigationMode,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isNavigationMode
        ? const Color(0xFF2563EB)
        : const Color(0xFF0F172A);
    final background = isNavigationMode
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 380;

        final actionButton = AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: isNavigationMode
              ? FilledButton.icon(
                  key: const ValueKey('stop-navigation'),
                  onPressed: onPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.stop_rounded, size: 18),
                  label: const Text(
                    'Stop Navigation',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                )
              : FilledButton.icon(
                  key: const ValueKey('show-directions'),
                  onPressed: onPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.directions_rounded, size: 18),
                  label: const Text(
                    'Show Directions',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
        );

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: background,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isNavigationMode
                  ? const Color(0xFF60A5FA).withValues(alpha: 0.36)
                  : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isNavigationMode
                                  ? const [Color(0xFF2563EB), Color(0xFF06B6D4)]
                                  : const [
                                      Color(0xFF0F172A),
                                      Color(0xFF334155),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            isNavigationMode
                                ? Icons.navigation_rounded
                                : Icons.directions_rounded,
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
                                isNavigationMode
                                    ? 'Navigation Mode Active'
                                    : 'Ready to Navigate',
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
                                    : 'Show directions and start live location tracking.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(width: double.infinity, child: actionButton),
                  ],
                )
              : Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isNavigationMode
                              ? const [Color(0xFF2563EB), Color(0xFF06B6D4)]
                              : const [Color(0xFF0F172A), Color(0xFF334155)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        isNavigationMode
                            ? Icons.navigation_rounded
                            : Icons.directions_rounded,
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
                            isNavigationMode
                                ? 'Navigation Mode Active'
                                : 'Ready to Navigate',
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
                                : 'Show directions and start live location tracking.',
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
                    actionButton,
                  ],
                ),
        );
      },
    );
  }
}

class _HeaderBlock extends StatelessWidget {
  final String nodesTraversed;
  final String scoreLabel;

  const _HeaderBlock({required this.nodesTraversed, required this.scoreLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0F172A).withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.72),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5B4BFF), Color(0xFF06B6D4)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.route_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Route Insights',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Live safety overview for this route',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey.shade700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  scoreLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF334155),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _MiniBadge(icon: Icons.route_rounded, label: '$nodesTraversed nodes'),
        ],
      ),
    );
  }
}

class _PillMetric extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accent;

  const _PillMetric({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (MediaQuery.sizeOf(context).width - 48) / 2,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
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
              children: [
                Text(
                  title,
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
                    fontSize: 13,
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

class _SafetyScoreCard extends StatelessWidget {
  final double score;
  final String label;
  final Color color;

  const _SafetyScoreCard({
    required this.score,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (score / 100).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.16),
            color.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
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
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Safety Score',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${score.toStringAsFixed(score % 1 == 0 ? 0 : 1)}%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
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
              backgroundColor: Colors.white.withValues(alpha: 0.72),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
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

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accent;

  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.94),
            Colors.white.withValues(alpha: 0.82),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 11.5,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.08,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF4F46E5).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF4F46E5)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
