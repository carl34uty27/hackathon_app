import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class SafeTravelScreen extends StatefulWidget {
  const SafeTravelScreen({super.key});

  @override
  State<SafeTravelScreen> createState() => _SafeTravelScreenState();
}

class _SafeTravelScreenState extends State<SafeTravelScreen> {
  final MapController _mapController = MapController();

  // =========================================================
  // DEMO LOCATIONS
  // =========================================================

  final Map<String, LatLng> _locations = {
    'Aizawl': const LatLng(23.7271, 92.7176),
    'Gangtok': const LatLng(27.3389, 88.6065),
    'Shillong': const LatLng(25.5788, 91.8933),
  };

  String _startLocation = 'Aizawl';
  String _destinationLocation = 'Shillong';

  // =========================================================
  // CALCULATE DEMO MAP CENTER
  // =========================================================

  LatLng get _mapCenter {
    final start = _locations[_startLocation]!;
    final destination = _locations[_destinationLocation]!;

    return LatLng(
      (start.latitude + destination.latitude) / 2,
      (start.longitude + destination.longitude) / 2,
    );
  }

  // =========================================================
  // CREATE DEMO SAFE ROUTE
  //
  // Green route intentionally takes a different path from
  // the dangerous route.
  // =========================================================

  List<LatLng> _getSafeRoute() {
    final start = _locations[_startLocation]!;
    final destination = _locations[_destinationLocation]!;

    final middleLat = (start.latitude + destination.latitude) / 2;

    final middleLng = (start.longitude + destination.longitude) / 2;

    return [
      start,

      // Demo safer diversion
      LatLng(middleLat + 0.8, middleLng - 0.6),

      LatLng(middleLat + 0.4, middleLng - 1.0),

      destination,
    ];
  }

  // =========================================================
  // CREATE DEMO DANGEROUS ROUTE
  // =========================================================

  List<LatLng> _getDangerRoute() {
    final start = _locations[_startLocation]!;
    final destination = _locations[_destinationLocation]!;

    final middleLat = (start.latitude + destination.latitude) / 2;

    final middleLng = (start.longitude + destination.longitude) / 2;

    return [
      start,

      // Demo route passing through dangerous area
      LatLng(middleLat - 0.2, middleLng + 0.2),

      LatLng(middleLat - 0.5, middleLng + 0.5),

      destination,
    ];
  }

  // =========================================================
  // DEMO LANDSLIDE LOCATIONS
  //
  // These crosses appear only on the dangerous route.
  // =========================================================

  List<LatLng> _getLandslidePoints() {
    final dangerRoute = _getDangerRoute();

    return [dangerRoute[1], dangerRoute[2]];
  }

  // =========================================================
  // UPDATE ROUTE
  // =========================================================

  void _updateRoute() {
    if (_startLocation == _destinationLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please choose different starting and destination locations.',
          ),
        ),
      );

      return;
    }

    setState(() {});

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([
            _locations[_startLocation]!,
            _locations[_destinationLocation]!,
          ]),
          padding: const EdgeInsets.all(50),
        ),
      );
    });
  }

  // =========================================================
  // LOCATION DROPDOWN
  // =========================================================

  Widget _buildLocationDropdown({
    required String label,
    required IconData icon,
    required String value,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF2563EB)),

            const SizedBox(width: 8),

            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),

        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: _locations.keys
                  .map(
                    (location) => DropdownMenuItem(
                      value: location,
                      child: Text(location),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final startPoint = _locations[_startLocation]!;

    final destinationPoint = _locations[_destinationLocation]!;

    final safeRoute = _getSafeRoute();

    final dangerRoute = _getDangerRoute();

    final landslidePoints = _getLandslidePoints();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safe Travel'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =============================================
            // PAGE DESCRIPTION
            // =============================================
            const Text(
              'Find a Safer Travel Route',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            const Text(
              'Choose your starting point and destination. '
              'The system displays a safer demo route and '
              'an alternative route containing landslide risk areas.',
              style: TextStyle(color: Color(0xFF64748B), height: 1.4),
            ),

            const SizedBox(height: 20),

            // =============================================
            // START LOCATION
            // =============================================
            _buildLocationDropdown(
              label: 'Starting Location',
              icon: Icons.trip_origin,
              value: _startLocation,
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  _startLocation = value;
                });

                _updateRoute();
              },
            ),

            const SizedBox(height: 16),

            // =============================================
            // DESTINATION
            // =============================================
            _buildLocationDropdown(
              label: 'Destination',
              icon: Icons.location_on,
              value: _destinationLocation,
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  _destinationLocation = value;
                });

                _updateRoute();
              },
            ),

            const SizedBox(height: 20),

            // =============================================
            // ROUTE SUMMARY
            // =============================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.route, color: Color(0xFF2563EB)),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      '$_startLocation → $_destinationLocation',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // =============================================
            // REAL MAP
            // =============================================
            SizedBox(
              height: 420,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    FlutterMap(
                      key: ValueKey('$_startLocation-$_destinationLocation'),

                      mapController: _mapController,

                      options: MapOptions(
                        initialCenter: _mapCenter,

                        initialZoom: 7,
                      ),

                      children: [
                        // ===================================
                        // OPENSTREETMAP
                        // ===================================
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                          userAgentPackageName: 'com.example.hackathon_app',
                        ),

                        // ===================================
                        // SAFE ROUTE
                        // ===================================
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: safeRoute,
                              strokeWidth: 7,
                              color: Colors.green,
                            ),
                          ],
                        ),

                        // ===================================
                        // DANGEROUS ROUTE
                        // ===================================
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: dangerRoute,
                              strokeWidth: 7,
                              color: Colors.red,
                            ),
                          ],
                        ),

                        // ===================================
                        // START / DESTINATION / LANDSLIDES
                        // ===================================
                        MarkerLayer(
                          markers: [
                            // START
                            Marker(
                              point: startPoint,
                              width: 55,
                              height: 55,
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2563EB),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.trip_origin,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),

                            // DESTINATION
                            Marker(
                              point: destinationPoint,
                              width: 60,
                              height: 60,
                              child: const Icon(
                                Icons.location_on,
                                color: Color(0xFF2563EB),
                                size: 52,
                              ),
                            ),

                            // LANDSLIDE CROSSES
                            ...landslidePoints.map(
                              (point) => Marker(
                                point: point,
                                width: 46,
                                height: 46,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // =======================================
                    // MAP LABEL
                    // =======================================
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Demo Route Analysis',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // =============================================
            // ROUTE LEGEND
            // =============================================
            const Text(
              'Route Guidelines',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            _buildGuideline(
              color: Colors.green,
              icon: Icons.check_circle,
              title: 'Green Route — Safer Route',
              description:
                  'The green route represents the recommended '
                  'demo route. It avoids the simulated '
                  'landslide locations.',
            ),

            _buildGuideline(
              color: Colors.red,
              icon: Icons.warning,
              title: 'Red Route — Dangerous Route',
              description:
                  'The red route represents an alternative '
                  'demo route that passes through areas '
                  'with simulated landslide hazards.',
            ),

            _buildGuideline(
              color: Colors.red,
              icon: Icons.close,
              title: 'Cross Symbol — Landslide Point',
              description:
                  'Each cross marks a simulated location '
                  'where a landslide may have occurred '
                  'or where the route is considered unsafe.',
            ),

            const SizedBox(height: 20),

            // =============================================
            // DEMO NOTICE
            // =============================================
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Colors.orange),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'Hackathon demo: the routes and landslide '
                      'points shown on this page are simulated '
                      'for demonstration purposes.',
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // GUIDELINE CARD
  // =========================================================

  Widget _buildGuideline({
    required Color color,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  style: const TextStyle(color: Color(0xFF64748B), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
