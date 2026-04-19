import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

// Actual RTDB structure (from Firebase Console screenshot):
//
// devices/
//   1CC3ABFA1E44/
//     gps/
//       latitude: 8.54201
//       longitude: 77.09975
//       satellites: 5
//   200C86E04518/
//     acc_x: -0.15381
//     acc_y: -0.07568
//     acc_z: 0.99951
//     accident: false
//     (speed, impact may also be here)

class DeviceSensorData {
  // GPS device fields
  final double? latitude;
  final double? longitude;
  final int? satellites;

  // IMU/Accelerometer device fields
  final double? accX;
  final double? accY;
  final double? accZ;
  final bool accident;

  // Computed
  double get gForce {
    if (accX == null || accY == null || accZ == null) return 0;
    return _magnitude(accX!, accY!, accZ!);
  }

  bool get hasGps => latitude != null && longitude != null;
  bool get hasImu => accX != null || accY != null || accZ != null;

  DeviceSensorData({
    this.latitude,
    this.longitude,
    this.satellites,
    this.accX,
    this.accY,
    this.accZ,
    this.accident = false,
  });

  static double _magnitude(double x, double y, double z) {
    return (x * x + y * y + z * z);
  }

  static double? _d(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return null;
  }
}

class RtdbService {
  static final FirebaseDatabase _db = FirebaseDatabase.instanceFor(
    app: FirebaseDatabase.instance.app,
    databaseURL: 'https://resq-on-default-rtdb.firebaseio.com',
  );

  // Device IDs from the Firebase Console
  static const String _gpsDeviceId = '1CC3ABFA1E44';
  static const String _imuDeviceId = '200C86E04518';

  /// Streams GPS data from /devices/1CC3ABFA1E44/gps
  Stream<Map<String, dynamic>?> watchGpsDevice() {
    return _db.ref('devices/$_gpsDeviceId/gps').onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return null;
      final map = event.snapshot.value as Map;
      debugPrint('[RTDB-GPS] $map');
      return {
        'latitude': DeviceSensorData._d(map['latitude']),
        'longitude': DeviceSensorData._d(map['longitude']),
        'satellites': (map['satellites'] as num?)?.toInt(),
      };
    }).handleError((e) => debugPrint('[RTDB-GPS Error] $e'));
  }

  /// Streams IMU/Accelerometer data from /devices/200C86E04518
  Stream<Map<String, dynamic>?> watchImuDevice() {
    return _db.ref('devices/$_imuDeviceId').onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return null;
      final map = event.snapshot.value as Map;
      debugPrint('[RTDB-IMU] $map');
      return {
        'acc_x': DeviceSensorData._d(map['acc_x']),
        'acc_y': DeviceSensorData._d(map['acc_y']),
        'acc_z': DeviceSensorData._d(map['acc_z']),
        'accident': map['accident'] == true,
        'speed': DeviceSensorData._d(map['speed']),
        'impact': DeviceSensorData._d(map['impact']),
      };
    }).handleError((e) => debugPrint('[RTDB-IMU Error] $e'));
  }

  /// Streams ALL devices under /devices node
  Stream<Map<dynamic, dynamic>?> watchAllDevices() {
    return _db.ref('devices').onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return null;
      debugPrint('[RTDB-ALL] ${event.snapshot.value}');
      return event.snapshot.value as Map;
    }).handleError((e) => debugPrint('[RTDB-ALL Error] $e'));
  }
}
