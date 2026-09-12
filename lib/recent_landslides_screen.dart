import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RecentLandslidesScreen extends StatefulWidget {
  const RecentLandslidesScreen({super.key});

  @override
  State<RecentLandslidesScreen> createState() => _RecentLandslidesScreenState();
}

class _RecentLandslidesScreenState extends State<RecentLandslidesScreen> {
  final MapController _mapController = MapController();

  String _selectedLocation = 'Aizawl';

  // =========================================================
  // DEMO LANDSLIDE DATA
  //
  // These are sample events for the hackathon prototype.
  // Replace them later with verified/API data.
  // =========================================================

  final Map<String, LandslideLocation> _locations = {
    'Aizawl': LandslideLocation(
      name: 'Aizawl',
      center: const LatLng(23.7271, 92.7176),
      events: [
        LandslideEvent(
          title: 'Hillside Landslide Reported',
          position: const LatLng(23.7300, 92.7135),
          date: 'Demo Event',
          time: '09:30 AM',
          description:
              'A simulated landslide event has been marked in the '
              'surrounding hillside area for the hackathon demonstration.',
        ),
        LandslideEvent(
          title: 'Road Blockage Due to Debris',
          position: const LatLng(23.7225, 92.7230),
          date: 'Demo Event',
          time: '02:15 PM',
          description:
              'A demo incident showing debris affecting a nearby road '
              'and causing temporary movement disruption.',
        ),
        LandslideEvent(
          title: 'Slope Movement Detected',
          position: const LatLng(23.7350, 92.7080),
          date: 'Demo Event',
          time: '06:40 PM',
          description:
              'A simulated slope movement location marked for '
              'visualisation on the landslide monitoring map.',
        ),
      ],
    ),

    'Gangtok': LandslideLocation(
      name: 'Gangtok',
      center: const LatLng(27.3389, 88.6065),
      events: [
        LandslideEvent(
          title: 'Landslide Near Mountain Road',
          position: const LatLng(27.3450, 88.6000),
          date: 'Demo Event',
          time: '08:45 AM',
          description:
              'A simulated landslide location affecting a mountain '
              'road section near the city.',
        ),
        LandslideEvent(
          title: 'Heavy Debris on Road',
          position: const LatLng(27.3320, 88.6150),
          date: 'Demo Event',
          time: '12:20 PM',
          description:
              'A demo event representing debris accumulation '
              'following slope movement.',
        ),
        LandslideEvent(
          title: 'High-Risk Slope Incident',
          position: const LatLng(27.3500, 88.6100),
          date: 'Demo Event',
          time: '05:10 PM',
          description:
              'A simulated high-risk slope incident used to '
              'demonstrate multiple events on the map.',
        ),
      ],
    ),

    'Shillong': LandslideLocation(
      name: 'Shillong',
      center: const LatLng(25.5788, 91.8933),
      events: [
        LandslideEvent(
          title: 'Localised Landslide Incident',
          position: const LatLng(25.5850, 91.8870),
          date: 'Demo Event',
          time: '10:10 AM',
          description:
              'A sample localised landslide event marked for '
              'the prototype monitoring system.',
        ),
        LandslideEvent(
          title: 'Debris Reported Near Road',
          position: const LatLng(25.5730, 91.9020),
          date: 'Demo Event',
          time: '03:35 PM',
          description:
              'A simulated debris incident showing how multiple '
              'reports can be displayed on the same map.',
        ),
      ],
    ),
  };

  // =========================================================
  // CHANGE LOCATION
  // =========================================================

  void _changeLocation(String? locationName) {
    if (locationName == null) return;

    final location = _locations[locationName];

    if (location == null) return;

    setState(() {
      _selectedLocation = locationName;
    });

    _mapController.move(location.center, 13);
  }

  // =========================================================
  // MOVE MAP TO EVENT
  // =========================================================

  void _focusEvent(LandslideEvent event) {
    _mapController.move(event.position, 15);
  }

  @override
  Widget build(BuildContext context) {
    final selectedData = _locations[_selectedLocation]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recent Landslides'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          // =================================================
          // LOCATION SELECTOR
          // =================================================
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_city, color: Color(0xFF2563EB)),

                  const SizedBox(width: 12),

                  const Text(
                    'Location:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedLocation,

                        isExpanded: true,

                        items: _locations.keys
                            .map(
                              (location) => DropdownMenuItem(
                                value: location,
                                child: Text(location),
                              ),
                            )
                            .toList(),

                        onChanged: _changeLocation,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // =================================================
          // MAP TITLE
          // =================================================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.map, color: Color(0xFF2563EB)),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    'Marked Landslide Events in $_selectedLocation',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // =================================================
          // REAL MAP
          // =================================================
          SizedBox(
            height: 330,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,

                      options: MapOptions(
                        initialCenter: selectedData.center,

                        initialZoom: 13,
                      ),

                      children: [
                        // =====================================
                        // OPENSTREETMAP
                        // =====================================
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                          userAgentPackageName: 'com.example.hackathon_app',
                        ),

                        // =====================================
                        // CITY MARKER
                        // =====================================
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: selectedData.center,

                              width: 50,
                              height: 50,

                              child: const Icon(
                                Icons.location_on,
                                color: Color(0xFF2563EB),
                                size: 42,
                              ),
                            ),

                            // =================================
                            // LANDSLIDE CROSS MARKERS
                            // =================================
                            ...selectedData.events.map(
                              (event) => Marker(
                                point: event.position,

                                width: 48,
                                height: 48,

                                child: GestureDetector(
                                  onTap: () {
                                    _showEventDialog(event);
                                  },

                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),

                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // =========================================
                    // MAP LEGEND
                    // =========================================
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 5),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.close, color: Colors.red, size: 20),

                            SizedBox(width: 6),

                            Text(
                              'Landslide Event',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // =================================================
          // NEWS / EVENTS HEADER
          // =================================================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.newspaper, color: Color(0xFF2563EB)),

                const SizedBox(width: 8),

                Text(
                  'Recent Landslide Reports',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Spacer(),

                Text(
                  '${selectedData.events.length} events',
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // =================================================
          // EVENT NEWS LIST
          // =================================================
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),

              itemCount: selectedData.events.length,

              itemBuilder: (context, index) {
                final event = selectedData.events[index];

                return GestureDetector(
                  onTap: () {
                    _focusEvent(event);
                  },

                  child: Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 12),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(14),

                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // CROSS ICON
                          Container(
                            width: 45,
                            height: 45,

                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),

                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // EVENT INFORMATION
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  event.title,

                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today,
                                      size: 14,
                                      color: Color(0xFF64748B),
                                    ),

                                    const SizedBox(width: 5),

                                    Text(
                                      event.date,
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 12,
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    const Icon(
                                      Icons.access_time,
                                      size: 14,
                                      color: Color(0xFF64748B),
                                    ),

                                    const SizedBox(width: 5),

                                    Text(
                                      event.time,
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  event.description,
                                  style: const TextStyle(
                                    color: Color(0xFF475569),
                                    height: 1.4,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                const Text(
                                  'Tap to locate on map',
                                  style: TextStyle(
                                    color: Color(0xFF2563EB),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EVENT POPUP
  // =========================================================

  void _showEventDialog(LandslideEvent event) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.warning, color: Colors.red),

              const SizedBox(width: 8),

              Expanded(child: Text(event.title)),
            ],
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                '${event.date} • ${event.time}',
                style: const TextStyle(color: Color(0xFF64748B)),
              ),

              const SizedBox(height: 14),

              Text(event.description),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

// ===========================================================
// LOCATION MODEL
// ===========================================================

class LandslideLocation {
  final String name;
  final LatLng center;
  final List<LandslideEvent> events;

  LandslideLocation({
    required this.name,
    required this.center,
    required this.events,
  });
}

// ===========================================================
// LANDSLIDE EVENT MODEL
// ===========================================================

class LandslideEvent {
  final String title;
  final LatLng position;
  final String date;
  final String time;
  final String description;

  LandslideEvent({
    required this.title,
    required this.position,
    required this.date,
    required this.time,
    required this.description,
  });
}
