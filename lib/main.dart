import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'real_map_screen.dart';
import 'recent_landslides_screen.dart';
import 'safe_travel_screen.dart';
import 'ai_predictor_screen.dart';
import 'login_screen.dart';
import 'family_members_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const LandslideMonitoringApp());
}

class LandslideMonitoringApp extends StatelessWidget {
  const LandslideMonitoringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Landslide Risk Monitoring System',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
      ),
      home: const DashboardScreen(),
    );
  }
}

// =====================================================
// LOCATION MODEL
// =====================================================

class LocationData {
  final String id;
  final String name;

  final double rainfall;
  final double soilMoisture;
  final double slope;
  final double history;

  final String emergency;
  final String disaster;
  final String local;

  final Alignment markerAlignment;

  final List<Color> mapColors;

  const LocationData({
    required this.id,
    required this.name,
    required this.rainfall,
    required this.soilMoisture,
    required this.slope,
    required this.history,
    required this.emergency,
    required this.disaster,
    required this.local,
    required this.markerAlignment,
    required this.mapColors,
  });
}

// =====================================================
// PRECAUTION MODEL
// =====================================================

class Precaution {
  final String title;
  final String text;

  const Precaution({required this.title, required this.text});
}

// =====================================================
// DASHBOARD SCREEN
// =====================================================

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ===================================================
  // LOCATION DATA
  // Converted from your JavaScript locationData object
  // ===================================================
  Future<void> _refreshDashboard() async {
    // Reload the current Firebase user information.
    await FirebaseAuth.instance.currentUser?.reload();

    // Rebuild the dashboard.
    if (mounted) {
      setState(() {});
    }

    // Small delay so the refresh animation is visible.
    await Future.delayed(const Duration(milliseconds: 500));
  }

  final Map<String, LocationData> locations = {
    'aizawl': const LocationData(
      id: 'aizawl',
      name: 'Aizawl, Mizoram',
      rainfall: 145,
      soilMoisture: 78,
      slope: 85,
      history: 80,
      emergency: 'XXXXX 12345',
      disaster: 'XXXXX 67890',
      local: 'XXXXX 54321',
      markerAlignment: Alignment(0.0, -0.15),
      mapColors: [Color(0xFFDCEFE3), Color(0xFFB8D8C0)],
    ),

    'gangtok': const LocationData(
      id: 'gangtok',
      name: 'Gangtok, Sikkim',
      rainfall: 110,
      soilMoisture: 70,
      slope: 90,
      history: 60,
      emergency: 'XXXXX 22345',
      disaster: 'XXXXX 77890',
      local: 'XXXXX 64321',
      markerAlignment: Alignment(0.25, -0.35),
      mapColors: [Color(0xFFD9E7F5), Color(0xFF9FC1DC)],
    ),

    'shillong': const LocationData(
      id: 'shillong',
      name: 'Shillong, Meghalaya',
      rainfall: 80,
      soilMoisture: 55,
      slope: 65,
      history: 30,
      emergency: 'XXXXX 32345',
      disaster: 'XXXXX 87890',
      local: 'XXXXX 74321',
      markerAlignment: Alignment(-0.25, 0.15),
      mapColors: [Color(0xFFE4EFD7), Color(0xFFB7D39B)],
    ),
  };

  String selectedLocation = 'aizawl';

  // Input controllers

  late TextEditingController rainfallController;
  late TextEditingController soilController;
  late TextEditingController slopeController;

  String selectedHistory = '80';

  // Result variables

  double riskScore = 0;
  String riskLevel = 'Waiting for Analysis';

  String explanation = 'Enter environmental data and click "Analyze Risk".';

  List<Precaution> precautions = [];

  @override
  void initState() {
    super.initState();

    final data = locations[selectedLocation]!;

    rainfallController = TextEditingController(text: data.rainfall.toString());

    soilController = TextEditingController(text: data.soilMoisture.toString());

    slopeController = TextEditingController(text: data.slope.toString());

    selectedHistory = data.history.toInt().toString();

    // Same as your JavaScript initial loading
    _analyzeRisk();
  }

  @override
  void dispose() {
    rainfallController.dispose();
    soilController.dispose();
    slopeController.dispose();

    super.dispose();
  }

  // ===================================================
  // LOAD LOCATION DATA
  // Same purpose as loadLocationData() in JavaScript
  // ===================================================

  void _loadLocationData(String locationId) {
    final data = locations[locationId]!;

    setState(() {
      selectedLocation = locationId;

      rainfallController.text = data.rainfall.toString();

      soilController.text = data.soilMoisture.toString();

      slopeController.text = data.slope.toString();

      selectedHistory = data.history.toInt().toString();
    });

    _analyzeRisk();
  }

  // ===================================================
  // CALCULATE RISK
  // Same formula as JavaScript
  // ===================================================

  double _calculateRisk() {
    final rainfall = double.tryParse(rainfallController.text) ?? 0;

    final soilMoisture = double.tryParse(soilController.text) ?? 0;

    final slope = double.tryParse(slopeController.text) ?? 0;

    final history = double.tryParse(selectedHistory) ?? 0;

    // Normalize rainfall

    double rainfallScore = rainfall / 2;

    // Maximum rainfall score = 100

    if (rainfallScore > 100) {
      rainfallScore = 100;
    }

    // Weighted risk calculation

    final score =
        (rainfallScore * 0.35) +
        (soilMoisture * 0.30) +
        (slope * 0.20) +
        (history * 0.15);

    return score;
  }

  // ===================================================
  // GET RISK LEVEL
  // ===================================================

  String _getRiskLevel(double score) {
    if (score < 30) {
      return 'LOW RISK 🟢';
    } else if (score < 50) {
      return 'MODERATE RISK 🟡';
    } else if (score < 75) {
      return 'HIGH RISK 🟠';
    } else {
      return 'CRITICAL RISK 🔴';
    }
  }

  Color _getRiskColor(double score) {
    if (score < 30) {
      return const Color(0xFF16A34A);
    } else if (score < 50) {
      return const Color(0xFFCA8A04);
    } else if (score < 75) {
      return const Color(0xFFEA580C);
    } else {
      return const Color(0xFFDC2626);
    }
  }

  // ===================================================
  // GENERATE EXPLANATION
  // ===================================================

  String _generateExplanation(
    double rainfall,
    double soilMoisture,
    double slope,
    double score,
  ) {
    String explanation = '';

    // Rainfall explanation

    if (rainfall > 120) {
      explanation +=
          'High rainfall is significantly increasing ground saturation. ';
    } else if (rainfall > 70) {
      explanation += 'Moderate rainfall is contributing to soil saturation. ';
    } else {
      explanation += 'Rainfall levels are currently relatively low. ';
    }

    // Soil moisture explanation

    if (soilMoisture > 70) {
      explanation += 'Soil moisture is high, reducing terrain stability. ';
    } else if (soilMoisture > 50) {
      explanation += 'Soil moisture is moderately elevated. ';
    } else {
      explanation += 'Soil moisture remains within a relatively stable range. ';
    }

    // Slope explanation

    if (slope > 75) {
      explanation +=
          'Steep terrain further increases landslide susceptibility. ';
    } else {
      explanation += 'Terrain conditions are comparatively less severe. ';
    }

    explanation +=
        'The combined multi-source risk assessment generated a risk score of ${score.toStringAsFixed(1)}%.';

    return explanation;
  }

  // ===================================================
  // UPDATE PRECAUTIONS
  // ===================================================

  List<Precaution> _getPrecautions(double score) {
    if (score < 30) {
      return const [
        Precaution(
          title: 'Stay Aware',
          text: 'Monitor weather conditions and local environmental changes.',
        ),
        Precaution(
          title: 'Check Alerts',
          text:
              'Stay updated with official weather and disaster notifications.',
        ),
        Precaution(
          title: 'Report Changes',
          text:
              'Report unusual cracks or terrain movement to local authorities.',
        ),
      ];
    }

    if (score < 50) {
      return const [
        Precaution(
          title: 'Avoid Unnecessary Travel',
          text:
              'Avoid travelling through steep or vulnerable terrain unless necessary.',
        ),
        Precaution(
          title: 'Monitor Rainfall',
          text:
              'Pay close attention to continuous rainfall and weather warnings.',
        ),
        Precaution(
          title: 'Prepare Emergency Essentials',
          text:
              'Keep important documents, water, and essential supplies accessible.',
        ),
      ];
    }

    if (score < 75) {
      return const [
        Precaution(
          title: 'Limit Travel',
          text:
              'Avoid travelling through landslide-prone roads and steep terrain.',
        ),
        Precaution(
          title: 'Stay Alert',
          text: 'Closely monitor official alerts and evacuation instructions.',
        ),
        Precaution(
          title: 'Prepare for Evacuation',
          text:
              'Be prepared to move to a safer location if authorities issue warnings.',
        ),
      ];
    }

    return const [
      Precaution(
        title: 'Avoid Hazard Zones',
        text:
            'Do not enter or travel through identified high-risk landslide areas.',
      ),
      Precaution(
        title: 'Follow Official Instructions',
        text: 'Follow emergency alerts and instructions issued by authorities.',
      ),
      Precaution(
        title: 'Move to Safety',
        text:
            'If authorities recommend evacuation, move to the designated safe area.',
      ),
    ];
  }

  // ===================================================
  // MAIN ANALYZE FUNCTION
  // ===================================================

  void _analyzeRisk() {
    final rainfall = double.tryParse(rainfallController.text) ?? 0;

    final soilMoisture = double.tryParse(soilController.text) ?? 0;

    final slope = double.tryParse(slopeController.text) ?? 0;

    final score = _calculateRisk();

    setState(() {
      riskScore = score;

      riskLevel = _getRiskLevel(score);

      explanation = _generateExplanation(rainfall, soilMoisture, slope, score);

      precautions = _getPrecautions(score);
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedData = locations[selectedLocation]!;

    final riskColor = _getRiskColor(riskScore);

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              // ============================================
              // DRAWER HEADER
              // ============================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(color: Color(0xFF2563EB)),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.public, color: Colors.white, size: 42),

                    SizedBox(height: 12),

                    Text(
                      'Landslide Risk Monitoring',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Hackathon Project',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),

              // ============================================
              // DASHBOARD
              // ============================================
              ListTile(
                leading: const Icon(Icons.dashboard, color: Color(0xFF2563EB)),

                title: const Text(
                  'Dashboard',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                onTap: () {
                  Navigator.pop(context);
                },
              ),

              const Divider(),

              // ============================================
              // REAL RISK MAP
              // ============================================
              ListTile(
                leading: const Icon(Icons.map, color: Color(0xFF2563EB)),

                title: const Text('Real Risk Map'),

                subtitle: const Text('Search and view risk locations'),

                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RealMapScreen(),
                    ),
                  );
                },
              ),

              // ============================================
              // RECENT LANDSLIDES
              // ============================================
              ListTile(
                leading: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red,
                ),

                title: const Text('Recent Landslides'),

                subtitle: const Text('View marked landslide events'),

                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RecentLandslidesScreen(),
                    ),
                  );
                },
              ),

              // ============================================
              // FAMILY MEMBERS
              // ============================================
              ListTile(
                leading: const Icon(Icons.groups, color: Color(0xFF2563EB)),

                title: const Text(
                  'Family Members',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                subtitle: const Text('Monitor connected family members'),

                onTap: () {
                  Navigator.pop(context);

                  if (FirebaseAuth.instance.currentUser == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please login first to use Family Members.',
                        ),
                      ),
                    );

                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FamilyMembersScreen(),
                    ),
                  );
                },
              ),
              const Divider(),
              StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),

                builder: (context, snapshot) {
                  final user = snapshot.data;

                  // ==========================================
                  // USER NOT LOGGED IN
                  // ==========================================

                  if (user == null) {
                    return ListTile(
                      leading: const Icon(
                        Icons.login,
                        color: Color(0xFF2563EB),
                      ),

                      title: const Text(
                        'Login',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),

                      subtitle: const Text('Login to your account'),

                      onTap: () async {
                        Navigator.pop(context);

                        await Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                    );
                  }

                  // ==========================================
                  // USER LOGGED IN
                  // ==========================================

                  return Column(
                    children: [
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFE0ECFF),

                          child: Icon(Icons.person, color: Color(0xFF2563EB)),
                        ),

                        title: const Text(
                          'Logged In',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),

                        subtitle: Text(
                          user.email ?? 'User',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),

                        title: const Text(
                          'Logout',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        onTap: () async {
                          await FirebaseAuth.instance.signOut();

                          if (context.mounted) {
                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Logged out successfully.'),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  );
                },
              ),
              // ============================================
              // SAFE TRAVEL
              // ============================================
              ListTile(
                leading: const Icon(Icons.route, color: Colors.green),

                title: const Text('Safe Travel'),

                subtitle: const Text('Find safer routes between locations'),

                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SafeTravelScreen(),
                    ),
                  );
                },
              ),
              // ============================================
              // AI LANDSLIDE PREDICTOR
              // ============================================
              ListTile(
                leading: const Icon(Icons.smart_toy, color: Color(0xFF7C3AED)),

                title: const Text('AI Predictor'),

                subtitle: const Text('Predict landslide risk using input data'),

                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AIPredictorScreen(),
                    ),
                  );
                },
              ),

              const Divider(),

              // ============================================
              // FUTURE PAGES SECTION
              // ============================================
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 10, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'MORE FEATURES',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),

              // Future pages will go here
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDashboard,

        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),

          child: Column(
            children: [
              // =====================================
              // HEADER
              // =====================================
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 4,
                ),
                child: Row(
                  children: [
                    // ============================================
                    // HAMBURGER MENU
                    // ============================================
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(
                          Icons.menu,
                          size: 30,
                          color: Color(0xFF1E293B),
                        ),

                        tooltip: 'Open Navigation',

                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                      ),
                    ),

                    const SizedBox(width: 8),

                    // ============================================
                    // APP ICON
                    // ============================================
                    const Icon(
                      Icons.public,
                      size: 34,
                      color: Color(0xFF2563EB),
                    ),

                    const SizedBox(width: 12),

                    // ============================================
                    // TITLE
                    // ============================================
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Landslide Risk Monitoring System',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 4),

                          Text(
                            'AI-Powered Multi-Source Risk Assessment Platform',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // =====================================
              // LIVE RISK MAP
              // =====================================
              DashboardCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Live Risk Map',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(height: 5),

                              Text(
                                'Demo visualization of monitored landslide risk zones',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: riskColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            riskLevel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    DemoRiskMap(location: selectedData),

                    const SizedBox(height: 16),

                    Wrap(
                      spacing: 16,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: const [
                        MapLegend(color: Color(0xFF16A34A), label: 'Low Risk'),
                        MapLegend(
                          color: Color(0xFFCA8A04),
                          label: 'Moderate Risk',
                        ),
                        MapLegend(color: Color(0xFFEA580C), label: 'High Risk'),
                        MapLegend(
                          color: Color(0xFFDC2626),
                          label: 'Critical Risk',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // =====================================
              // LOCATION
              // =====================================
              DashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Monitoring Location',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    DropdownButtonFormField<String>(
                      value: selectedLocation,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.location_on),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: locations.values.map((location) {
                        return DropdownMenuItem(
                          value: location.id,
                          child: Text(location.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          _loadLocationData(value);
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // =====================================
              // ENVIRONMENTAL DATA
              // =====================================
              DashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Environmental Data',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 600;

                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: isWide
                                  ? (constraints.maxWidth - 16) / 2
                                  : constraints.maxWidth,
                              child: InputField(
                                icon: Icons.water_drop,
                                label: 'Rainfall (mm)',
                                controller: rainfallController,
                              ),
                            ),

                            SizedBox(
                              width: isWide
                                  ? (constraints.maxWidth - 16) / 2
                                  : constraints.maxWidth,
                              child: InputField(
                                icon: Icons.water,
                                label: 'Soil Moisture (%)',
                                controller: soilController,
                              ),
                            ),

                            SizedBox(
                              width: isWide
                                  ? (constraints.maxWidth - 16) / 2
                                  : constraints.maxWidth,
                              child: InputField(
                                icon: Icons.terrain,
                                label: 'Slope / Terrain (%)',
                                controller: slopeController,
                              ),
                            ),

                            SizedBox(
                              width: isWide
                                  ? (constraints.maxWidth - 16) / 2
                                  : constraints.maxWidth,
                              child: DropdownButtonFormField<String>(
                                value: selectedHistory,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.history),
                                  labelText: 'Historical Landslide Risk',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: '30',
                                    child: Text('Low'),
                                  ),
                                  DropdownMenuItem(
                                    value: '60',
                                    child: Text('Moderate'),
                                  ),
                                  DropdownMenuItem(
                                    value: '80',
                                    child: Text('High'),
                                  ),
                                  DropdownMenuItem(
                                    value: '100',
                                    child: Text('Critical'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      selectedHistory = value;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _analyzeRisk,
                        icon: const Icon(Icons.analytics),
                        label: const Text('Analyze Risk'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // =====================================
              // RISK RESULT
              // =====================================
              DashboardCard(
                child: Column(
                  children: [
                    const Text(
                      'Risk Assessment Result',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 25),

                    Text(
                      '${riskScore.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 55,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      riskLevel,
                      style: TextStyle(
                        color: riskColor,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 25),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Risk Explanation',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            explanation,
                            style: const TextStyle(
                              height: 1.5,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // =====================================
              // SYSTEM WORKFLOW
              // =====================================
              DashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'System Workflow',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: const [
                        WorkflowBox(text: 'Data Input'),

                        WorkflowArrow(),

                        WorkflowBox(text: 'AI Risk Engine'),

                        WorkflowArrow(),

                        WorkflowBox(text: 'Risk Score'),

                        WorkflowArrow(),

                        WorkflowBox(text: 'Alert Dashboard'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // =====================================
              // PRECAUTIONS
              // =====================================
              DashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🛡️ Precautions & Prevention',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Recommended actions based on the current landslide risk assessment.',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: riskColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        riskLevel,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    ...precautions.map((precaution) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              left: BorderSide(color: riskColor, width: 5),
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                precaution.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),

                              const SizedBox(height: 7),

                              Text(
                                precaution.text,
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // =====================================
              // EMERGENCY HELP
              // =====================================
              DashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '☎️ Emergency Help & Support',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Demo emergency contact information for the selected monitoring location.',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'Selected Area: ${selectedData.name}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 20),

                    HelpCard(
                      icon: Icons.warning_amber,
                      title: 'Emergency Control Room',
                      number: selectedData.emergency,
                    ),

                    const SizedBox(height: 12),

                    HelpCard(
                      icon: Icons.medical_services,
                      title: 'Disaster Response Team',
                      number: selectedData.disaster,
                    ),

                    const SizedBox(height: 12),

                    HelpCard(
                      icon: Icons.local_hospital,
                      title: 'Local Emergency Support',
                      number: selectedData.local,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// DASHBOARD CARD
// =====================================================

class DashboardCard extends StatelessWidget {
  final Widget child;

  const DashboardCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// =====================================================
// INPUT FIELD
// =====================================================

class InputField extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController controller;

  const InputField({
    super.key,
    required this.icon,
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// =====================================================
// DEMO RISK MAP
// =====================================================

class DemoRiskMap extends StatelessWidget {
  final LocationData location;

  const DemoRiskMap({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 430,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: location.mapColors,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          children: [
            // Terrain shapes
            Positioned(
              top: 40,
              left: -50,
              child: TerrainShape(width: 250, height: 170, rotation: -0.3),
            ),

            Positioned(
              bottom: 40,
              right: -40,
              child: TerrainShape(width: 260, height: 180, rotation: 0.4),
            ),

            Positioned(
              top: 150,
              left: 120,
              child: TerrainShape(width: 220, height: 150, rotation: 0.1),
            ),

            // LOW RISK
            const Positioned(
              top: 60,
              right: 30,
              child: RiskZone(label: 'LOW', color: Color(0xFF16A34A)),
            ),

            // MODERATE RISK
            const Positioned(
              top: 190,
              left: 30,
              child: RiskZone(label: 'MODERATE', color: Color(0xFFCA8A04)),
            ),

            // HIGH RISK
            const Positioned(
              bottom: 70,
              left: 110,
              child: RiskZone(label: 'HIGH', color: Color(0xFFEA580C)),
            ),

            // CRITICAL RISK
            const Positioned(
              bottom: 35,
              right: 35,
              child: RiskZone(label: 'CRITICAL', color: Color(0xFFDC2626)),
            ),

            // LOCATION MARKER
            Align(
              alignment: location.markerAlignment,
              child: const Icon(
                Icons.location_on,
                color: Color(0xFF2563EB),
                size: 50,
                shadows: [Shadow(blurRadius: 8, color: Colors.black38)],
              ),
            ),

            // LOCATION NAME
            Positioned(
              bottom: 15,
              left: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  location.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// TERRAIN SHAPE
// =====================================================

class TerrainShape extends StatelessWidget {
  final double width;
  final double height;
  final double rotation;

  const TerrainShape({
    super.key,
    required this.width,
    required this.height,
    required this.rotation,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.18),
          borderRadius: BorderRadius.circular(80),
        ),
      ),
    );
  }
}

// =====================================================
// RISK ZONE
// =====================================================

class RiskZone extends StatelessWidget {
  final String label;
  final Color color;

  const RiskZone({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 10)],
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

// =====================================================
// MAP LEGEND
// =====================================================

class MapLegend extends StatelessWidget {
  final Color color;
  final String label;

  const MapLegend({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 6),

        Text(label),
      ],
    );
  }
}

// =====================================================
// WORKFLOW BOX
// =====================================================

class WorkflowBox extends StatelessWidget {
  final String text;

  const WorkflowBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFE0ECFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

class WorkflowArrow extends StatelessWidget {
  const WorkflowArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.arrow_forward, size: 28);
  }
}

// =====================================================
// EMERGENCY HELP CARD
// =====================================================

class HelpCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String number;

  const HelpCard({
    super.key,
    required this.icon,
    required this.title,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFE0ECFF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF2563EB)),
          ),

          const SizedBox(width: 15),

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

                Text(number, style: const TextStyle(color: Color(0xFF475569))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
