import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/emergency_service.dart';
import '../../data/services/rtdb_service.dart';

/// Displays live sensor data from both IoT devices in Firebase RTDB:
///   GPS device  → /devices/1CC3ABFA1E44/gps
///   IMU device  → /devices/200C86E04518
class SensorLivePanel extends StatefulWidget {
  const SensorLivePanel({super.key});

  @override
  State<SensorLivePanel> createState() => _SensorLivePanelState();
}

class _SensorLivePanelState extends State<SensorLivePanel> {
  final RtdbService _rtdb = RtdbService();
  double? _lastLat;
  double? _lastLng;
  bool _accidentReported = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Panel Header ───
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.sensors, color: Color(0xFF6366F1), size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Live IoT Sensor Data',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            _LiveBadge(),
          ],
        ),
        const SizedBox(height: 16),

        // ─── GPS Device: 1CC3ABFA1E44 ───
        StreamBuilder<Map<String, dynamic>?>(
          stream: _rtdb.watchGpsDevice(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return _ShimmerCard();
            }
            if (snap.hasError) {
              return _ErrorCard(message: snap.error.toString());
            }
            final data = snap.data;
            if (data == null) {
              return _OfflineCard(
                icon: Icons.satellite_alt_rounded,
                label: 'GPS Device Offline',
                deviceId: '1CC3ABFA1E44',
              );
            }
            final lat = data['latitude'] as double?;
            final lng = data['longitude'] as double?;
            final sats = data['satellites'] as int?;

            if (lat != null && lng != null) {
              _lastLat = lat;
              _lastLng = lng;
            }

            return Column(
              children: [
                if (lat != null && lng != null)
                  _SensorCard(
                    icon: Icons.satellite_alt_rounded,
                    iconColor: Colors.blue,
                    accentColor: Colors.blue,
                    title: 'GPS Location',
                    value: '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
                    subtitle: sats != null
                        ? 'Lat, Lng  •  🛰 $sats satellites'
                        : 'Latitude, Longitude',
                  ).animate().fadeIn(delay: 50.ms).slideX(begin: -0.08),
              ],
            );
          },
        ),

        // ─── IMU Device: 200C86E04518 ───
        StreamBuilder<Map<String, dynamic>?>(
          stream: _rtdb.watchImuDevice(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return _ShimmerCard();
            }
            if (snap.hasError) {
              return _ErrorCard(message: snap.error.toString());
            }
            final data = snap.data;
            if (data == null) {
              return _OfflineCard(
                icon: Icons.vibration_rounded,
                label: 'IMU Device Offline',
                deviceId: '200C86E04518',
              );
            }

            final accX = data['acc_x'] as double?;
            final accY = data['acc_y'] as double?;
            final accZ = data['acc_z'] as double?;
            final accident = data['accident'] == true;
            final speed = data['speed'] as double?;
            final impact = data['impact'] as double?;

            // Compute G-force magnitude
            double? gForce;
            if (accX != null && accY != null && accZ != null) {
              gForce = (accX * accX + accY * accY + accZ * accZ);
              // Normalize by gravity (9.81 m/s²) — values near 1.0 = normal
            }

            return Column(
              children: [
                // Accident Alert Banner
                if (accident) ...[
                  Builder(
                    builder: (ctx) {
                      if (!_accidentReported && _lastLat != null && _lastLng != null) {
                        _accidentReported = true;
                        final user = ctx.read<AuthService>().currentUser;
                        if (user != null) {
                          EmergencyService.triggerEmergency(
                            user,
                            _lastLat!,
                            _lastLng!,
                            type: 'CRASH/ACCIDENT',
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.red.shade400, width: 2),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_rounded, color: Colors.red, size: 28),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '🚨 ACCIDENT DETECTED!\nEmergency services notified.',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true))
                   .tint(color: Colors.red.withValues(alpha: 0.04), duration: 600.ms),
                ],

                // Acc X
                if (accX != null)
                  _SensorCard(
                    icon: Icons.swap_horiz_rounded,
                    iconColor: Colors.indigo,
                    accentColor: Colors.indigo,
                    title: 'Accelerometer X',
                    value: '${accX.toStringAsFixed(5)} m/s²',
                    subtitle: 'Lateral (side-to-side)',
                  ).animate().fadeIn(delay: 80.ms).slideX(begin: -0.08),

                // Acc Y
                if (accY != null)
                  _SensorCard(
                    icon: Icons.swap_vert_rounded,
                    iconColor: Colors.teal,
                    accentColor: Colors.teal,
                    title: 'Accelerometer Y',
                    value: '${accY.toStringAsFixed(5)} m/s²',
                    subtitle: 'Forward / Braking',
                  ).animate().fadeIn(delay: 110.ms).slideX(begin: -0.08),

                // Acc Z
                if (accZ != null)
                  _SensorCard(
                    icon: Icons.height_rounded,
                    iconColor: Colors.deepPurple,
                    accentColor: Colors.deepPurple,
                    title: 'Accelerometer Z',
                    value: '${accZ.toStringAsFixed(5)} m/s²',
                    subtitle: 'Vertical / Gravity',
                    showProgress: true,
                    progress: accZ.abs().clamp(0.0, 2.0) / 2.0,
                  ).animate().fadeIn(delay: 140.ms).slideX(begin: -0.08),

                // G-Force magnitude
                if (gForce != null)
                  _SensorCard(
                    icon: Icons.vibration_rounded,
                    iconColor: _gColor(gForce),
                    accentColor: _gColor(gForce),
                    title: 'G-Force (magnitude²)',
                    value: gForce.toStringAsFixed(5),
                    subtitle: _gLabel(gForce),
                    showProgress: true,
                    progress: (gForce / 4.0).clamp(0.0, 1.0),
                  ).animate().fadeIn(delay: 170.ms).slideX(begin: -0.08),

                // Speed (if present)
                if (speed != null)
                  _SensorCard(
                    icon: Icons.speed_rounded,
                    iconColor: Colors.orange,
                    accentColor: Colors.orange,
                    title: 'Vehicle Speed',
                    value: '${speed.toStringAsFixed(1)} km/h',
                    subtitle: speed < 1 ? 'Stationary' : speed < 40 ? 'Slow / City' : 'Highway Speed',
                    showProgress: true,
                    progress: (speed / 160).clamp(0.0, 1.0),
                  ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.08),

                // Accident status chip
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: accident ? Colors.red.shade50 : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: accident ? Colors.red.shade200 : Colors.green.shade200,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        accident ? Icons.car_crash_rounded : Icons.check_circle_rounded,
                        color: accident ? Colors.red : Colors.green,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        accident ? 'Accident Detected' : 'No Accident — Normal',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: accident ? Colors.red.shade700 : Colors.green.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Color _gColor(double v) {
    if (v < 1.2) return Colors.green;
    if (v < 2.5) return Colors.orange;
    return Colors.red;
  }

  String _gLabel(double v) {
    if (v < 1.2) return 'Normal — Stationary or Smooth Drive';
    if (v < 2.5) return '⚠️ Moderate Movement';
    return '🚨 High Impact Detected';
  }
}

// ─── Live Badge ────────────────────────────────────────────────────────
class _LiveBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7, height: 7,
            decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
          ).animate(onPlay: (c) => c.repeat()).fade(begin: 0.2, end: 1.0, duration: 900.ms),
          const SizedBox(width: 5),
          const Text('LIVE', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
        ],
      ),
    );
  }
}

// ─── Sensor Card ────────────────────────────────────────────────────────
class _SensorCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color accentColor;
  final String title;
  final String value;
  final String subtitle;
  final bool showProgress;
  final double progress;

  const _SensorCard({
    required this.icon,
    required this.iconColor,
    required this.accentColor,
    required this.title,
    required this.value,
    required this.subtitle,
    this.showProgress = false,
    this.progress = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(color: accentColor.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.4)),
                    const SizedBox(height: 2),
                    Text(value,
                        style: TextStyle(color: accentColor, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          if (showProgress) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: accentColor.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation(accentColor),
                minHeight: 5,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
        ],
      ),
    );
  }
}

// ─── Shimmer Loading Card ────────────────────────────────────────────────
class _ShimmerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms, color: Colors.grey.shade200);
  }
}

// ─── Offline Card ────────────────────────────────────────────────────────
class _OfflineCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String deviceId;

  const _OfflineCard({required this.icon, required this.label, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade300, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
              Text('ID: $deviceId', style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Error Card ──────────────────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text('RTDB error: $message', style: const TextStyle(color: Colors.red, fontSize: 12))),
        ],
      ),
    );
  }
}
