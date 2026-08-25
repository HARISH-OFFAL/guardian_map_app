import 'package:flutter/material.dart';

class FindRouteButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const FindRouteButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
  });

  @override
  State<FindRouteButton> createState() => _FindRouteButtonState();
}

class _FindRouteButtonState extends State<FindRouteButton> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          isHover = true;
        });
      },
      onExit: (_) {
        setState(() {
          isHover = false;
        });
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        scale: isHover ? 1.03 : 1,
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF5B4BFF),
                  const Color(0xFF7C3AED),
                  const Color(0xFF06B6D4).withValues(alpha: 0.92),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF5B4BFF).withValues(alpha: 0.28),
                  blurRadius: isHover ? 22 : 16,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: isHover ? 1 : 0.55,
                      duration: const Duration(milliseconds: 180),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.18),
                              Colors.transparent,
                              Colors.white.withValues(alpha: 0.10),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: widget.isLoading ? null : widget.onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: widget.isLoading
                        ? const SizedBox(
                            key: ValueKey('loading'),
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            key: ValueKey('route'),
                            Icons.route_rounded,
                            color: Colors.white,
                          ),
                  ),
                  label: Text(
                    widget.isLoading ? "Finding Route..." : "Find Safest Route",
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
