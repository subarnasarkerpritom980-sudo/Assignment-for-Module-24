import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../ widgets/info_card.dart';
import '../ widgets/map_widget.dart';


import '../services/location_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  Marker? _currentMarker;
  final List<LatLng> _polylinePoints = [];
  Timer? _timer;
  double? _lat;
  double? _lng;

  final CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(23.8103, 90.4125),
    zoom: 15,
  );

  @override
  void initState() {
    super.initState();
    _startTracking();
  }

  Future<void> _startTracking() async {
    await LocationService.ensurePermission();
    _updateLocation();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _updateLocation();
    });
  }

  Future<void> _updateLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (position == null) return;

    LatLng newLatLng = LatLng(position.latitude, position.longitude);

    setState(() {
      _lat = position.latitude;
      _lng = position.longitude;
      _polylinePoints.add(newLatLng);
      _currentMarker = Marker(
        markerId: const MarkerId('current_location'),
        position: newLatLng,
        infoWindow: InfoWindow(
          title: 'My current location',
          snippet: 'Lat: $_lat, Lng: $_lng',
        ),
      );
    });

    _mapController?.animateCamera(CameraUpdate.newLatLng(newLatLng));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📍 Real-Time Location Tracker'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          MapWidget(
            initialCameraPosition: _initialCameraPosition,
            onMapCreated: (controller) => _mapController = controller,
            marker: _currentMarker,
            polylinePoints: _polylinePoints,
          ),
          if (_lat != null && _lng != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: InfoCard(latitude: _lat!, longitude: _lng!),
            ),
        ],
      ),
    );
  }
}
