import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/firestore_service.dart';

class GPSTrackingScreen extends StatefulWidget {
  final String? emergencyId;
  final String? targetUserId;

  const GPSTrackingScreen({
    super.key,
    this.emergencyId,
    this.targetUserId,
  });

  @override
  State<GPSTrackingScreen> createState() => _GPSTrackingScreenState();
}

class _GPSTrackingScreenState extends State<GPSTrackingScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  Position? _currentPosition;
  bool _isLoading = true;
  String _estimatedTime = 'Calculating...';

  @override
  void initState() {
    super.initState();
    _initializeTracking();
  }

  Future<void> _initializeTracking() async {
    try {
      // Get current location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });

      // Add current location marker
      _addMarker(
        LatLng(position.latitude, position.longitude),
        'Your Location',
        BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      );

      // If tracking emergency, load emergency location
      if (widget.emergencyId != null) {
        await _loadEmergencyLocation();
      }

      // If tracking user, load user location
      if (widget.targetUserId != null) {
        await _loadUserLocation();
      }

      // Start location updates
      _startLocationUpdates();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadEmergencyLocation() async {
    final emergency = await _firestoreService.getEmergency(widget.emergencyId!);
    if (emergency != null) {
      final emergencyLocation = LatLng(
        emergency.location.latitude,
        emergency.location.longitude,
      );

      _addMarker(
        emergencyLocation,
        'Emergency',
        BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      );

      // Draw route from current location to emergency
      if (_currentPosition != null) {
        _drawRoute(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          emergencyLocation,
        );
      }

      // Move camera to show both locations
      _moveCameraToShowBoth(
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        emergencyLocation,
      );
    }
  }

  Future<void> _loadUserLocation() async {
    final user = await _firestoreService.getUser(widget.targetUserId!);
    if (user != null && user.currentLocation != null) {
      final userLocation = LatLng(
        user.currentLocation!.latitude,
        user.currentLocation!.longitude,
      );

      _addMarker(
        userLocation,
        user.fullName ?? 'User',
        BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      );

      // Draw route from current location to user
      if (_currentPosition != null) {
        _drawRoute(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          userLocation,
        );
      }

      // Move camera to show both locations
      _moveCameraToShowBoth(
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        userLocation,
      );

      // Calculate estimated time
      _calculateETA(userLocation);
    }
  }

  void _addMarker(LatLng position, String label, BitmapDescriptor icon) {
    setState(() {
      _markers.add(
        Marker(
          markerId: MarkerId(label),
          position: position,
          infoWindow: InfoWindow(title: label),
          icon: icon,
        ),
      );
    });
  }

  void _drawRoute(LatLng start, LatLng end) {
    setState(() {
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: [start, end],
          color: AppColors.primary,
          width: 5,
          patterns: [PatternItem.dash(30), PatternItem.gap(20)],
        ),
      );
    });
  }

  void _moveCameraToShowBoth(LatLng pos1, LatLng pos2) {
    if (_mapController == null) return;

    final bounds = LatLngBounds(
      southwest: LatLng(
        pos1.latitude < pos2.latitude ? pos1.latitude : pos2.latitude,
        pos1.longitude < pos2.longitude ? pos1.longitude : pos2.longitude,
      ),
      northeast: LatLng(
        pos1.latitude > pos2.latitude ? pos1.latitude : pos2.latitude,
        pos1.longitude > pos2.longitude ? pos1.longitude : pos2.longitude,
      ),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  void _calculateETA(LatLng destination) {
    // Simple ETA calculation based on distance
    // In production, use Google Maps Directions API
    if (_currentPosition == null) return;

    final distanceInMeters = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      destination.latitude,
      destination.longitude,
    );

    // Assume average speed of 50 km/h for urban areas
    final distanceInKm = distanceInMeters / 1000;
    final timeInMinutes = (distanceInKm / 50) * 60;

    setState(() {
      _estimatedTime = '${timeInMinutes.round()} min';
    });
  }

  void _startLocationUpdates() {
    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      setState(() {
        _currentPosition = position;
      });

      // Update current location marker
      _addMarker(
        LatLng(position.latitude, position.longitude),
        'Your Location',
        BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live GPS Tracking'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              if (_currentPosition != null && _mapController != null) {
                _mapController!.animateCamera(
                  CameraUpdate.newLatLng(
                    LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _currentPosition != null
                        ? LatLng(
                            _currentPosition!.latitude,
                            _currentPosition!.longitude,
                          )
                        : const LatLng(37.7749, -122.4194),
                    zoom: 15,
                  ),
                  markers: _markers,
                  polylines: _polylines,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  onMapCreated: (controller) {
                    setState(() {
                      _mapController = controller;
                    });
                  },
                ),
                // ETA Card
                if (_estimatedTime != 'Calculating...')
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.directions_car,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Estimated Arrival',
                                style: AppTextStyles.bodySmall(context),
                              ),
                              Text(
                                _estimatedTime,
                                style: AppTextStyles.headlineSmall(context).copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
