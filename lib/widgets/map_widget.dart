import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapWidget extends StatefulWidget {
  final MapController mapController;

  final List<LatLng> routePoints;

  final double? startLat;
  final double? startLon;

  final double? endLat;
  final double? endLon;

  final LatLng? currentLocation;
  final List<Marker> extraMarkers;
  final List<Map<String, dynamic>> safetyPoints;
  final bool isNavigationMode;
  final VoidCallback? onMapReady;
  final EdgeInsets cameraFitPadding;

  const MapWidget({
    super.key,
    required this.mapController,
    required this.routePoints,
    required this.startLat,
    required this.startLon,
    required this.endLat,
    required this.endLon,
    required this.currentLocation,
    required this.extraMarkers,
    required this.safetyPoints,
    required this.isNavigationMode,
    this.onMapReady,
    this.cameraFitPadding = const EdgeInsets.all(50),
  });

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> with TickerProviderStateMixin {
  static const Duration _fitDuration = Duration(milliseconds: 650);
  static const String _fitAnimationId = 'GuardianMap#RouteFit';
  static const Duration _routeDrawDuration = Duration(milliseconds: 900);
  static const List<Color> _routeGradient = [
    Color(0xFF67E8F9),
    Color(0xFF38BDF8),
    Color(0xFF2563EB),
    Color(0xFF1D4ED8),
  ];

  bool _mapReady = false;
  AnimationController? _fitController;
  AnimationController? _routeDrawController;
  AnimationController? _locationController;
  LatLng? _displayedCurrentLocation;
  LatLng? _locationStart;
  LatLng? _locationTarget;
  double _routeDrawProgress = 0;

  @override
  void initState() {
    super.initState();
    _displayedCurrentLocation = widget.currentLocation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitCameraToRoute(animated: false);
      if (widget.isNavigationMode) {
        _startRouteDrawAnimation();
      }
    });
  }

  @override
  void didUpdateWidget(covariant MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final routeChanged = oldWidget.routePoints != widget.routePoints;
    final startChanged =
        oldWidget.startLat != widget.startLat ||
        oldWidget.startLon != widget.startLon;
    final endChanged =
        oldWidget.endLat != widget.endLat || oldWidget.endLon != widget.endLon;
    final navigationChanged =
        oldWidget.isNavigationMode != widget.isNavigationMode;
    final locationChanged = oldWidget.currentLocation != widget.currentLocation;

    if (routeChanged || startChanged || endChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitCameraToRoute(animated: true);
        if (widget.isNavigationMode) {
          _startRouteDrawAnimation();
        } else {
          _resetRouteDraw();
        }
      });
    } else if (navigationChanged) {
      if (widget.isNavigationMode) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _startRouteDrawAnimation();
        });
      } else {
        _resetRouteDraw();
      }
    }

    if (locationChanged) {
      _animateCurrentLocation();
    }
  }

  @override
  void dispose() {
    _fitController?.dispose();
    _routeDrawController?.dispose();
    _locationController?.dispose();
    super.dispose();
  }

  void _fitCameraToRoute({required bool animated}) {
    if (!_mapReady) {
      return;
    }

    final fit = _cameraFitForCurrentRoute();
    if (fit == null) {
      return;
    }

    if (!animated) {
      widget.mapController.fitCamera(fit);
      return;
    }

    final fittedCamera = fit.fit(widget.mapController.camera);
    _animateMapMove(
      fittedCamera.center,
      fittedCamera.zoom,
      curve: Curves.easeInOutCubic,
    );
  }

  CameraFit? _cameraFitForCurrentRoute() {
    final coordinates = <LatLng>[
      ...widget.routePoints,
      if (widget.startLat != null && widget.startLon != null)
        LatLng(widget.startLat!, widget.startLon!),
      if (widget.endLat != null && widget.endLon != null)
        LatLng(widget.endLat!, widget.endLon!),
    ];

    if (coordinates.length > 1) {
      return CameraFit.coordinates(
        coordinates: coordinates,
        padding: widget.cameraFitPadding,
        maxZoom: 17,
        minZoom: 3,
        forceIntegerZoomLevel: false,
      );
    }

    if (coordinates.isNotEmpty) {
      final point = coordinates.first;
      return CameraFit.bounds(
        bounds: LatLngBounds.fromPoints([point, point]),
        padding: widget.cameraFitPadding,
      );
    }

    return null;
  }

  void _animateMapMove(
    LatLng destination,
    double destinationZoom, {
    required Curve curve,
  }) {
    _fitController?.dispose();

    final camera = widget.mapController.camera;
    final latTween = Tween<double>(
      begin: camera.center.latitude,
      end: destination.latitude,
    );
    final lngTween = Tween<double>(
      begin: camera.center.longitude,
      end: destination.longitude,
    );
    final zoomTween = Tween<double>(begin: camera.zoom, end: destinationZoom);

    final controller = AnimationController(duration: _fitDuration, vsync: this);
    _fitController = controller;

    final animation = CurvedAnimation(parent: controller, curve: curve);
    bool hasTriggeredMove = false;

    final startIdWithTarget =
        '$_fitAnimationId#${destination.latitude},${destination.longitude},$destinationZoom';

    controller.addListener(() {
      final id = animation.value == 1.0
          ? _fitAnimationId
          : hasTriggeredMove
          ? '$_fitAnimationId#progress'
          : startIdWithTarget;

      hasTriggeredMove |= widget.mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
        id: id,
      );
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        controller.dispose();
        if (identical(_fitController, controller)) {
          _fitController = null;
        }
      }
    });

    controller.forward();
  }

  void _resetRouteDraw() {
    _routeDrawController?.dispose();
    _routeDrawController = null;
    if (!mounted) {
      _routeDrawProgress = 0;
      return;
    }

    setState(() {
      _routeDrawProgress = 0;
    });
  }

  void _startRouteDrawAnimation() {
    if (widget.routePoints.length < 2) {
      _resetRouteDraw();
      return;
    }

    _routeDrawController?.dispose();
    final controller = AnimationController(
      duration: _routeDrawDuration,
      vsync: this,
    );
    _routeDrawController = controller;

    if (mounted) {
      setState(() {
        _routeDrawProgress = 0;
      });
    } else {
      _routeDrawProgress = 0;
    }

    controller.addListener(() {
      if (!mounted) {
        return;
      }

      setState(() {
        _routeDrawProgress = controller.value;
      });
    });

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        if (identical(_routeDrawController, controller)) {
          _routeDrawController = null;
        }
        if (mounted) {
          setState(() {
            _routeDrawProgress = status == AnimationStatus.completed ? 1 : 0;
          });
        } else {
          _routeDrawProgress = status == AnimationStatus.completed ? 1 : 0;
        }
        controller.dispose();
      }
    });

    controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final safetyCircles = _safetyCircles;
    final routePoints = widget.routePoints;
    final animatedRoutePoints = _revealedRoutePoints(_routeDrawProgress);
    final currentLocation = _displayedCurrentLocation ?? widget.currentLocation;
    final showNavigationClutter = !widget.isNavigationMode;
    final visibleSafetyCircles = showNavigationClutter
        ? safetyCircles
        : const <CircleMarker>[];
    final visibleExtraMarkers = showNavigationClutter
        ? widget.extraMarkers
        : const <Marker>[];

    return RepaintBoundary(
      child: SizedBox.expand(
        child: FlutterMap(
          mapController: widget.mapController,
          options: MapOptions(
            initialCenter: LatLng(
              widget.startLat ?? 13.0827,
              widget.startLon ?? 80.2707,
            ),
            initialZoom: 14,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all,
            ),
            onMapReady: () {
              _mapReady = true;
              _fitCameraToRoute(animated: true);
              widget.onMapReady?.call();
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.guardianmap.app',
            ),
            if (routePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  ..._buildRoutePolylines(routePoints, active: false),
                  if (animatedRoutePoints.length > 1)
                    ..._buildRoutePolylines(animatedRoutePoints, active: true),
                ],
              ),
            if (visibleSafetyCircles.isNotEmpty)
              CircleLayer(circles: visibleSafetyCircles),
            if (visibleExtraMarkers.isNotEmpty)
              MarkerLayer(markers: visibleExtraMarkers),
            if (widget.startLat != null && widget.startLon != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(widget.startLat!, widget.startLon!),
                    width: 72,
                    height: 72,
                    child: const Icon(
                      Icons.location_searching_rounded,
                      color: Color(0xFF16A34A),
                      size: 42,
                    ),
                  ),
                ],
              ),
            if (widget.endLat != null && widget.endLon != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(widget.endLat!, widget.endLon!),
                    width: 72,
                    height: 72,
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFFEF4444),
                      size: 48,
                    ),
                  ),
                ],
              ),
            if (currentLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: currentLocation,
                    width: 84,
                    height: 84,
                    child: const _CurrentLocationMarker(),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  List<Polyline<Object>> _buildRoutePolylines(
    List<LatLng> points, {
    required bool active,
  }) {
    if (points.length < 2) {
      return const [];
    }

    final glowColor = active
        ? const Color(0xFF22D3EE).withValues(alpha: 0.22)
        : const Color(0xFF1D4ED8).withValues(alpha: 0.14);
    final outlineColor = active
        ? Colors.white.withValues(alpha: 0.24)
        : Colors.white.withValues(alpha: 0.18);
    final mainColors = active
        ? const [
            Color(0xFF93C5FD),
            Color(0xFF38BDF8),
            Color(0xFF2563EB),
            Color(0xFF1D4ED8),
          ]
        : _routeGradient;

    return [
      Polyline<Object>(
        points: points,
        strokeWidth: active ? 16 : 14,
        color: glowColor,
        strokeCap: StrokeCap.round,
        strokeJoin: StrokeJoin.round,
      ),
      Polyline<Object>(
        points: points,
        strokeWidth: active ? 8 : 7,
        gradientColors: mainColors,
        colorsStop: const [0.0, 0.36, 0.7, 1.0],
        borderStrokeWidth: 2,
        borderColor: outlineColor,
        strokeCap: StrokeCap.round,
        strokeJoin: StrokeJoin.round,
      ),
      Polyline<Object>(
        points: points,
        strokeWidth: active ? 2.6 : 2.2,
        color: Colors.white.withValues(alpha: active ? 0.34 : 0.26),
        strokeCap: StrokeCap.round,
        strokeJoin: StrokeJoin.round,
      ),
    ];
  }

  void _animateCurrentLocation() {
    final target = widget.currentLocation;

    _locationController?.dispose();
    _locationController = null;

    if (target == null) {
      if (mounted) {
        setState(() {
          _displayedCurrentLocation = null;
          _locationStart = null;
          _locationTarget = null;
        });
      } else {
        _displayedCurrentLocation = null;
        _locationStart = null;
        _locationTarget = null;
      }
      return;
    }

    final start = _displayedCurrentLocation ?? target;
    final distance = const Distance().as(LengthUnit.Meter, start, target);

    if (distance <= 1) {
      if (mounted) {
        setState(() {
          _displayedCurrentLocation = target;
        });
      } else {
        _displayedCurrentLocation = target;
      }
      return;
    }

    _locationStart = start;
    _locationTarget = target;

    final controller = AnimationController(
      duration: Duration(
        milliseconds: (260 + (distance * 10)).clamp(260, 700).round(),
      ),
      vsync: this,
    );
    _locationController = controller;

    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCubic,
    );

    controller.addListener(() {
      if (!mounted || _locationStart == null || _locationTarget == null) {
        return;
      }

      final progress = animation.value;
      final nextLocation = LatLng(
        _lerpDouble(
          _locationStart!.latitude,
          _locationTarget!.latitude,
          progress,
        ),
        _lerpDouble(
          _locationStart!.longitude,
          _locationTarget!.longitude,
          progress,
        ),
      );

      setState(() {
        _displayedCurrentLocation = nextLocation;
      });

      if (widget.isNavigationMode && _mapReady) {
        widget.mapController.move(
          nextLocation,
          widget.mapController.camera.zoom,
          id: 'GuardianMap#CurrentLocationFollow',
        );
      }
    });

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        if (identical(_locationController, controller)) {
          _locationController = null;
        }
        if (mounted) {
          setState(() {
            _displayedCurrentLocation = target;
          });
        } else {
          _displayedCurrentLocation = target;
        }
        controller.dispose();
      }
    });

    controller.forward();
  }

  List<LatLng> _revealedRoutePoints(double progress) {
    if (progress <= 0) {
      return const [];
    }

    if (widget.routePoints.length <= 2 || progress >= 1) {
      return widget.routePoints;
    }

    final count = (widget.routePoints.length * progress).ceil().clamp(
      2,
      widget.routePoints.length,
    );
    return widget.routePoints.take(count).toList(growable: false);
  }

  double _lerpDouble(double begin, double end, double t) {
    return begin + (end - begin) * t;
  }

  List<CircleMarker> get _safetyCircles {
    return widget.safetyPoints
        .map((point) {
          final lat = (point['lat'] as num?)?.toDouble();
          final lon = (point['lon'] as num?)?.toDouble();
          if (lat == null || lon == null) {
            return const CircleMarker(
              point: LatLng(0, 0),
              radius: 0,
              useRadiusInMeter: true,
              color: Colors.transparent,
              borderColor: Colors.transparent,
              borderStrokeWidth: 0,
            );
          }

          final level = _normalizeLevel(
            point['level'] ?? point['risk_level'] ?? point['risk'],
          );
          final style = _safetyStyleFor(level);

          return CircleMarker(
            point: LatLng(lat, lon),
            radius: 70,
            useRadiusInMeter: true,
            color: style.fill,
            borderColor: style.stroke,
            borderStrokeWidth: 2,
          );
        })
        .where((circle) => circle.radius > 0)
        .toList();
  }

  String _normalizeLevel(dynamic rawLevel) {
    final level = rawLevel?.toString().trim().toUpperCase() ?? '';
    if (level == 'SAFE' || level == 'LOW') {
      return 'SAFE';
    }
    if (level == 'MEDIUM' || level == 'MODERATE') {
      return 'MEDIUM';
    }
    if (level == 'HIGH' || level == 'DANGER' || level == 'UNSAFE') {
      return 'HIGH';
    }
    return 'MEDIUM';
  }

  _SafetyZoneStyle _safetyStyleFor(String level) {
    switch (level) {
      case 'SAFE':
        return const _SafetyZoneStyle(
          fill: Color(0x332ECC71),
          stroke: Color(0xFF2ECC71),
        );
      case 'HIGH':
        return const _SafetyZoneStyle(
          fill: Color(0x33E74C3C),
          stroke: Color(0xFFE74C3C),
        );
      case 'MEDIUM':
      default:
        return const _SafetyZoneStyle(
          fill: Color(0x33F1C40F),
          stroke: Color(0xFFF1C40F),
        );
    }
  }
}

class _CurrentLocationMarker extends StatefulWidget {
  const _CurrentLocationMarker();

  @override
  State<_CurrentLocationMarker> createState() => _CurrentLocationMarkerState();
}

class _CurrentLocationMarkerState extends State<_CurrentLocationMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    )..repeat();
    _pulse = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final scale = 0.75 + (_pulse.value * 0.65);
        final opacity = (1 - _pulse.value).clamp(0.0, 1.0);

        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(
                    0xFF2563EB,
                  ).withValues(alpha: 0.14 * opacity),
                ),
              ),
            ),
            Transform.scale(
              scale: 0.92 + (_pulse.value * 0.08),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF2563EB),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.92),
                    width: 3,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 12,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.my_location_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SafetyZoneStyle {
  final Color fill;
  final Color stroke;

  const _SafetyZoneStyle({required this.fill, required this.stroke});
}
