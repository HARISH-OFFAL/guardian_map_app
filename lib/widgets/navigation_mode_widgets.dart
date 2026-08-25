import 'dart:ui';

import 'package:flutter/material.dart';

enum NavigationMode { demo, live }

enum NavigationPlaybackState { idle, running, paused }

Future<NavigationMode?> showNavigationModeSelectorSheet(BuildContext context) {
  return showModalBottomSheet<NavigationMode>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.96),
                    const Color(0xFFF8FAFC).withValues(alpha: 0.96),
                  ],
                ),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white.withValues(alpha: 0.72)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.18),
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.navigation_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Select Navigation Mode',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _ModeChoiceTile(
                    icon: Icons.slow_motion_video_rounded,
                    title: 'Demo Simulation',
                    subtitle:
                        'Replay the route with smooth marker movement. No GPS required.',
                    accent: const Color(0xFF2563EB),
                    onTap: () => Navigator.pop(context, NavigationMode.demo),
                  ),
                  const SizedBox(height: 12),
                  _ModeChoiceTile(
                    icon: Icons.my_location_rounded,
                    title: 'Live GPS Navigation',
                    subtitle:
                        'Use continuous location tracking with the blue dot following your position.',
                    accent: const Color(0xFF0F766E),
                    onTap: () => Navigator.pop(context, NavigationMode.live),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF475569),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class NavigationModeCard extends StatelessWidget {
  final bool isNavigationActive;
  final NavigationMode? activeMode;
  final NavigationPlaybackState playbackState;
  final Future<void> Function() onPrimaryPressed;
  final Future<void> Function()? onPausePressed;
  final Future<void> Function()? onResumePressed;
  final Future<void> Function()? onStopPressed;
  final Future<void> Function()? onRestartPressed;

  const NavigationModeCard({
    super.key,
    required this.isNavigationActive,
    required this.activeMode,
    required this.playbackState,
    required this.onPrimaryPressed,
    this.onPausePressed,
    this.onResumePressed,
    this.onStopPressed,
    this.onRestartPressed,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isNavigationActive
        ? _modeAccent(activeMode)
        : const Color(0xFF0F172A);
    final gradient = isNavigationActive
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
          color: isNavigationActive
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;
          final primaryLabel = isNavigationActive
              ? 'Stop Navigation'
              : 'Show Directions';
          final primaryIcon = isNavigationActive
              ? Icons.stop_rounded
              : Icons.navigation_rounded;
          final primaryColor = isNavigationActive
              ? const Color(0xFFDC2626)
              : const Color(0xFF2563EB);
          final modeLabel = isNavigationActive
              ? _modeLabel(activeMode)
              : 'Ready to Navigate';
          final modeSubtitle = isNavigationActive
              ? _playbackLabel(playbackState)
              : 'Choose Demo Simulation or Live GPS Navigation.';

          final primaryButton = FilledButton.icon(
            onPressed: () async => onPrimaryPressed(),
            style: FilledButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: Icon(primaryIcon, size: 18),
            label: Text(
              primaryLabel,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          );

          final controls = isNavigationActive
              ? Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _ControlButton(
                      icon: Icons.play_arrow_rounded,
                      label: 'Resume',
                      enabled: playbackState == NavigationPlaybackState.paused,
                      onPressed: onResumePressed,
                      accent: const Color(0xFF2563EB),
                    ),
                    _ControlButton(
                      icon: Icons.pause_rounded,
                      label: 'Pause',
                      enabled: playbackState == NavigationPlaybackState.running,
                      onPressed: onPausePressed,
                      accent: const Color(0xFFF59E0B),
                    ),
                    _ControlButton(
                      icon: Icons.restart_alt_rounded,
                      label: 'Restart',
                      enabled: true,
                      onPressed: onRestartPressed,
                      accent: const Color(0xFF7C3AED),
                    ),
                    _ControlButton(
                      icon: Icons.stop_rounded,
                      label: 'Stop',
                      enabled: true,
                      onPressed: onStopPressed,
                      accent: const Color(0xFFDC2626),
                    ),
                  ],
                )
              : const SizedBox.shrink();

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isNavigationActive
                              ? const [Color(0xFF2563EB), Color(0xFF06B6D4)]
                              : const [Color(0xFF0F172A), Color(0xFF334155)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        isNavigationActive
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
                            modeLabel,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            modeSubtitle,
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
                SizedBox(width: double.infinity, child: primaryButton),
                if (isNavigationActive) ...[
                  const SizedBox(height: 12),
                  controls,
                ],
              ],
            );
          }

          return Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isNavigationActive
                        ? const [Color(0xFF2563EB), Color(0xFF06B6D4)]
                        : const [Color(0xFF0F172A), Color(0xFF334155)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isNavigationActive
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
                      modeLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      modeSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        height: 1.35,
                      ),
                    ),
                    if (isNavigationActive) ...[
                      const SizedBox(height: 12),
                      controls,
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              primaryButton,
            ],
          );
        },
      ),
    );
  }

  Color _modeAccent(NavigationMode? mode) {
    switch (mode) {
      case NavigationMode.live:
        return const Color(0xFF0F766E);
      case NavigationMode.demo:
      case null:
        return const Color(0xFF2563EB);
    }
  }

  String _modeLabel(NavigationMode? mode) {
    switch (mode) {
      case NavigationMode.live:
        return 'Live GPS Navigation';
      case NavigationMode.demo:
        return 'Demo Simulation';
      case null:
        return 'Navigation Mode';
    }
  }

  String _playbackLabel(NavigationPlaybackState state) {
    switch (state) {
      case NavigationPlaybackState.running:
        return 'Active and following the route.';
      case NavigationPlaybackState.paused:
        return 'Paused. Resume to continue navigation.';
      case NavigationPlaybackState.idle:
        return 'Ready to navigate.';
    }
  }
}

class _ModeChoiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  const _ModeChoiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [accent.withValues(alpha: 0.12), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.16)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, accent.withValues(alpha: 0.82)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade700,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.chevron_right_rounded, color: accent, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final Future<void> Function()? onPressed;
  final Color accent;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onPressed,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: FilledButton.tonalIcon(
        onPressed: enabled && onPressed != null
            ? () async => onPressed!()
            : null,
        style: FilledButton.styleFrom(
          foregroundColor: accent,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          backgroundColor: Colors.white.withValues(alpha: 0.9),
        ),
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}
