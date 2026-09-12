import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class RealMapScreen extends StatefulWidget {
  const RealMapScreen({super.key});

  @override
  State<RealMapScreen> createState() => _RealMapScreenState();
}

class _RealMapScreenState extends State<RealMapScreen> {
  final MapController _mapController = MapController();

  final TextEditingController _searchController = TextEditingController();

  final Geocoding _geocoding = Geocoding();
  // =====================================================
  // GET DANGER POINTS FOR CURRENT DEMO REGION
  // =====================================================

  List<DangerPoint> _getCurrentDangerPoints() {
    final demoLocation = _getCurrentDemoLocation();

    if (demoLocation == null) {
      return [];
    }

    return demoLocation.dangerPoints;
  }
  // =====================================================
  // DEFAULT MAP LOCATION
  // =====================================================

  LatLng _currentCenter = const LatLng(23.2599, 77.4126);

  String _currentLocationName = 'India';

  String _riskLevel = 'LOW RISK (DEMO)';

  Color _riskColor = Colors.green;

  bool _isSearching = false;

  // =====================================================
  // SAFE ZONE / ROUTE STATE
  // =====================================================

  bool _showSafeZone = false;

  bool _showSafestRoute = false;

  SafeZone? _activeSafeZone;

  // =====================================================
  // DEMO RISK LOCATIONS
  // =====================================================

  // =====================================================
  // DEMO RISK LOCATIONS
  // =====================================================

  final Map<String, RiskLocation> _demoLocations = {
    // ===================================================
    // AIZAWL
    // ===================================================
    'aizawl': RiskLocation(
      name: 'Aizawl',

      center: const LatLng(23.7271, 92.7176),

      riskLevel: 'HIGH RISK',

      riskColor: Colors.orange,

      safeZone: SafeZone(
        name: 'Aizawl Safe Zone',

        location: const LatLng(23.7800, 92.6500),
      ),

      dangerPoints: [
        DangerPoint(
          name: 'Slope Instability Zone A',

          location: const LatLng(23.7350, 92.7250),

          description: 'Demo high slope instability area.',
        ),

        DangerPoint(
          name: 'Landslide Risk Zone B',

          location: const LatLng(23.7150, 92.7300),

          description: 'Demo potential landslide location.',
        ),

        DangerPoint(
          name: 'Unstable Terrain Zone C',

          location: const LatLng(23.7450, 92.7000),

          description: 'Demo unstable terrain area.',
        ),

        DangerPoint(
          name: 'Road Risk Zone D',

          location: const LatLng(23.7200, 92.6950),

          description: 'Demo road section affected by terrain instability.',
        ),
      ],
    ),

    // ===================================================
    // GANGTOK
    // ===================================================
    'gangtok': RiskLocation(
      name: 'Gangtok',

      center: const LatLng(27.3389, 88.6065),

      riskLevel: 'CRITICAL RISK',

      riskColor: Colors.red,

      safeZone: SafeZone(
        name: 'Gangtok Safe Zone',

        location: const LatLng(27.4100, 88.5300),
      ),

      dangerPoints: [
        DangerPoint(
          name: 'Critical Landslide Zone A',

          location: const LatLng(27.3500, 88.6200),

          description: 'Demo critical landslide danger area.',
        ),

        DangerPoint(
          name: 'Severe Slope Failure Zone B',

          location: const LatLng(27.3250, 88.6250),

          description: 'Demo severe slope instability area.',
        ),

        DangerPoint(
          name: 'Mountain Road Danger Zone C',

          location: const LatLng(27.3650, 88.5900),

          description: 'Demo dangerous mountain road section.',
        ),

        DangerPoint(
          name: 'Critical Terrain Zone D',

          location: const LatLng(27.3200, 88.5800),

          description: 'Demo critical terrain instability.',
        ),
      ],
    ),

    // ===================================================
    // SHILLONG
    // ===================================================
    'shillong': RiskLocation(
      name: 'Shillong',

      center: const LatLng(25.5788, 91.8933),

      riskLevel: 'MODERATE RISK',

      riskColor: Colors.amber,

      safeZone: SafeZone(
        name: 'Shillong Safe Zone',

        location: const LatLng(25.6400, 91.8200),
      ),

      dangerPoints: [
        DangerPoint(
          name: 'Moderate Slope Risk Zone A',

          location: const LatLng(25.5900, 91.9050),

          description: 'Demo moderate slope instability.',
        ),

        DangerPoint(
          name: 'Potential Landslide Zone B',

          location: const LatLng(25.5650, 91.9100),

          description: 'Demo monitored landslide-prone area.',
        ),

        DangerPoint(
          name: 'Terrain Monitoring Zone C',

          location: const LatLng(25.6050, 91.8750),

          description: 'Demo terrain instability monitoring area.',
        ),

        DangerPoint(
          name: 'Roadside Risk Zone D',

          location: const LatLng(25.5700, 91.8600),

          description: 'Demo roadside terrain risk.',
        ),
      ],
    ),
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // =====================================================
  // CHECK IF CURRENT LOCATION IS A DEMO DANGER LOCATION
  // =====================================================

  RiskLocation? _getCurrentDemoLocation() {
    for (final location in _demoLocations.values) {
      final distance = const Distance().as(
        LengthUnit.Kilometer,
        _currentCenter,
        location.center,
      );

      // If current location is close enough to
      // one of the demo locations
      if (distance < 5) {
        return location;
      }
    }

    return null;
  }

  // =====================================================
  // GET CURRENT LOCATION
  // =====================================================

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;

    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      _showMessage('Please enable location services.');

      return;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      _showMessage('Location permission was denied.');

      return;
    }

    if (permission == LocationPermission.deniedForever) {
      _showMessage(
        'Location permission is permanently denied. '
        'Please enable it in phone settings.',
      );

      return;
    }

    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final LatLng userLocation = LatLng(position.latitude, position.longitude);

      String locationName = 'Your Current Location';

      try {
        final placemarks = await _geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          final parts = [
            place.locality,
            place.administrativeArea,
            place.country,
          ].where((value) => value != null && value.trim().isNotEmpty).toList();

          if (parts.isNotEmpty) {
            locationName = parts.join(', ');
          }
        }
      } catch (_) {
        // GPS still works if reverse geocoding fails.
      }

      setState(() {
        _currentCenter = userLocation;

        _currentLocationName = locationName;

        _riskLevel = 'LOW RISK (DEMO)';

        _riskColor = Colors.green;

        _showSafeZone = false;

        _showSafestRoute = false;

        _activeSafeZone = null;
      });

      _mapController.move(userLocation, 14);
    } catch (e) {
      _showMessage('Unable to get your current location.');
    }
  }

  // =====================================================
  // SEARCH LOCATION
  // =====================================================

  Future<void> _searchLocation() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) {
      _showMessage('Please enter a location to search.');

      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final locations = await _geocoding.locationFromAddress(query);

      if (locations.isEmpty) {
        _showMessage('Location not found.');

        return;
      }

      final result = locations.first;

      final LatLng searchedLocation = LatLng(result.latitude, result.longitude);

      final queryLower = query.toLowerCase();

      RiskLocation? demoLocation;

      for (final entry in _demoLocations.entries) {
        if (queryLower.contains(entry.key)) {
          demoLocation = entry.value;

          break;
        }
      }

      setState(() {
        _currentCenter = searchedLocation;

        _currentLocationName = query;

        _showSafeZone = false;

        _showSafestRoute = false;

        _activeSafeZone = null;

        if (demoLocation != null) {
          _riskLevel = demoLocation.riskLevel;

          _riskColor = demoLocation.riskColor;
        } else {
          _riskLevel = 'LOW RISK (DEMO)';

          _riskColor = Colors.green;
        }
      });

      _mapController.move(searchedLocation, 13);

      FocusScope.of(context).unfocus();
    } catch (e) {
      _showMessage('Location not found. Try a city, state, or country name.');
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  // =====================================================
  // SELECT DEMO LOCATION
  // =====================================================

  void _selectDemoLocation(RiskLocation location) {
    setState(() {
      _currentCenter = location.center;

      _currentLocationName = location.name;

      _riskLevel = location.riskLevel;

      _riskColor = location.riskColor;

      _searchController.text = location.name;

      _showSafeZone = false;

      _showSafestRoute = false;

      _activeSafeZone = null;
    });

    _mapController.move(location.center, 12);
  }

  // =====================================================
  // SHOW NEAREST SAFE ZONE
  // =====================================================

  void _showNearestSafeZone() {
    final demoLocation = _getCurrentDemoLocation();

    if (demoLocation == null) {
      _showMessage(
        'This location is currently marked as LOW RISK in the demo and is already considered a safe area.',
      );

      return;
    }

    setState(() {
      _activeSafeZone = demoLocation.safeZone;

      _showSafeZone = true;

      _showSafestRoute = false;
    });

    // Zoom out so both danger area
    // and safe zone are visible.
    _mapController.move(_currentCenter, 10.5);

    _showMessage('Nearest demo safe zone: ${demoLocation.safeZone.name}');
  }

  // =====================================================
  // SHOW SAFEST ROUTE
  // =====================================================

  void _showSafeRoute() {
    final demoLocation = _getCurrentDemoLocation();

    if (demoLocation == null) {
      _showMessage(
        'This searched location is already marked as LOW RISK in the demo.',
      );

      return;
    }

    setState(() {
      _activeSafeZone = demoLocation.safeZone;

      _showSafeZone = true;

      _showSafestRoute = true;
    });

    // Zoom out to show the route.
    _mapController.move(_currentCenter, 10.5);

    _showMessage(
      'Showing demo safest evacuation route to ${demoLocation.safeZone.name}.',
    );
  }

  // =====================================================
  // CREATE DEMO SAFE ROUTE
  //
  // These points are intentionally positioned
  // around the danger area for the hackathon demo.
  // =====================================================

  List<LatLng> _buildSafeRoute() {
    final demoLocation = _getCurrentDemoLocation();

    if (demoLocation == null || _activeSafeZone == null) {
      return [];
    }

    final start = demoLocation.center;

    final safe = _activeSafeZone!.location;

    // -------------------------------------------------
    // AIZAWL SAFE ROUTE
    // -------------------------------------------------

    if (demoLocation.name == 'Aizawl') {
      return [
        start,

        const LatLng(23.7500, 92.7000),

        const LatLng(23.7700, 92.6800),

        safe,
      ];
    }

    // -------------------------------------------------
    // GANGTOK SAFE ROUTE
    // -------------------------------------------------

    if (demoLocation.name == 'Gangtok') {
      return [
        start,

        const LatLng(27.3600, 88.5800),

        const LatLng(27.3900, 88.5500),

        safe,
      ];
    }

    // -------------------------------------------------
    // SHILLONG SAFE ROUTE
    // -------------------------------------------------

    if (demoLocation.name == 'Shillong') {
      return [
        start,

        const LatLng(25.6000, 91.8700),

        const LatLng(25.6200, 91.8400),

        safe,
      ];
    }

    return [start, safe];
  }

  // =====================================================
  // SHOW MESSAGE
  // =====================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final safeRoute = _showSafestRoute ? _buildSafeRoute() : <LatLng>[];
    final dangerPoints = _getCurrentDangerPoints();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-Time Landslide Risk Map'),

        backgroundColor: const Color(0xFF2563EB),

        foregroundColor: Colors.white,
      ),

      body: Stack(
        children: [
          // ===============================================
          // REAL MAP
          // ===============================================
          FlutterMap(
            mapController: _mapController,

            options: MapOptions(initialCenter: _currentCenter, initialZoom: 6),

            children: [
              // =============================================
              // OPENSTREETMAP
              // =============================================
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                userAgentPackageName: 'com.example.hackathon_app',
              ),

              // =============================================
              // DANGER RISK REGION
              // =============================================
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _currentCenter,

                    radius: 25000,

                    useRadiusInMeter: true,

                    color: _riskColor.withOpacity(0.28),

                    borderColor: _riskColor,

                    borderStrokeWidth: 3,
                  ),
                ],
              ),

              // =============================================
              // SAFE ZONE REGION
              // =============================================
              if (_showSafeZone && _activeSafeZone != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _activeSafeZone!.location,

                      radius: 12000,

                      useRadiusInMeter: true,

                      color: Colors.green.withOpacity(0.25),

                      borderColor: Colors.green,

                      borderStrokeWidth: 3,
                    ),
                  ],
                ),

              // =============================================
              // SAFEST ROUTE
              // =============================================
              if (_showSafestRoute && safeRoute.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: safeRoute,

                      strokeWidth: 7,

                      color: Colors.green,
                    ),
                  ],
                ),

              // =============================================
              // LOCATION MARKERS
              // =============================================
              // =============================================
              // LOCATION + DANGER + SAFE ZONE MARKERS
              // =============================================
              MarkerLayer(
                markers: [
                  // =========================================
                  // MAIN SELECTED LOCATION
                  // =========================================
                  Marker(
                    point: _currentCenter,

                    width: 65,

                    height: 65,

                    child: Icon(Icons.location_on, color: _riskColor, size: 52),
                  ),

                  // =========================================
                  // DEMO DANGER POINTS
                  // =========================================
                  ...dangerPoints.map((dangerPoint) {
                    return Marker(
                      point: dangerPoint.location,

                      width: 55,

                      height: 55,

                      child: GestureDetector(
                        onTap: () {
                          _showMessage(
                            '${dangerPoint.name}: '
                            '${dangerPoint.description}',
                          );
                        },

                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,

                            shape: BoxShape.circle,

                            border: Border.all(color: Colors.white, width: 3),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),

                                blurRadius: 6,

                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),

                          child: const Icon(
                            Icons.warning_amber_rounded,

                            color: Colors.white,

                            size: 32,
                          ),
                        ),
                      ),
                    );
                  }),

                  // =========================================
                  // SAFE ZONE
                  // =========================================
                  if (_showSafeZone && _activeSafeZone != null)
                    Marker(
                      point: _activeSafeZone!.location,

                      width: 120,

                      height: 80,

                      child: Column(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          const Icon(
                            Icons.shield,

                            color: Colors.green,

                            size: 42,
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(6),
                            ),

                            child: const Text(
                              'SAFE ZONE',

                              style: TextStyle(
                                color: Colors.green,

                                fontSize: 10,

                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              // ===============================================
              // SEARCH BAR
              // ===============================================
              Positioned(
                top: 15,
                left: 15,
                right: 15,

                child: Card(
                  elevation: 7,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),

                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),

                          child: Icon(Icons.search, color: Color(0xFF2563EB)),
                        ),

                        Expanded(
                          child: TextField(
                            controller: _searchController,

                            textInputAction: TextInputAction.search,

                            onSubmitted: (_) {
                              _searchLocation();
                            },

                            decoration: const InputDecoration(
                              hintText: 'Search city or location...',

                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        if (_isSearching)
                          const Padding(
                            padding: EdgeInsets.all(10),

                            child: SizedBox(
                              width: 22,

                              height: 22,

                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        else
                          IconButton(
                            tooltip: 'Search Location',

                            icon: const Icon(
                              Icons.arrow_forward,

                              color: Color(0xFF2563EB),
                            ),

                            onPressed: _searchLocation,
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // ===============================================
              // LOCATION INFORMATION
              // ===============================================
              Positioned(
                top: 85,
                left: 15,
                right: 15,

                child: Card(
                  elevation: 5,

                  child: Padding(
                    padding: const EdgeInsets.all(14),

                    child: Row(
                      children: [
                        Icon(Icons.location_on, color: _riskColor),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                _currentLocationName,

                                style: const TextStyle(
                                  fontSize: 16,

                                  fontWeight: FontWeight.bold,
                                ),

                                maxLines: 1,

                                overflow: TextOverflow.ellipsis,
                              ),

                              const SizedBox(height: 5),

                              Text(
                                _riskLevel,

                                style: TextStyle(
                                  color: _riskColor,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ===============================================
              // MY CURRENT LOCATION
              // ===============================================
              Positioned(
                right: 16,
                bottom: 270,

                child: FloatingActionButton(
                  heroTag: 'current_location',

                  onPressed: _getCurrentLocation,

                  backgroundColor: Colors.white,

                  child: const Icon(
                    Icons.my_location,

                    color: Color(0xFF2563EB),
                  ),
                ),
              ),

              // ===============================================
              // SAFE ZONE BUTTON
              // ===============================================
              Positioned(
                right: 16,
                bottom: 200,

                child: FloatingActionButton(
                  heroTag: 'safe_zone',

                  onPressed: _showNearestSafeZone,

                  backgroundColor: Colors.green,

                  child: const Icon(Icons.shield, color: Colors.white),
                ),
              ),

              // ===============================================
              // SAFEST ROUTE BUTTON
              // ===============================================
              Positioned(
                right: 16,
                bottom: 130,

                child: FloatingActionButton(
                  heroTag: 'safe_route',

                  onPressed: _showSafeRoute,

                  backgroundColor: Colors.green.shade700,

                  child: const Icon(Icons.route, color: Colors.white),
                ),
              ),

              // ===============================================
              // BOTTOM CONTROL PANEL
              // ===============================================
              Positioned(
                left: 15,
                right: 15,
                bottom: 20,

                child: Card(
                  elevation: 7,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(12),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Text(
                          'Risk & Safety Tools',

                          style: TextStyle(
                            fontWeight: FontWeight.bold,

                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // ---------------------------------------
                        // SAFETY ACTION BUTTONS
                        // ---------------------------------------
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _showNearestSafeZone,

                                icon: const Icon(Icons.shield),

                                label: const Text('Safe Zone'),

                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,

                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _showSafeRoute,

                                icon: const Icon(Icons.route),

                                label: const Text('Safest Route'),

                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,

                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // ---------------------------------------
                        // DEMO LOCATIONS
                        // ---------------------------------------
                        const Text(
                          'Demo Risk Locations',

                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 8,

                          runSpacing: 8,

                          children: _demoLocations.values.map((location) {
                            return ElevatedButton(
                              onPressed: () {
                                _selectDemoLocation(location);
                              },

                              style: ElevatedButton.styleFrom(
                                backgroundColor: location.riskColor,

                                foregroundColor: Colors.white,
                              ),

                              child: Text(location.name),
                            );
                          }).toList(),
                        ),

                        // ---------------------------------------
                        // SAFE ZONE INFORMATION
                        // ---------------------------------------
                        if (_showSafeZone && _activeSafeZone != null) ...[
                          const SizedBox(height: 10),

                          Container(
                            width: double.infinity,

                            padding: const EdgeInsets.all(10),

                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.10),

                              borderRadius: BorderRadius.circular(1),

                              border: Border.all(
                                color: Colors.green.withOpacity(0.1),
                              ),
                            ),

                            child: Row(
                              children: [
                                const Icon(Icons.shield, color: Colors.green),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: Text(
                                    'Nearest safe zone: ${_activeSafeZone!.name}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // ---------------------------------------
                        // ROUTE INFORMATION
                        // ---------------------------------------
                        if (_showSafestRoute) ...[
                          const SizedBox(height: 8),

                          const Text(
                            '🟢 Green line shows the safest route from the risk zone to the nearest safe zone.',

                            style: TextStyle(
                              fontSize: 12,

                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================
// RISK LOCATION MODEL
// =====================================================

// =====================================================
// RISK LOCATION MODEL
// =====================================================

class RiskLocation {
  final String name;

  final LatLng center;

  final String riskLevel;

  final Color riskColor;

  final SafeZone safeZone;

  final List<DangerPoint> dangerPoints;

  RiskLocation({
    required this.name,
    required this.center,
    required this.riskLevel,
    required this.riskColor,
    required this.safeZone,
    required this.dangerPoints,
  });
}

// =====================================================
// SAFE ZONE MODEL
// =====================================================

class SafeZone {
  final String name;

  final LatLng location;

  SafeZone({required this.name, required this.location});
}
// =====================================================
// DEMO DANGER POINT MODEL
// =====================================================

class DangerPoint {
  final String name;

  final LatLng location;

  final String description;

  DangerPoint({
    required this.name,
    required this.location,
    required this.description,
  });
}
