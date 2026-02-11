import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapWidget extends StatelessWidget {
  final CameraPosition initialCameraPosition;
  final Function(GoogleMapController) onMapCreated;
  final Marker? marker;
  final List<LatLng> polylinePoints;

  const MapWidget({
    super.key,
    required this.initialCameraPosition,
    required this.onMapCreated,
    required this.marker,
    required this.polylinePoints,
  });

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: initialCameraPosition,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      onMapCreated: onMapCreated,
      markers: marker != null ? {marker!} : {},
      polylines: {
        Polyline(
          polylineId: const PolylineId('route'),
          points: polylinePoints,
          color: Colors.blue,
          width: 5,
        ),
      },
    );
  }
}
