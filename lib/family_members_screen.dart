import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class FamilyMembersScreen extends StatefulWidget {
  const FamilyMembersScreen({super.key});

  @override
  State<FamilyMembersScreen> createState() => _FamilyMembersScreenState();
}

class _FamilyMembersScreenState extends State<FamilyMembersScreen> {
  final TextEditingController _emailController = TextEditingController();

  bool _isSearching = false;

  // ==========================================================
  // DEMO AIZAWL MEMBER
  // ==========================================================

  static const String _demoMemberEmail = 'demo.aizawl@landslide.test';

  // Aizawl, Mizoram
  static const double _demoAizawlLatitude = 23.7271;
  static const double _demoAizawlLongitude = 92.7176;

  static const String _demoRiskLevel = 'CRITICAL';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // ==========================================================
  // SEARCH USER BY EMAIL AND ADD TO FAMILY
  // ==========================================================

  Future<void> _addFamilyMember() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      _showMessage('Please login first.', isError: true);
      return;
    }

    final email = _emailController.text.trim().toLowerCase();

    if (email.isEmpty) {
      _showMessage('Please enter an email address.', isError: true);
      return;
    }

    if (email == currentUser.email?.toLowerCase()) {
      _showMessage(
        'You cannot add yourself as a family member.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        _showMessage(
          'No registered user found with this email.',
          isError: true,
        );
        return;
      }

      final memberDocument = userQuery.docs.first;

      final memberUid = memberDocument.id;

      final memberData = memberDocument.data();

      final existingMember = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('familyMembers')
          .doc(memberUid)
          .get();

      if (existingMember.exists) {
        _showMessage(
          'This member is already in your family list.',
          isError: true,
        );
        return;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('familyMembers')
          .doc(memberUid)
          .set({
            'memberUid': memberUid,
            'email': memberData['email'] ?? email,
            'addedAt': FieldValue.serverTimestamp(),
          });

      _emailController.clear();

      _showMessage('Family member added successfully.');
    } catch (e) {
      _showMessage(
        'Something went wrong while adding the member.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  // ==========================================================
  // REMOVE FAMILY MEMBER
  // ==========================================================

  Future<void> _removeFamilyMember(String memberUid, String email) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .collection('familyMembers')
        .doc(memberUid)
        .delete();

    if (!mounted) return;

    _showMessage('$email removed from your family list.');
  }

  // ==========================================================
  // MESSAGE
  // ==========================================================

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // ==========================================================
  // RISK COLOR
  // ==========================================================

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toUpperCase()) {
      case 'CRITICAL':
        return Colors.red.shade900;

      case 'HIGH':
        return Colors.red;

      case 'MODERATE':
        return Colors.orange;

      case 'LOW':
      default:
        return Colors.green;
    }
  }

  // ==========================================================
  // RISK ICON
  // ==========================================================

  IconData _getRiskIcon(String riskLevel) {
    switch (riskLevel.toUpperCase()) {
      case 'CRITICAL':
        return Icons.crisis_alert;

      case 'HIGH':
        return Icons.warning_amber_rounded;

      case 'MODERATE':
        return Icons.warning_amber_outlined;

      case 'LOW':
      default:
        return Icons.check_circle_outline;
    }
  }

  // ==========================================================
  // VIEW MEMBER LOCATION
  // ==========================================================

  void _viewLocation({
    required String email,
    required double latitude,
    required double longitude,
    required String riskLevel,
    bool isDemo = false,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FamilyMemberMapScreen(
          email: email,
          latitude: latitude,
          longitude: longitude,
          riskLevel: riskLevel,
          isDemo: isDemo,
        ),
      ),
    );
  }

  // ==========================================================
  // SHOW TAKE ACTION
  // ==========================================================

  void _showTakeAction({
    required String email,
    required double latitude,
    required double longitude,
    required String riskLevel,
  }) {
    final authority = _getNearestAuthority(latitude, longitude);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Wrap(
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    const CircleAvatar(
                      radius: 25,
                      backgroundColor: Color(0xFFFFE4E6),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.red,
                        size: 30,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Take Action',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            'Risk level: $riskLevel',
                            style: TextStyle(
                              color: _getRiskColor(riskLevel),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Family Member',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),

                const SizedBox(height: 4),

                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 24),

                const Divider(),

                const SizedBox(height: 12),

                const Text(
                  'Nearest Emergency Authority',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 18),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE0ECFF),
                    child: Icon(
                      Icons.account_balance,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  title: Text(
                    authority['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(authority['address']),
                ),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.phone, color: Colors.green),
                  title: Text(
                    authority['phone'],
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Demo emergency contact'),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);

                      _viewLocation(
                        email: email,
                        latitude: latitude,
                        longitude: longitude,
                        riskLevel: riskLevel,
                        isDemo: true,
                      );
                    },
                    icon: const Icon(Icons.map),
                    label: const Text('VIEW MEMBER LOCATION'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // FIND NEAREST DEMO AUTHORITY
  // ==========================================================

  Map<String, dynamic> _getNearestAuthority(double latitude, double longitude) {
    final authorities = [
      {
        'name': 'District Emergency Response Centre',
        'latitude': 27.3389,
        'longitude': 88.6065,
        'phone': '+91 98765 43210',
        'address': 'District Emergency Response Centre, Gangtok',
      },
      {
        'name': 'State Disaster Management Authority',
        'latitude': 23.7271,
        'longitude': 92.7176,
        'phone': '+91 98765 43211',
        'address': 'State Disaster Management Office, Aizawl',
      },
      {
        'name': 'District Emergency Operations Centre',
        'latitude': 25.5788,
        'longitude': 91.8933,
        'phone': '+91 98765 43212',
        'address': 'District Emergency Operations Centre, Shillong',
      },
    ];

    Map<String, dynamic>? nearestAuthority;

    double shortestDistance = double.infinity;

    for (final authority in authorities) {
      final distance = Geolocator.distanceBetween(
        latitude,
        longitude,
        authority['latitude'] as double,
        authority['longitude'] as double,
      );

      if (distance < shortestDistance) {
        shortestDistance = distance;
        nearestAuthority = authority;
      }
    }

    return nearestAuthority!;
  }

  // ==========================================================
  // DEMO AIZAWL MEMBER CARD
  // ==========================================================

  Widget _buildDemoAizawlCard() {
    final riskColor = _getRiskColor(_demoRiskLevel);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.red.shade50,
                  child: Icon(Icons.person, color: riskColor),
                ),

                const SizedBox(width: 12),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _demoMemberEmail,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 3),

                      Text(
                        'Demo member • Aizawl',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0ECFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'DEMO',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: riskColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: riskColor.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.crisis_alert, color: riskColor),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CURRENT STATUS',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          '$_demoRiskLevel RISK',
                          style: TextStyle(
                            color: riskColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            const Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF64748B),
                  size: 19,
                ),

                SizedBox(width: 6),

                Text(
                  'Demo location: Aizawl, Mizoram',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ],
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  _viewLocation(
                    email: _demoMemberEmail,
                    latitude: _demoAizawlLatitude,
                    longitude: _demoAizawlLongitude,
                    riskLevel: _demoRiskLevel,
                    isDemo: true,
                  );
                },
                icon: const Icon(Icons.map_outlined),
                label: const Text('VIEW LOCATION'),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showTakeAction(
                    email: _demoMemberEmail,
                    latitude: _demoAizawlLatitude,
                    longitude: _demoAizawlLongitude,
                    riskLevel: _demoRiskLevel,
                  );
                },
                icon: const Icon(Icons.warning_amber_rounded),
                label: const Text('TAKE ACTION'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: riskColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // REAL MEMBER CARD
  // ==========================================================

  Widget _buildMemberCard({required String memberUid, required String email}) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(memberUid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (!snapshot.data!.exists) {
          return const SizedBox.shrink();
        }

        final data = snapshot.data!.data()!;

        final String riskLevel = (data['riskLevel'] ?? 'LOW').toString();

        final double? latitude = (data['lastLatitude'] as num?)?.toDouble();

        final double? longitude = (data['lastLongitude'] as num?)?.toDouble();

        final bool hasLocation = latitude != null && longitude != null;

        final bool isDanger = riskLevel.toUpperCase() != 'LOW';

        final Color riskColor = _getRiskColor(riskLevel);

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFFE0ECFF),
                      child: Icon(Icons.person, color: Color(0xFF2563EB)),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        email,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        _removeFamilyMember(memberUid, email);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: riskColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(_getRiskIcon(riskLevel), color: riskColor),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CURRENT STATUS',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              '$riskLevel RISK',
                              style: TextStyle(
                                color: riskColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF64748B),
                      size: 19,
                    ),

                    const SizedBox(width: 6),

                    Expanded(
                      child: Text(
                        hasLocation
                            ? 'Last location available'
                            : 'Location not available yet',
                        style: const TextStyle(color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),

                if (hasLocation) ...[
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _viewLocation(
                          email: email,
                          latitude: latitude,
                          longitude: longitude,
                          riskLevel: riskLevel,
                        );
                      },
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('VIEW LOCATION'),
                    ),
                  ),
                ],

                if (hasLocation && isDanger) ...[
                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _showTakeAction(
                          email: email,
                          latitude: latitude,
                          longitude: longitude,
                          riskLevel: riskLevel,
                        );
                      },
                      icon: const Icon(Icons.warning_amber_rounded),
                      label: const Text('TAKE ACTION'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: riskColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),

      appBar: AppBar(
        title: const Text('Family Members'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),

      body: currentUser == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'Please login to manage your family members.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Column(
              children: [
                // ==========================================
                // ADD MEMBER SECTION
                // ==========================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add Family Member',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Search a registered user using their email address.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),

                      const SizedBox(height: 18),

                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'Enter member email address',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _isSearching ? null : _addFamilyMember,
                          icon: _isSearching
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.person_add_alt_1),
                          label: Text(
                            _isSearching ? 'SEARCHING...' : 'ADD MEMBER',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ==========================================
                // MEMBERS LIST
                // ==========================================
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(currentUser.uid)
                        .collection('familyMembers')
                        .orderBy('addedAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Unable to load family members.'),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final members = snapshot.data!.docs;

                      return ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          const Text(
                            'MY FAMILY MEMBERS',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // ==================================
                          // ALWAYS SHOW AIZAWL DEMO MEMBER
                          // ==================================
                          _buildDemoAizawlCard(),

                          // ==================================
                          // REAL MEMBERS
                          // ==================================
                          ...members.map((member) {
                            final data = member.data();

                            final memberUid =
                                data['memberUid']?.toString() ?? member.id;

                            final email =
                                data['email']?.toString() ?? 'Unknown user';

                            return _buildMemberCard(
                              memberUid: memberUid,
                              email: email,
                            );
                          }),

                          if (members.isEmpty) ...[
                            const SizedBox(height: 10),

                            const Text(
                              'Add a registered user above to include additional family members.',
                              style: TextStyle(color: Color(0xFF64748B)),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

// ============================================================
// FAMILY MEMBER MAP SCREEN
// ============================================================

class FamilyMemberMapScreen extends StatelessWidget {
  final String email;
  final double latitude;
  final double longitude;
  final String riskLevel;
  final bool isDemo;

  const FamilyMemberMapScreen({
    super.key,
    required this.email,
    required this.latitude,
    required this.longitude,
    required this.riskLevel,
    this.isDemo = false,
  });

  Color _getRiskColor() {
    switch (riskLevel.toUpperCase()) {
      case 'CRITICAL':
        return Colors.red.shade900;

      case 'HIGH':
        return Colors.red;

      case 'MODERATE':
        return Colors.orange;

      case 'LOW':
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final memberLocation = LatLng(latitude, longitude);

    final riskColor = _getRiskColor();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Location'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),

      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(initialCenter: memberLocation, initialZoom: 13),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.hackathon_app',
              ),

              // ============================================
              // DANGER REGION
              // ============================================
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: memberLocation,
                    radius: 1500,
                    useRadiusInMeter: true,
                    color: riskColor.withValues(alpha: 0.18),
                    borderColor: riskColor,
                    borderStrokeWidth: 3,
                  ),
                ],
              ),

              // ============================================
              // MEMBER LOCATION
              // ============================================
              MarkerLayer(
                markers: [
                  Marker(
                    point: memberLocation,
                    width: 65,
                    height: 65,
                    child: Icon(Icons.location_on, color: riskColor, size: 55),
                  ),
                ],
              ),
            ],
          ),

          // ================================================
          // DEMO LABEL
          // ================================================
          if (isDemo)
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'DEMO DANGER LOCATION • AIZAWL',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ),

          // ================================================
          // BOTTOM INFORMATION CARD
          // ================================================
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Icon(Icons.circle, size: 12, color: riskColor),

                        const SizedBox(width: 6),

                        Text(
                          '$riskLevel RISK',
                          style: TextStyle(
                            color: riskColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      isDemo
                          ? 'Demo location in Aizawl danger region'
                          : 'Last saved location',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
