import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import 'auth_service.dart';

class EmergencyService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FlutterLocalNotificationsPlugin _localNotifs = FlutterLocalNotificationsPlugin();
  static StreamSubscription? _emergencySubscription;
  static bool _initialized = false;

  static Future<void> initialize(BuildContext context) async {
    if (_initialized) return;
    
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _localNotifs.initialize(settings: initSettings);
    _initialized = true;
    _listenForEmergencies(context);
  }

  static Future<void> triggerEmergency(UserModel user, double lat, double lng, {String type = 'SOS'}) async {
    await _firestore.collection('emergencies').add({
      'userId': user.uid,
      'userName': user.name,
      'type': type,
      'latitude': lat,
      'longitude': lng,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'active',
      'contact': user.emergencyContact ?? '',
    });
  }

  static void _listenForEmergencies(BuildContext context) {
    // Only listen for new active emergencies
    final query = _firestore.collection('emergencies')
        .where('status', isEqualTo: 'active')
        .orderBy('timestamp', descending: true)
        .limit(10);

    _emergencySubscription = query.snapshots().listen((snapshot) async {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data == null) continue;

          // Check if within 2 minutes so we don't trigger old ones on start
          final Timestamp? ts = data['timestamp'];
          if (ts != null) {
            final diff = DateTime.now().difference(ts.toDate());
            if (diff.inSeconds > 120) continue; 
          }

          final role = context.read<AuthService>().currentUser?.role;
          // Only police/ambulance get push notifications
          if (role == UserRole.police || role == UserRole.ambulance) {
            final eLat = data['latitude'] as double?;
            final eLng = data['longitude'] as double?;
            if (eLat == null || eLng == null) continue;

            try {
              final myPos = await Geolocator.getCurrentPosition(
                  desiredAccuracy: LocationAccuracy.medium);
              final distance = Geolocator.distanceBetween(
                  myPos.latitude, myPos.longitude, eLat, eLng);

              if (distance <= 10000) { // 10km
                _showNotification(
                  title: '🚨 ${data['type']} DETECTED!',
                  body: '${data['userName']} needs help! ${(distance/1000).toStringAsFixed(1)}km away.',
                );
              }
            } catch (e) {
              debugPrint('Error getting location for emergency check: $e');
            }
          }
        }
      }
    });
  }

  static Future<void> _showNotification({required String title, required String body}) async {
    const androidDetails = AndroidNotificationDetails(
      'emergency_channel',
      'Emergency Alerts',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Colors.red,
      playSound: true,
      enableVibration: true,
    );
    const details = NotificationDetails(android: androidDetails);
    await _localNotifs.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  static void dispose() {
    _emergencySubscription?.cancel();
    _initialized = false;
  }
}
