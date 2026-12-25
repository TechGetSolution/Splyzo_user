import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Location ki haalat. App kabhi band nahi hoti: permission na mile to
/// demo location (Lal Bazar) par chalti rehti hai.
enum LocationStatus {
  unknown, // abhi check nahi hua
  fetching, // location aa rahi hai
  granted, // current location mil gayi
  denied, // user ne mana kiya, dobara maang sakte hain
  deniedForever, // settings se on karna padega
  serviceOff, // phone ki location (GPS) band hai
  unavailable, // is device/platform par location nahi mil sakti
}

class UserLocation {
  final double latitude;
  final double longitude;
  final String label;
  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
  });
}

/// Do jagah ke beech ki seedhi doori km mein (haversine formula).
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const double earthKm = 6371.0;
  final double dLat = _rad(lat2 - lat1);
  final double dLng = _rad(lng2 - lng1);
  final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _rad(double deg) => deg * math.pi / 180.0;

/// Demo suppliers ke liye user ke aas-paas ke relative offsets
/// (dLat, dLng degrees mein). Backend band ho tab bhi har supplier ki
/// asli distance user ki location se calculate hoti hai.
const List<List<double>> demoSupplierOffsets = <List<double>>[
  <double>[0.008, 0.006], // ~1.1 km
  <double>[-0.014, 0.010], // ~1.9 km
  <double>[0.025, -0.018], // ~3.4 km
  <double>[-0.030, -0.020], // ~3.9 km
  <double>[0.004, -0.005], // ~0.7 km
  <double>[-0.010, -0.012], // ~1.7 km
  <double>[0.018, 0.014], // ~2.5 km
  <double>[-0.040, 0.028], // ~5.3 km
];

class LocationResult {
  final LocationStatus status;
  final UserLocation? location;
  const LocationResult(this.status, [this.location]);
}

/// Phone ki current location laane wala service.
/// Native code: Android MainActivity (LocationManager + Geocoder),
/// iOS AppDelegate (CoreLocation + CLGeocoder). Koi extra plugin nahi,
/// isliye APK build bina network download ke ho jata hai.
class LocationService {
  static const MethodChannel _channel =
      MethodChannel('com.splyzo.customer/location');

  LocationStatus _statusFrom(String? s) {
    switch (s) {
      case 'granted':
        return LocationStatus.granted;
      case 'denied':
        return LocationStatus.denied;
      case 'deniedForever':
        return LocationStatus.deniedForever;
      case 'serviceOff':
        return LocationStatus.serviceOff;
      default:
        return LocationStatus.unavailable;
    }
  }

  /// Permission pehle se mili hai ya nahi, bina maange check karo.
  /// Home page khulte hi ye chalta hai: granted ho to seedha location,
  /// denied ho to pehle apni samjhane wali sheet dikhti hai.
  Future<LocationStatus> checkPermission() async {
    try {
      final String? s =
          await _channel.invokeMethod<String>('checkPermission');
      return _statusFrom(s);
    } catch (_) {
      return LocationStatus.unavailable;
    }
  }

  /// OS permission maango aur current location fetch karo.
  Future<LocationResult> requestAndFetch() => _fetch('requestAndFetch');

  /// Permission mili hui ho to current location + area ka naam lao.
  Future<LocationResult> fetchCurrent() => _fetch('fetchCurrent');

  Future<LocationResult> _fetch(String method) async {
    try {
      final Map<dynamic, dynamic>? r =
          await _channel.invokeMapMethod<dynamic, dynamic>(method);
      if (r == null) return const LocationResult(LocationStatus.unavailable);
      final LocationStatus status = _statusFrom(r['status'] as String?);
      if (status != LocationStatus.granted) return LocationResult(status);
      final double lat = (r['latitude'] as num).toDouble();
      final double lng = (r['longitude'] as num).toDouble();
      final String label = (r['label'] as String?)?.trim() ?? '';
      return LocationResult(
        LocationStatus.granted,
        UserLocation(
          latitude: lat,
          longitude: lng,
          label: label.isNotEmpty
              ? label
              : 'Current Location (${lat.toStringAsFixed(3)}, ${lng.toStringAsFixed(3)})',
        ),
      );
    } catch (_) {
      return const LocationResult(LocationStatus.unavailable);
    }
  }

  Future<void> openAppSettings() async {
    try {
      await _channel.invokeMethod<void>('openAppSettings');
    } catch (_) {}
  }

  Future<void> openLocationSettings() async {
    try {
      await _channel.invokeMethod<void>('openLocationSettings');
    } catch (_) {}
  }
}
