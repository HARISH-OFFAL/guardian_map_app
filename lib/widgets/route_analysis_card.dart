import 'package:flutter/material.dart';

class RouteAnalysisCard extends StatelessWidget {
  final String safetyScore;
  final String nodesTraversed;
  final String distance;
  final String estimatedTime;
  final String riskLevel;
  final String streetLights;
  final String policeNearby;
  final String hospitalsNearby;

  const RouteAnalysisCard({
    super.key,
    required this.safetyScore,
    required this.nodesTraversed,
    required this.distance,
    required this.estimatedTime,
    required this.riskLevel,
    required this.streetLights,
    required this.policeNearby,
    required this.hospitalsNearby,
  });

  @override
  Widget build(BuildContext context) {
    final scoreValue = _parseScore(safetyScore);
    final scoreColor = _scoreColor(scoreValue);
    final progress = (scoreValue / 100).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.96),
            Colors.white.withValues(alpha: 0.88),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF4F46E5),
                        const Color(0xFF06B6D4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Route Analysis',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Premium safety outlook',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scoreColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: scoreColor.withValues(alpha: 0.16)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 54,
                    height: 54,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 6,
                          backgroundColor: Colors.white,
                          valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                        ),
                        Text(
                          '${scoreValue.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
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
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _scoreLabel(scoreValue),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: scoreColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _InfoRow(
              icon: Icons.route_rounded,
              title: 'Distance',
              value: '$distance km',
              color: const Color(0xFF2563EB),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.schedule_rounded,
              title: 'Estimated Time',
              value: '$estimatedTime min',
              color: const Color(0xFFF97316),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.warning_amber_rounded,
              title: 'Risk Level',
              value: riskLevel,
              color: _riskColor(riskLevel),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.lightbulb_rounded,
              title: 'Street Lights',
              value: streetLights,
              color: const Color(0xFFF59E0B),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.local_police_rounded,
              title: 'Police Nearby',
              value: policeNearby,
              color: const Color(0xFF4F46E5),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.local_hospital_rounded,
              title: 'Hospitals Nearby',
              value: hospitalsNearby,
              color: const Color(0xFFDC2626),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.account_tree_rounded,
              title: 'Nodes Traversed',
              value: nodesTraversed,
              color: const Color(0xFF7C3AED),
            ),
          ],
        ),
      ),
    );
  }

  double _parseScore(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned)?.clamp(0, 100).toDouble() ?? 0;
  }

  String _scoreLabel(double score) {
    if (score >= 80) {
      return 'Excellent';
    }
    if (score >= 60) {
      return 'Good';
    }
    if (score >= 40) {
      return 'Moderate';
    }
    return 'Unsafe';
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
