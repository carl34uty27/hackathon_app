import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static Future<void> updateCurrentUserLocation() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    // Check whether location service is enabled.
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return;
    }

    // Check permission.
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    // Get current location.
    final Position position = await Geolocator.getCurrentPosition();

    // Calculate demo risk.
    final String riskLevel = calculateDemoRisk(
      position.latitude,
      position.longitude,
    );

    // Save to Firestore.
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'email': user.email,
      'lastLatitude': position.latitude,
      'lastLongitude': position.longitude,
      'riskLevel': riskLevel,
      'locationUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ============================================
  // DEMO LANDSLIDE RISK CALCULATION
  // ============================================

  static String calculateDemoRisk(double latitude, double longitude) {
    // DEMO REGION 1
    final double distance1 = Geolocator.distanceBetween(
      latitude,
      longitude,
      30.7333,
      79.0667,
    );

    if (distance1 < 10000) {
      return 'CRITICAL';
    }

    // DEMO REGION 2
    final double distance2 = Geolocator.distanceBetween(
      latitude,
      longitude,
      32.2432,
      77.1892,
    );

    if (distance2 < 15000) {
      return 'HIGH';
    }

    // DEMO REGION 3
    final double distance3 = Geolocator.distanceBetween(
      latitude,
      longitude,
      30.3165,
      78.0322,
    );

    if (distance3 < 12000) {
      return 'MODERATE';
    }

    return 'LOW';
  }
}
