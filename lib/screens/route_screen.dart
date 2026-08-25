import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart' hide NavigationMode;
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../services/emergency_service.dart';
import '../services/location_service.dart';
import '../services/marker_service.dart';
import '../widgets/desktop_route_details_panel.dart';
import '../widgets/bottom_sheet_widget.dart';
import '../widgets/map_widget.dart';
import '../widgets/navigation_mode_widgets.dart';
import 'safety_dashboard_page.dart';

class RouteScreen extends StatefulWidget {
  final List<LatLng> routePoints;

  final double? startLat;
  final double? startLon;

  final double? endLat;
  final double? endLon;
  final Map<String, dynamic> routeData;

  final String safetyScore;
  final String distance;
  final String estimatedTime;
  final String riskLevel;
  final String streetLights;
  final String policeNearby;
  final String hospitalsNearby;
  final String nodesTraversed;
  final List<Map<String, dynamic>> safetyPoints;

  const RouteScreen({
    super.key,
    required this.routePoints,
    required this.startLat,
    required this.startLon,
    required this.endLat,
    required this.endLon,
    required this.routeData,
    required this.safetyScore,
    required this.distance,
    required this.estimatedTime,
    required this.riskLevel,
    required this.streetLights,
    required this.policeNearby,
    required this.hospitalsNearby,
    required this.nodesTraversed,
    required this.safetyPoints,
  });

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen>
    with TickerProviderStateMixin {
  final MapController mapController = MapController();

  List<Marker> extraMarkers = [];
  LatLng? currentLocation;
  StreamSubscription<Position>? _positionSubscription;
  AnimationController? _cameraFollowController;
  AnimationController? _arrivalController;
  LatLng? _cameraFollowStart;
  LatLng? _cameraFollowTarget;
  double? _cameraFollowStartZoom;
  double? _cameraFollowTargetZoom;
  NavigationMode? _activeNavigationMode;
  NavigationPlaybackState _navigationPlaybackState =
      NavigationPlaybackState.idle;
  Timer? _demoStepTimer;
  bool _hasReachedDestination = false;
  bool _isArrivalOverlayVisible = false;
  bool _mapReady = false;
  bool _isRequestingLocation = false;
  bool _isProcessingEmergency = false;
  int _demoRouteIndex = 0;

  bool get _isNavigationMode => _activeNavigationMode != null;

  @override
  void initState() {
    super.initState();
    loadMarkers();
    _startLiveLocation();
  }

  @override
  void dispose() {
    final subscription = _positionSubscription;
    if (subscription != null) {
      unawaited(subscription.cancel());
    }
    _cameraFollowController?.dispose();
    _arrivalController?.dispose();
    super.dispose();
  }

  Future<void> loadMarkers() async {
    final markers = await MarkerService.loadMarkers();
    if (!mounted) {
      return;
    }

    setState(() {
      extraMarkers = markers;
    });
  }

  Future<void> _startLiveLocation() async {
    if (_isRequestingLocation) {
      return;
    }

    _isRequestingLocation = true;
    final position = await LocationService.getCurrentPosition();
    if (position != null && mounted) {
      setState(() {
        currentLocation = LatLng(position.latitude, position.longitude);
      });
      _startPositionStream();
    } else {
      _isRequestingLocation = false;
      return;
    }

    _isRequestingLocation = false;
  }

  Future<void> _centerOnMyLocation() async {
    if (currentLocation != null) {
      _animateCameraTo(currentLocation!, zoom: 16);
      return;
    }

    final position = await LocationService.getCurrentPosition();
    if (!mounted) {
      return;
    }

    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location permission is required to use My Location.'),
        ),
      );
      return;
    }

    final location = LatLng(position.latitude, position.longitude);
    setState(() {
      currentLocation = location;
    });
    _animateCameraTo(location, zoom: 16);
  }

  Future<void> _handleNavigationPressed() async {
    if (_isNavigationMode) {
      await _stopNavigationSession();
      return;
    }

    final selectedMode = await showNavigationModeSelectorSheet(context);
    if (!mounted || selectedMode == null) {
      return;
    }

    switch (selectedMode) {
      case NavigationMode.demo:
        await _startDemoNavigation();
        break;
      case NavigationMode.live:
        await _startLiveNavigation();
        break;
    }
  }

  Future<void> _startDemoNavigation() async {
    final route = widget.routePoints;
    if (route.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Demo navigation requires a route with at least two points.',
          ),
        ),
      );
      return;
    }

    await _stopNavigationSession(keepArrivalOverlay: false);
    if (!mounted) {
      return;
    }

    _demoStepTimer?.cancel();
    _demoStepTimer = null;

    _activeNavigationMode = NavigationMode.demo;
    _navigationPlaybackState = NavigationPlaybackState.running;
    _hasReachedDestination = false;
    _isArrivalOverlayVisible = false;

    final startPoint = route.first;
    setState(() {
      currentLocation = startPoint;
    });

    _scheduleDemoAdvance();
  }

  Future<void> _startLiveNavigation() async {
    final location = await _resolveCurrentLocation();
    if (!mounted) {
      return;
    }

    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Location permission is required to start live GPS navigation.',
          ),
        ),
      );
      return;
    }

    await _stopNavigationSession(keepArrivalOverlay: false);
    if (!mounted) {
      return;
    }

    _activeNavigationMode = NavigationMode.live;
    _navigationPlaybackState = NavigationPlaybackState.running;
    _hasReachedDestination = false;
    _isArrivalOverlayVisible = false;

    setState(() {
      currentLocation = location;
    });

    _startPositionStream();
    _checkForArrival(location);
  }

  Future<void> _pauseNavigation() async {
    if (!_isNavigationMode ||
        _navigationPlaybackState != NavigationPlaybackState.running) {
      return;
    }

    if (_activeNavigationMode == NavigationMode.demo) {
      _demoStepTimer?.cancel();
      _demoStepTimer = null;
    } else {
      final subscription = _positionSubscription;
      _positionSubscription = null;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
    }

    if (!mounted) {
      _navigationPlaybackState = NavigationPlaybackState.paused;
      return;
    }

    setState(() {
      _navigationPlaybackState = NavigationPlaybackState.paused;
    });
  }

  Future<void> _resumeNavigation() async {
    if (!_isNavigationMode ||
        _navigationPlaybackState != NavigationPlaybackState.paused) {
      return;
    }

    if (!mounted) {
      _navigationPlaybackState = NavigationPlaybackState.running;
      return;
    }

    setState(() {
      _navigationPlaybackState = NavigationPlaybackState.running;
    });

    if (_activeNavigationMode == NavigationMode.demo) {
      _scheduleDemoAdvance();
    } else {
      _startPositionStream();
      if (currentLocation != null) {
        _checkForArrival(currentLocation!);
      }
    }
  }

  Future<void> _restartNavigation() async {
    if (_activeNavigationMode == null) {
      return;
    }

    final mode = _activeNavigationMode!;
    await _stopNavigationSession(keepArrivalOverlay: false);
    if (!mounted) {
      return;
    }

    switch (mode) {
      case NavigationMode.demo:
        await _startDemoNavigation();
        break;
      case NavigationMode.live:
        await _startLiveNavigation();
        break;
    }
  }

  Future<void> _stopNavigationSession({bool keepArrivalOverlay = false}) async {
    final subscription = _positionSubscription;
    _positionSubscription = null;
    if (subscription != null) {
      unawaited(subscription.cancel());
    }

    _demoStepTimer?.cancel();
    _demoStepTimer = null;

    _cameraFollowController?.dispose();
    _cameraFollowController = null;

    if (mounted) {
      setState(() {
        _activeNavigationMode = null;
        _navigationPlaybackState = NavigationPlaybackState.idle;
        if (!keepArrivalOverlay) {
          _isArrivalOverlayVisible = false;
        }
      });
    } else {
      _activeNavigationMode = null;
      _navigationPlaybackState = NavigationPlaybackState.idle;
      if (!keepArrivalOverlay) {
        _isArrivalOverlayVisible = false;
      }
    }
  }

  void _scheduleDemoAdvance() {
    if (!_isNavigationMode ||
        _activeNavigationMode != NavigationMode.demo ||
        _navigationPlaybackState != NavigationPlaybackState.running) {
      return;
    }

    final route = widget.routePoints;
    if (_demoRouteIndex >= route.length - 1) {
      _handleDestinationReached(route.last);
      return;
    }

    final start = route[_demoRouteIndex];
    final nextIndex = _demoRouteIndex + 1;
    final end = route[nextIndex];
    final segmentDuration = _demoSegmentDuration(start, end);

    _demoStepTimer?.cancel();
    _demoStepTimer = Timer(segmentDuration, () {
      if (!mounted ||
          _activeNavigationMode != NavigationMode.demo ||
          _navigationPlaybackState != NavigationPlaybackState.running) {
        return;
      }

      _demoRouteIndex = nextIndex;
      setState(() {
        currentLocation = end;
      });

      if (_demoRouteIndex >= route.length - 1) {
        _handleDestinationReached(end);
      } else {
        _scheduleDemoAdvance();
      }
    });
  }

  Duration _demoSegmentDuration(LatLng start, LatLng end) {
    const distance = Distance();
    final meters = distance.as(LengthUnit.Meter, start, end);
    final milliseconds = (900 + (meters * 12)).clamp(900, 2600).round();
    return Duration(milliseconds: milliseconds);
  }

  Future<LatLng?> _resolveCurrentLocation() async {
    final position = await LocationService.getCurrentPosition();
    if (!mounted || position == null) {
      return null;
    }

    final location = LatLng(position.latitude, position.longitude);
    setState(() {
      currentLocation = location;
    });
    return location;
  }

  void _onMapReady() {
    _mapReady = true;
    if (_isNavigationMode && currentLocation != null) {
      _animateCameraTo(currentLocation!);
    }
  }

  LatLng? get _destinationLocation {
    final lat = widget.endLat;
    final lon = widget.endLon;
    if (lat == null || lon == null) {
      return null;
    }

    return LatLng(lat, lon);
  }

  void _startPositionStream() {
    if (_positionSubscription != null ||
        _activeNavigationMode != NavigationMode.live ||
        _navigationPlaybackState != NavigationPlaybackState.running) {
      return;
    }

    _positionSubscription = LocationService.positionStream().listen(
      (position) {
        if (!mounted ||
            _activeNavigationMode != NavigationMode.live ||
            _navigationPlaybackState != NavigationPlaybackState.running) {
          return;
        }

        final nextLocation = LatLng(position.latitude, position.longitude);
        if (_shouldUpdateCurrentLocation(nextLocation)) {
          setState(() {
            currentLocation = nextLocation;
          });
          _checkForArrival(nextLocation);
        }
      },
      onError: (error) {
        final subscription = _positionSubscription;
        _positionSubscription = null;
        if (subscription != null) {
          unawaited(subscription.cancel());
        }

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Live location tracking stopped temporarily.'),
          ),
        );
      },
    );
  }

  void _checkForArrival(LatLng location) {
    if (_hasReachedDestination) {
      return;
    }

    final destination = _destinationLocation;
    if (destination == null) {
      return;
    }

    const distance = Distance();
    final meters = distance.as(LengthUnit.Meter, location, destination);

    if (meters <= 20) {
      _handleDestinationReached(destination);
    }
  }

  Future<void> _handleDestinationReached(LatLng destination) async {
    if (_hasReachedDestination) {
      return;
    }

    _hasReachedDestination = true;
    _stopNavigationSession(keepArrivalOverlay: true);

    if (!mounted) {
      return;
    }

    setState(() {
      currentLocation = destination;
      _isArrivalOverlayVisible = true;
    });

    _arrivalController?.dispose();
    final controller = AnimationController(
      duration: const Duration(milliseconds: 420),
      vsync: this,
    );
    _arrivalController = controller;
    controller.forward();
  }

  Future<void> _dismissArrivalOverlay() async {
    final controller = _arrivalController;
    if (controller == null) {
      if (mounted) {
        setState(() {
          _isArrivalOverlayVisible = false;
        });
      }
      return;
    }

    await controller.reverse();
    controller.dispose();
    if (identical(_arrivalController, controller)) {
      _arrivalController = null;
    }
    if (!mounted) {
      return;
    }

    setState(() {
      _isArrivalOverlayVisible = false;
    });
  }

  void _animateCameraTo(LatLng target, {double? zoom}) {
    if (!_mapReady) {
      return;
    }

    _cameraFollowController?.dispose();
    _cameraFollowController = null;

    final camera = mapController.camera;
    _cameraFollowStart = camera.center;
    _cameraFollowTarget = target;
    _cameraFollowStartZoom = camera.zoom;
    _cameraFollowTargetZoom = zoom ?? camera.zoom;

    final controller = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );
    _cameraFollowController = controller;
    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOutCubic,
    );

    controller.addListener(() {
      if (!mounted ||
          _cameraFollowStart == null ||
          _cameraFollowTarget == null) {
        return;
      }

      final progress = animation.value;
      final center = LatLng(
        _lerpDouble(
          _cameraFollowStart!.latitude,
          _cameraFollowTarget!.latitude,
          progress,
        ),
        _lerpDouble(
          _cameraFollowStart!.longitude,
          _cameraFollowTarget!.longitude,
          progress,
        ),
      );
      final nextZoom = _lerpDouble(
        _cameraFollowStartZoom ?? camera.zoom,
        _cameraFollowTargetZoom ?? camera.zoom,
        progress,
      );

      mapController.move(center, nextZoom, id: 'GuardianMap#NavigationFollow');
    });

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        if (identical(_cameraFollowController, controller)) {
          _cameraFollowController = null;
        }
        controller.dispose();
      }
    });

    controller.forward();
  }

  Future<void> _handleEmergencyPressed() async {
    if (_isProcessingEmergency) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Emergency SOS'),
          content: const Text(
            'This will open the emergency dialer and prepare your live location for sharing.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              child: const Text('Call Now'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _isProcessingEmergency = true;
    });

    try {
      final liveLocation = await EmergencyService.prepareLiveLocation();
      if (liveLocation != null && mounted) {
        setState(() {
          currentLocation = liveLocation;
        });
      }

      final launched = await EmergencyService.callEmergency();
      if (!mounted) {
        return;
      }

      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the emergency dialer.')),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(EmergencyService.formatLiveLocation(currentLocation)),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('SOS failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingEmergency = false;
        });
      }
    }
  }

  Future<void> _openSafetyDashboard() async {
    if (!mounted) {
      return;
    }

    await Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 620),
        pageBuilder: (_, animation, secondaryAnimation) => SafetyDashboardPage(
          routeData: widget.routeData,
          routePoints: widget.routePoints,
          startLat: widget.startLat,
          startLon: widget.startLon,
          endLat: widget.endLat,
          endLon: widget.endLon,
          currentLocation: currentLocation,
          safetyScore: widget.safetyScore,
          distance: widget.distance,
          estimatedTime: widget.estimatedTime,
          riskLevel: widget.riskLevel,
          streetLights: widget.streetLights,
          policeNearby: widget.policeNearby,
          hospitalsNearby: widget.hospitalsNearby,
          nodesTraversed: widget.nodesTraversed,
          safetyPoints: widget.safetyPoints,
          remainingDistance: _remainingDistanceKm().toStringAsFixed(1),
          remainingEta: _remainingEta(),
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
                begin: const Offset(0.05, 0.03),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }
  void _zoomIn() {
    mapController.move(
      mapController.camera.center,
      mapController.camera.zoom + 1,
    );
  }

  void _zoomOut() {
    mapController.move(
      mapController.camera.center,
      mapController.camera.zoom - 1,
    );
  }

  void _resetRotation() {
    mapController.rotate(0);
  }

  bool _shouldUpdateCurrentLocation(LatLng nextLocation) {
    final current = currentLocation;
    if (current == null) {
      return true;
    }

    const distance = Distance();
    return distance.as(LengthUnit.Meter, current, nextLocation) >= 5;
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

  String _scoreLabel(double score) {
    if (score >= 80) {
      return 'Very Safe';
    }
    if (score >= 60) {
      return 'Moderately Safe';
    }
    if (score >= 40) {
      return 'Caution';
    }
    return 'High Risk';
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

  double _routeDistanceKm() {
    final points = widget.routePoints;
    if (points.length < 2) {
      return _parseScore(widget.distance).clamp(0, double.infinity).toDouble();
    }

    const distance = Distance();
    var total = 0.0;
    for (var i = 0; i < points.length - 1; i++) {
      total += distance.as(LengthUnit.Kilometer, points[i], points[i + 1]);
    }
    return total > 0 ? total : _parseScore(widget.distance);
  }

  double _remainingDistanceKm() {
    final destination = _destinationLocation;
    final location = currentLocation;
    if (destination == null || location == null) {
      return _routeDistanceKm();
    }

    const distance = Distance();
    return distance
        .as(LengthUnit.Kilometer, location, destination)
        .clamp(0, double.infinity)
        .toDouble();
  }

  double _routeProgressValue() {
    final totalDistance = _routeDistanceKm();
    if (totalDistance <= 0) {
      return _isNavigationMode ? 0.15 : 0;
    }

    final remaining = _remainingDistanceKm();
    final progress = 1 - (remaining / totalDistance);
    return progress.clamp(0.0, 1.0);
  }

  String _remainingEta() {
    final remainingDistance = _remainingDistanceKm();
    if (remainingDistance <= 0) {
      return '0';
    }

    const averageSpeedKmh = 32.0;
    final hours = remainingDistance / averageSpeedKmh;
    final minutes = (hours * 60).round();
    return minutes < 1 ? '1' : minutes.toString();
  }

  String _navigationStatusLabel() {
    if (_isArrivalOverlayVisible) {
      return 'Destination Reached';
    }
    if (!_isNavigationMode) {
      return 'Ready to Navigate';
    }

    final modeLabel = switch (_activeNavigationMode) {
      NavigationMode.demo => 'Demo Simulation',
      NavigationMode.live => 'Live GPS Navigation',
      null => 'Navigation Mode',
    };

    final stateLabel = switch (_navigationPlaybackState) {
      NavigationPlaybackState.running => 'Running',
      NavigationPlaybackState.paused => 'Paused',
      NavigationPlaybackState.idle => 'Ready',
    };

    return '$modeLabel - $stateLabel';
  }

  Widget _buildDesktopMapPanel() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.12),
              blurRadius: 30,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MapWidget(
              mapController: mapController,
              routePoints: widget.routePoints,
              startLat: widget.startLat,
              startLon: widget.startLon,
              endLat: widget.endLat,
              endLon: widget.endLon,
              currentLocation: currentLocation,
              extraMarkers: extraMarkers,
              safetyPoints: widget.safetyPoints,
              isNavigationMode: _isNavigationMode,
              onMapReady: _onMapReady,
              cameraFitPadding: const EdgeInsets.fromLTRB(72, 72, 96, 72),
            ),
            IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x160F172A),
                      Colors.transparent,
                      Colors.transparent,
                      Color(0x120F172A),
                    ],
                    stops: [0.0, 0.18, 0.74, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: SafeArea(
                bottom: false,
                child: _GlassIconButton(
                  heroTag: 'desktop-back',
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.pop(context),
                  semanticLabel: 'Back',
                  size: 44,
                ),
              ),
            ),
            Positioned(
              right: 16,
              top: 16,
              child: SafeArea(
                bottom: false,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.92, end: 1),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Column(
                    children: [
                      _GlassIconButton(
                        heroTag: 'desktop-zoom-in',
                        icon: Icons.add_rounded,
                        onPressed: _zoomIn,
                        semanticLabel: 'Zoom in',
                      ),
                      const SizedBox(height: 10),
                      _GlassIconButton(
                        heroTag: 'desktop-zoom-out',
                        icon: Icons.remove_rounded,
                        onPressed: _zoomOut,
                        semanticLabel: 'Zoom out',
                      ),
                      const SizedBox(height: 10),
                      _GlassIconButton(
                        heroTag: 'desktop-my-location',
                        icon: Icons.my_location_rounded,
                        onPressed: _centerOnMyLocation,
                        semanticLabel: 'Center on my location',
                      ),
                      const SizedBox(height: 10),
                      _GlassIconButton(
                        heroTag: 'desktop-compass',
                        icon: Icons.explore_rounded,
                        onPressed: _resetRotation,
                        semanticLabel: 'Reset compass',
                      ),
                      const SizedBox(height: 10),
                      _GlassIconButton(
                        heroTag: 'desktop-re-center',
                        icon: Icons.center_focus_strong_rounded,
                        onPressed: _centerOnMyLocation,
                        semanticLabel: 'Re-center',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.9, end: 1),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _DashboardButton(
                        onPressed: _openSafetyDashboard,
                      ),
                      const SizedBox(width: 12),
                      _SosButton(
                        isBusy: _isProcessingEmergency,
                        onPressed: _handleEmergencyPressed,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopSidePanel({
    required double routeProgress,
    required String remainingDistance,
    required String remainingEta,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.94, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(18 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: DesktopRouteDetailsPanel(
        safetyScore: widget.safetyScore,
        distance: widget.distance,
        estimatedTime: widget.estimatedTime,
        remainingDistance: remainingDistance,
        remainingEta: remainingEta,
        routeProgress: routeProgress,
        riskLevel: widget.riskLevel,
        streetLights: widget.streetLights,
        policeNearby: widget.policeNearby,
        hospitalsNearby: widget.hospitalsNearby,
        nodesTraversed: widget.nodesTraversed,
        isNavigationMode: _isNavigationMode,
        activeNavigationMode: _activeNavigationMode,
        navigationPlaybackState: _navigationPlaybackState,
        navigationStatus: _navigationStatusLabel(),
        onNavigationPressed: _handleNavigationPressed,
        onPausePressed: _pauseNavigation,
        onResumePressed: _resumeNavigation,
        onStopPressed: () => _stopNavigationSession(),
        onRestartPressed: _restartNavigation,
        onBackPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildMobileShell({
    required bool isTablet,
    required double scoreValue,
    required Color scoreColor,
  }) {
    final mediaQuery = MediaQuery.of(context);
    final safeTop = mediaQuery.padding.top;
    final safeRight = mediaQuery.padding.right;
    final safeBottom = mediaQuery.padding.bottom;
    final controlTop = safeTop + 78;
    final controlRight = safeRight + 12;
    final sosBottom = safeBottom + (mediaQuery.size.height * 0.16) + 16;
    final routeLegendMaxWidth = isTablet ? 300.0 : 220.0;
    final bottomSheetInitial = isTablet ? 0.24 : 0.22;
    final bottomSheetMax = isTablet ? 0.68 : 0.58;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          MapWidget(
            mapController: mapController,
            routePoints: widget.routePoints,
            startLat: widget.startLat,
            startLon: widget.startLon,
            endLat: widget.endLat,
            endLon: widget.endLon,
            currentLocation: currentLocation,
            extraMarkers: extraMarkers,
            safetyPoints: widget.safetyPoints,
            isNavigationMode: _isNavigationMode,
            onMapReady: _onMapReady,
            cameraFitPadding: const EdgeInsets.all(50),
          ),
          IgnorePointer(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x1A000000),
                    Colors.transparent,
                    Colors.transparent,
                    Color(0x0F000000),
                  ],
                  stops: [0.0, 0.2, 0.72, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(left: 10, right: 10, top: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 44,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _GlassIconButton(
                            heroTag: 'back',
                            icon: Icons.arrow_back_rounded,
                            onPressed: () => Navigator.pop(context),
                            semanticLabel: 'Back',
                            size: 44,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _GlassHeaderCard(
                              title: 'Guardian Route',
                              subtitle: 'Safe navigation',
                              score: scoreValue,
                              accent: scoreColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _SummaryPill(
                          icon: Icons.verified_rounded,
                          label: _scoreLabel(scoreValue),
                          accent: scoreColor,
                        ),
                        _SummaryPill(
                          icon: Icons.route_rounded,
                          label: '${widget.distance} km',
                          accent: const Color(0xFF2563EB),
                        ),
                        _SummaryPill(
                          icon: Icons.schedule_rounded,
                          label: '${widget.estimatedTime} min',
                          accent: const Color(0xFFF97316),
                        ),
                        _SummaryPill(
                          icon: Icons.warning_amber_rounded,
                          label: widget.riskLevel,
                          accent: _riskColor(widget.riskLevel),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: controlRight,
            top: controlTop,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.92, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) {
                return Transform.scale(scale: scale, child: child);
              },
              child: Column(
                children: [
                  _GlassIconButton(
                    heroTag: 'zoom-in',
                    icon: Icons.add_rounded,
                    onPressed: _zoomIn,
                    semanticLabel: 'Zoom in',
                  ),
                  const SizedBox(height: 10),
                  _GlassIconButton(
                    heroTag: 'zoom-out',
                    icon: Icons.remove_rounded,
                    onPressed: _zoomOut,
                    semanticLabel: 'Zoom out',
                  ),
                  const SizedBox(height: 10),
                  _GlassIconButton(
                    heroTag: 'my-location',
                    icon: Icons.my_location_rounded,
                    onPressed: _centerOnMyLocation,
                    semanticLabel: 'Center on my location',
                  ),
                  const SizedBox(height: 10),
                  _GlassIconButton(
                    heroTag: 'compass',
                    icon: Icons.explore_rounded,
                    onPressed: _resetRotation,
                    semanticLabel: 'Reset compass',
                  ),
                  const SizedBox(height: 10),
                  _GlassIconButton(
                    heroTag: 're-center',
                    icon: Icons.center_focus_strong_rounded,
                    onPressed: _centerOnMyLocation,
                    semanticLabel: 'Re-center',
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 12,
            bottom: sosBottom,
            child: SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: routeLegendMaxWidth),
                child: const _RouteLegendCard(),
              ),
            ),
          ),
          Positioned(
            right: controlRight,
            bottom: sosBottom,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.9, end: 1),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) {
                return Transform.scale(scale: scale, child: child);
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DashboardButton(
                    compact: true,
                    onPressed: _openSafetyDashboard,
                  ),
                  const SizedBox(width: 10),
                  _SosButton(
                    isBusy: _isProcessingEmergency,
                    onPressed: _handleEmergencyPressed,
                  ),
                ],
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: bottomSheetInitial,
            minChildSize: 0.12,
            maxChildSize: bottomSheetMax,
            builder: (context, controller) {
              return BottomSheetWidget(
                scrollController: controller,
                safetyScore: widget.safetyScore,
                distance: widget.distance,
                estimatedTime: widget.estimatedTime,
                riskLevel: widget.riskLevel,
                streetLights: widget.streetLights,
                policeNearby: widget.policeNearby,
                hospitalsNearby: widget.hospitalsNearby,
                nodesTraversed: widget.nodesTraversed,
                isNavigationMode: _isNavigationMode,
                activeNavigationMode: _activeNavigationMode,
                navigationPlaybackState: _navigationPlaybackState,
                onNavigationPressed: _handleNavigationPressed,
                onPausePressed: _pauseNavigation,
                onResumePressed: _resumeNavigation,
                onStopPressed: () => _stopNavigationSession(),
                onRestartPressed: _restartNavigation,
              );
            },
          ),
          if (_isArrivalOverlayVisible && _arrivalController != null)
            Positioned.fill(
              child: _DestinationReachedOverlay(
                animation: _arrivalController!,
                onDismiss: _dismissArrivalOverlay,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;
        final isTablet =
            constraints.maxWidth >= 700 && constraints.maxWidth < 1000;
        final scoreValue = _parseScore(widget.safetyScore);
        final scoreColor = _scoreColor(scoreValue);
        final remainingDistance = _remainingDistanceKm().toStringAsFixed(1);
        final remainingEta = _remainingEta();
        final routeProgress = _routeProgressValue();

        if (isDesktop) {
          return Scaffold(
            backgroundColor: const Color(0xFFF6F8FC),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(flex: 7, child: _buildDesktopMapPanel()),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: _buildDesktopSidePanel(
                        routeProgress: routeProgress,
                        remainingDistance: remainingDistance,
                        remainingEta: remainingEta,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return _buildMobileShell(
          isTablet: isTablet,
          scoreValue: scoreValue,
          scoreColor: scoreColor,
        );
      },
    );
  }

  double _lerpDouble(double begin, double end, double t) {
    return begin + (end - begin) * t;
  }
}

class _DestinationReachedOverlay extends StatelessWidget {
  final Animation<double> animation;
  final VoidCallback onDismiss;

  const _DestinationReachedOverlay({
    required this.animation,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final eased = Curves.easeOutCubic.transform(animation.value);
        final opacity = eased.clamp(0.0, 1.0);
        final scale = 0.86 + (0.14 * eased);

        return IgnorePointer(
          ignoring: opacity == 0,
          child: Container(
            color: Colors.black.withValues(alpha: 0.22 * opacity),
            child: Center(
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        width: 320,
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.92),
                              Colors.white.withValues(alpha: 0.78),
                              const Color(0xFFF0FDF4).withValues(alpha: 0.94),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(
                              0xFF86EFAC,
                            ).withValues(alpha: 0.55),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF16A34A,
                              ).withValues(alpha: 0.22),
                              blurRadius: 28,
                              offset: const Offset(0, 16),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF22C55E),
                                    Color(0xFF16A34A),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF16A34A,
                                    ).withValues(alpha: 0.28),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 42,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              '?? Destination Reached',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'You reached safely.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: onDismiss,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF16A34A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.done_rounded),
                                label: const Text(
                                  'Continue',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _SummaryPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.92),
                Colors.white.withValues(alpha: 0.72),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Route Legend',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              _LegendRow(color: const Color(0xFF5B4BFF), label: 'Safe route'),
              const SizedBox(height: 8),
              _LegendRow(
                color: const Color(0xFF06B6D4),
                label: 'Live location',
              ),
              const SizedBox(height: 8),
              _LegendRow(color: const Color(0xFF16A34A), label: 'Start'),
              const SizedBox(height: 8),
              _LegendRow(color: const Color(0xFFEF4444), label: 'Destination'),
            ],
          ),
        ),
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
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

class _GlassHeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double score;
  final Color accent;

  const _GlassHeaderCard({
    required this.title,
    required this.subtitle,
    required this.score,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.9),
                Colors.white.withValues(alpha: 0.72),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.42),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Hero(
                tag: 'guardian-shield-hero',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accent.withValues(alpha: 0.95),
                        const Color(0xFF3B82F6).withValues(alpha: 0.88),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.24),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.24)),
                ),
                child: Text(
                  '${score.toStringAsFixed(score % 1 == 0 ? 0 : 1)}%',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatefulWidget {
  final String heroTag;
  final IconData icon;
  final VoidCallback onPressed;
  final String semanticLabel;
  final double size;

  const _GlassIconButton({
    required this.heroTag,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.size = 46,
  });

  @override
  State<_GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<_GlassIconButton> {
  bool _isPressed = false;
  bool _isHovered = false;

  void _handleTapDown(TapDownDetails _) {
    setState(() {
      _isPressed = true;
    });
  }

  void _handleTapEnd([TapUpDetails? _]) {
    setState(() {
      _isPressed = false;
    });
    widget.onPressed();
  }

  void _handleTapCancel() {
    setState(() {
      _isPressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      button: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: _handleTapDown,
          onTapUp: _handleTapEnd,
          onTapCancel: _handleTapCancel,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 160),
            scale: _isPressed ? 0.94 : (_isHovered ? 1.04 : 1.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.95),
                        Colors.white.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(widget.size * 0.39),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.72),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(
                          0xFF1E3A8A,
                        ).withValues(alpha: _isHovered ? 0.16 : 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.icon,
                    size: widget.size * 0.46,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool compact;

  const _DashboardButton({
    required this.onPressed,
    this.compact = false,
  });

  @override
  State<_DashboardButton> createState() => _DashboardButtonState();
}

class _DashboardButtonState extends State<_DashboardButton> {
  bool _isPressed = false;
  bool _isHovered = false;

  void _handleTapDown(TapDownDetails _) {
    setState(() {
      _isPressed = true;
    });
  }

  void _handleTapEnd([TapUpDetails? _]) {
    setState(() {
      _isPressed = false;
    });
    widget.onPressed();
  }

  void _handleTapCancel() {
    setState(() {
      _isPressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.compact ? 138.0 : 156.0;

    return Semantics(
      label: 'Dashboard',
      button: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: _handleTapDown,
          onTapUp: _handleTapEnd,
          onTapCancel: _handleTapCancel,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 160),
            scale: _isPressed ? 0.95 : (_isHovered ? 1.03 : 1.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  width: width,
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF7C3AED).withValues(alpha: 0.95),
                        const Color(0xFF2563EB).withValues(alpha: 0.9),
                        const Color(0xFF06B6D4).withValues(alpha: 0.84),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.36),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF06B6D4).withValues(
                          alpha: _isHovered ? 0.28 : 0.18,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.dashboard_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Dashboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class _SosButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isBusy;

  const _SosButton({required this.onPressed, required this.isBusy});

  @override
  State<_SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<_SosButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails _) {
    setState(() {
      _isPressed = true;
    });
  }

  void _handleTapEnd([TapUpDetails? _]) {
    setState(() {
      _isPressed = false;
    });
  }

  void _handleTapCancel() {
    setState(() {
      _isPressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'SOS',
      button: true,
      child: GestureDetector(
        onTapDown: widget.isBusy ? null : _handleTapDown,
        onTapUp: widget.isBusy ? null : _handleTapEnd,
        onTapCancel: widget.isBusy ? null : _handleTapCancel,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.red.withValues(alpha: _isPressed ? 0.2 : 0.3),
                blurRadius: _isPressed ? 12 : 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: FloatingActionButton.extended(
            heroTag: 'sos',
            onPressed: widget.isBusy ? null : widget.onPressed,
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
            elevation: 0,
            icon: widget.isBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.sos_rounded),
            label: Text(
              widget.isBusy ? 'Calling...' : 'SOS',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
  }
}





