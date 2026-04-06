import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/models.dart';

/// Premium 3D-style device card with product visualization
class Premium3DDeviceCard extends StatefulWidget {
  final DeviceInfo device;
  final String sensorSummary;
  final VoidCallback? onTap;

  const Premium3DDeviceCard({
    super.key,
    required this.device,
    this.sensorSummary = '6 sensors',
    this.onTap,
  });

  @override
  State<Premium3DDeviceCard> createState() => _Premium3DDeviceCardState();
}

class _Premium3DDeviceCardState extends State<Premium3DDeviceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = widget.device.status == DeviceStatus.connected;
    final statusColor =
        isConnected ? SC.success : SC.warning;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              SC.surface,
              SC.surface.withOpacity(0.5),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: SC.border.withOpacity(0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: SC.indigo.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Background gradient accent
              Positioned(
                top: -100,
                right: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        SC.indigo.withOpacity(0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Main content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Device product view
                    _buildProductVisualization(),

                    const SizedBox(height: 24),

                    // Device name and status
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.device.name,
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: SC.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.sensorSummary,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: SC.textMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Status indicator
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: statusColor.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: statusColor,
                                  boxShadow: [
                                    if (isConnected)
                                      BoxShadow(
                                        color: statusColor.withOpacity(0.5),
                                        blurRadius: 4,
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isConnected ? 'Connected' : 'Disconnected',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Metrics row
                    Row(
                      children: [
                        _buildMetricBadge(
                          'Battery',
                          '${widget.device.batteryLevel}%',
                          _getBatteryColor(),
                        ),
                        const SizedBox(width: 12),
                        _buildMetricBadge(
                          'Signal',
                          '${(widget.device.signalQuality * 100).toStringAsFixed(0)}%',
                          SC.success,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Last sync
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 14,
                          color: SC.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Last sync: ${_formatTime(widget.device.lastSync)}',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: SC.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 3D-style product visualization
  Widget _buildProductVisualization() {
    final isHeadband = widget.device.name.contains('Headband');
    final isConnected = widget.device.status == DeviceStatus.connected;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glow effect (when connected)
          if (isConnected)
            ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.1)
                  .animate(_pulseController),
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: SC.success.withOpacity(0.3),
                    width: 2,
                  ),
                ),
              ),
            ),

          // Product icon visualization
          isHeadband
              ? Icon(
                  Icons.headset_mic_outlined,
                  size: 60,
                  color: SC.indigo,
                )
              : Icon(
                  Icons.watch_outlined,
                  size: 60,
                  color: SC.violet,
                ),
        ],
      ),
    );
  }


  Color _getBatteryColor() {
    if (widget.device.batteryLevel > 50) return SC.success;
    if (widget.device.batteryLevel > 20) return SC.warning;
    return SC.danger;
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inSeconds < 60) {
      return 'just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  Widget _buildMetricBadge(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: color.withOpacity(0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 10,
                color: SC.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3D-style headband painter
class HeadbandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SC.indigo
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;

    final borderPaint = Paint()
      ..color = SC.indigo.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width / 2, size.height / 2);

    // Headband main shape (rounded rectangle, tilted)
    final headbandPath = Path()
      ..moveTo(center.dx - 55, center.dy - 20)
      ..lineTo(center.dx + 55, center.dy - 25)
      ..quadraticBezierTo(
        center.dx + 60,
        center.dy,
        center.dx + 50,
        center.dy + 30,
      )
      ..lineTo(center.dx - 50, center.dy + 35)
      ..quadraticBezierTo(
        center.dx - 60,
        center.dy,
        center.dx - 55,
        center.dy - 20,
      );

    canvas.drawPath(headbandPath, paint);
    canvas.drawPath(headbandPath, borderPaint);

    // Sensor dots on headband
    final sensorDots = [
      Offset(center.dx - 30, center.dy - 15),
      Offset(center.dx + 30, center.dy - 18),
      Offset(center.dx - 20, center.dy + 25),
      Offset(center.dx + 20, center.dy + 28),
    ];

    final sensorPaint = Paint()
      ..color = SC.cyan
      ..style = PaintingStyle.fill;

    for (var dot in sensorDots) {
      canvas.drawCircle(dot, 4, sensorPaint);
    }

    // Center display area
    final displayPaint = Paint()
      ..color = SC.indigo.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: 30,
          height: 18,
        ),
        const Radius.circular(6),
      ),
      displayPaint,
    );
  }

  @override
  bool shouldRepaint(HeadbandPainter oldDelegate) => false;
}

/// 3D-style bracelet painter
class BraceletPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SC.violet
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = SC.violet.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    const radius = 45.0;

    // Bracelet circle
    canvas.drawCircle(center, radius, fillPaint);
    canvas.drawCircle(center, radius, paint);

    // Sensor indicators on the band
    final sensorPaint = Paint()
      ..color = SC.cyan
      ..style = PaintingStyle.fill;

    const sensorRadius = 3.5;
    final sensorPositions = [
      Offset(center.dx + radius * 0.8, center.dy),
      Offset(center.dx - radius * 0.8, center.dy),
      Offset(center.dx, center.dy + radius * 0.8),
      Offset(center.dx, center.dy - radius * 0.8),
    ];

    for (var pos in sensorPositions) {
      canvas.drawCircle(pos, sensorRadius, sensorPaint);
    }

    // Center display area
    final displayPaint = Paint()
      ..color = SC.violet.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: 24,
          height: 24,
        ),
        const Radius.circular(4),
      ),
      displayPaint,
    );

    // Center dot
    canvas.drawCircle(
      center,
      3,
      Paint()
        ..color = SC.cyan
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(BraceletPainter oldDelegate) => false;
}

/// Devices section container
class DevicesSectionContainer extends StatelessWidget {
  final List<DeviceInfo> devices;
  final EdgeInsetsGeometry padding;

  const DevicesSectionContainer({
    super.key,
    required this.devices,
    this.padding = const EdgeInsets.all(0),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Wearable Devices',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: SC.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.95,
            ),
            itemCount: devices.length,
            itemBuilder: (context, index) {
              final device = devices[index];
              final sensorCount =
                  device.name.contains('Headband') ? '6 sensors' : '4 sensors';

              return Premium3DDeviceCard(
                device: device,
                sensorSummary: sensorCount,
                onTap: () {
                  // TODO: Navigate to device details
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
