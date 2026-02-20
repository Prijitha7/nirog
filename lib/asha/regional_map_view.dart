import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RegionalMapView extends StatelessWidget {
  const RegionalMapView({super.key});

  @override
  Widget build(BuildContext context) {
    const Color royalBlue = Color(0xFF2463EB);

    // Coordinate points for Dispur and surrounding Assam locations
    final List<Marker> locationMarkers = [
      // 3 Lake Locations (Water Source Monitoring)
      _buildMapMarker(
        const LatLng(26.1265, 91.8014),
        "Deepor Beel",
        Colors.blue,
      ),
      _buildMapMarker(
        const LatLng(26.1916, 91.7512),
        "Dighalipukhuri",
        Colors.blue,
      ),
      _buildMapMarker(
        const LatLng(26.1855, 91.7375),
        "Silsako Beel",
        Colors.blue,
      ),
      // 2 General Health/Admin Locations
      _buildMapMarker(
        const LatLng(26.1433, 91.7898),
        "Dispur Central",
        royalBlue,
      ),
      _buildMapMarker(
        const LatLng(26.1450, 91.7320),
        "Guwahati Ward 12",
        Colors.red,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Regional Health Map",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: royalBlue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: const LatLng(26.1433, 91.7898), // Centered on Dispur
          initialZoom: 12.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.smarthealth.app',
          ),
          MarkerLayer(markers: locationMarkers),
        ],
      ),
    );
  }

  Marker _buildMapMarker(LatLng point, String label, Color color) {
    return Marker(
      point: point,
      width: 80,
      height: 80,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 4),
              ],
            ),
            child: Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
          Icon(Icons.location_on, color: color, size: 30),
        ],
      ),
    );
  }
}
