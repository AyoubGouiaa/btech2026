import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/models.dart';
import '../core/painters.dart';

// Real logo asset path
const _kLogoAsset = 'assets/icons/sense_logo.png';

// Wearable product image paths (use real images when available, falls back to premium placeholder)
const _kHeadbandAsset = 'assets/images/headband_3d.png';
const _kBraceletAsset = 'assets/images/bracelet_3d.png';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = SBreak.isWeb(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          _buildHeader(isWeb),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isWeb ? 24 : 16),
              child: isWeb ? _buildWebLayout() : _buildMobileLayout(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isWeb) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 28 : 20,
        vertical: 16,
      ),
      decoration: const BoxDecoration(
        color: SC.surface,
        border: Border(bottom: BorderSide(color: SC.border)),
      ),
      child: Row(
        children: [
          // Real SENSE logo in header
          Image.asset(_kLogoAsset, width: 32, height: 32, fit: BoxFit.contain),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SENSE Wearables',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: SC.textPrimary,
                ),
              ),
              Text(
                'Neural + Biosignal device suite',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: SC.textMuted,
                ),
              ),
            ],
          ),
          const Spacer(),
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) => Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color:
                    SC.success.withOpacity(0.06 + _pulse.value * 0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: SC.success
                      .withOpacity(0.2 + _pulse.value * 0.1),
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
                      color: SC.success
                          .withOpacity(0.7 + _pulse.value * 0.3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'All Systems Online',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: SC.success,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebLayout() {
    final devices = MockDB.devices;
    final headband = devices.firstWhere(
      (d) => d.name.contains('Headband'),
      orElse: () => devices.first,
    );
    final bracelet = devices.firstWhere(
      (d) => !d.name.contains('Headband'),
      orElse: () => devices.last,
    );

    return Column(
      children: [
        // Hero wearables showcase — side by side
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _WearableHeroCard(
                device: headband,
                imagePath: _kHeadbandAsset,
                deviceType: WearableType.headband,
                pulseCtrl: _pulseCtrl,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _WearableHeroCard(
                device: bracelet,
                imagePath: _kBraceletAsset,
                deviceType: WearableType.bracelet,
                pulseCtrl: _pulseCtrl,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // System telemetry panels
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: _buildSystemHealth()),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _buildCalibrationPanel()),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _buildSignalQualityPanel()),
          ],
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    final devices = MockDB.devices;
    final headband = devices.firstWhere(
      (d) => d.name.contains('Headband'),
      orElse: () => devices.first,
    );
    final bracelet = devices.firstWhere(
      (d) => !d.name.contains('Headband'),
      orElse: () => devices.last,
    );

    return Column(
      children: [
        _WearableHeroCard(
          device: headband,
          imagePath: _kHeadbandAsset,
          deviceType: WearableType.headband,
          pulseCtrl: _pulseCtrl,
        ),
        const SizedBox(height: 16),
        _WearableHeroCard(
          device: bracelet,
          imagePath: _kBraceletAsset,
          deviceType: WearableType.bracelet,
          pulseCtrl: _pulseCtrl,
        ),
        const SizedBox(height: 16),
        _buildSystemHealth(),
        const SizedBox(height: 16),
        _buildCalibrationPanel(),
        const SizedBox(height: 16),
        _buildSignalQualityPanel(),
      ],
    );
  }

  Widget _buildSystemHealth() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.monitor_heart_outlined,
                  size: 15, color: SC.indigo),
              const SizedBox(width: 6),
              Text(
                'System Overview',
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SC.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _healthRow('Connectivity', 'Bluetooth 5.2 · Strong', SC.success,
              Icons.bluetooth_rounded),
          _healthRow('Data Stream', 'Active · 250 Hz', SC.eCalm,
              Icons.wifi_rounded),
          _healthRow('Encryption', 'AES-256 · Active', SC.violet,
              Icons.lock_outline_rounded),
          _healthRow('Last Full Sync', '2 minutes ago', SC.blue,
              Icons.sync_rounded),
          _healthRow('Firmware', 'v2.4.1 · Up to date', SC.textSecondary,
              Icons.system_update_outlined),
        ],
      ),
    );
  }

  Widget _healthRow(
      String label, String value, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 13, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: GoogleFonts.dmSans(
                    fontSize: 11, color: SC.textSecondary)),
          ),
          Text(value,
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: SC.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildCalibrationPanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            SC.indigo.withOpacity(0.06),
            SC.violet.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SC.indigo.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 15, color: SC.indigo),
              const SizedBox(width: 6),
              Text(
                'Calibration',
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SC.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'All sensors calibrated to baseline. Next check in 18h.',
            style: GoogleFonts.dmSans(
                fontSize: 11, color: SC.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _calItem('EEG', '98%', SC.violet)),
              const SizedBox(width: 8),
              Expanded(child: _calItem('ECG', '100%', SC.danger)),
              const SizedBox(width: 8),
              Expanded(child: _calItem('GSR', '94%', SC.blue)),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: SC.indigo.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SC.indigo.withOpacity(0.2)),
              ),
              child: Center(
                child: Text(
                  'Run Calibration Check',
                  style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: SC.indigo),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _calItem(String label, String pct, Color color) {
    return Column(
      children: [
        Text(pct,
            style: GoogleFonts.spaceGrotesk(
                fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 2),
        Text(label,
            style:
                GoogleFonts.dmSans(fontSize: 9, color: SC.textMuted)),
      ],
    );
  }

  Widget _buildSignalQualityPanel() {
    final signals = [
      ('EEG Alpha', 0.94, SC.violet),
      ('EEG Beta', 0.89, SC.violet),
      ('Heart Rate', 1.0, SC.danger),
      ('GSR', 0.91, SC.blue),
      ('Respiration', 0.96, SC.eCalm),
      ('Skin Temp', 0.98, SC.eStress),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart_rounded, size: 15, color: SC.indigo),
              const SizedBox(width: 6),
              Text(
                'Signal Quality',
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SC.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...signals.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: Text(s.$1,
                          style: GoogleFonts.dmSans(
                              fontSize: 10, color: SC.textSecondary)),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: s.$2,
                          backgroundColor: SC.bgAlt,
                          valueColor: AlwaysStoppedAnimation(s.$3),
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${(s.$2 * 100).toInt()}%',
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: s.$3)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// WEARABLE TYPE ENUM
// ═══════════════════════════════════════════════════════
enum WearableType { headband, bracelet }

// ═══════════════════════════════════════════════════════
// PREMIUM WEARABLE HERO CARD
// ═══════════════════════════════════════════════════════
class _WearableHeroCard extends StatelessWidget {
  final DeviceInfo device;
  final String imagePath;
  final WearableType deviceType;
  final AnimationController pulseCtrl;

  const _WearableHeroCard({
    required this.device,
    required this.imagePath,
    required this.deviceType,
    required this.pulseCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final isHeadband = deviceType == WearableType.headband;
    final isOnline = device.status == DeviceStatus.connected;
    final statusColor = isOnline ? SC.success : SC.eStress;
    final accentColor = isHeadband ? SC.violet : SC.cyan;
    final sensors = isHeadband
        ? [
            _SensorInfo('EEG', 'Brainwave monitoring', SC.violet, Icons.psychology_outlined),
            _SensorInfo('EMG', 'Muscle activity', SC.indigo, Icons.electrical_services_outlined),
            _SensorInfo('Accel.', 'Motion & posture', SC.blue, Icons.device_hub_outlined),
          ]
        : [
            _SensorInfo('ECG', 'Cardiac rhythm', SC.danger, Icons.favorite_border),
            _SensorInfo('GSR', 'Galvanic skin response', SC.blue, Icons.water_drop_outlined),
            _SensorInfo('Temp', 'Skin temperature', SC.eStress, Icons.thermostat_outlined),
            _SensorInfo('HR', 'Peripheral heart rate', SC.eCalm, Icons.monitor_heart_outlined),
          ];

    return Container(
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isOnline ? accentColor.withOpacity(0.2) : SC.border,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 24,
            spreadRadius: 2,
          ),
          ...SShadow.card,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ——— Product Visual Area ———
          _buildProductVisual(
              accentColor, statusColor, isOnline, isHeadband),
          // ——— Sensor callout grid ———
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Device name row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            device.name,
                            style: GoogleFonts.outfit(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: SC.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isHeadband
                                ? 'Neural Interface · Gen 2'
                                : 'Biosignal Band · Gen 2',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 10,
                              color: SC.textMuted,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Status pill
                    AnimatedBuilder(
                      animation: pulseCtrl,
                      builder: (_, __) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: statusColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isOnline
                                    ? statusColor.withOpacity(
                                        0.6 + pulseCtrl.value * 0.4)
                                    : statusColor,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              device.status.name,
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Quick stats row
                Row(
                  children: [
                    _quickStat(
                      '${device.batteryLevel}%',
                      'Battery',
                      _batteryIcon(device.batteryLevel),
                      _batteryColor(device.batteryLevel),
                    ),
                    const SizedBox(width: 10),
                    _quickStat(
                      '${(device.signalQuality * 100).toInt()}%',
                      'Signal',
                      Icons.signal_wifi_4_bar_rounded,
                      SC.success,
                    ),
                    const SizedBox(width: 10),
                    _quickStat(
                      '250 Hz',
                      'Data Rate',
                      Icons.speed_rounded,
                      accentColor,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Battery progress
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Battery Level',
                          style: GoogleFonts.dmSans(
                              fontSize: 10, color: SC.textMuted),
                        ),
                        Text(
                          '${device.batteryLevel}%',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _batteryColor(device.batteryLevel),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: device.batteryLevel / 100,
                        backgroundColor: SC.bgAlt,
                        valueColor: AlwaysStoppedAnimation(
                            _batteryColor(device.batteryLevel)),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Sensor callouts
                Text(
                  'INTEGRATED SENSORS',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 10),
                ...sensors.map((s) => _sensorRow(s)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductVisual(Color accentColor, Color statusColor,
      bool isOnline, bool isHeadband) {
    return AnimatedBuilder(
      animation: pulseCtrl,
      builder: (_, __) {
        return Container(
          height: 240,
          decoration: BoxDecoration(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
            gradient: LinearGradient(
              colors: [
                accentColor.withOpacity(0.08),
                SC.indigo.withOpacity(0.04),
                Colors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // Soft glow behind the device image
              Positioned(
                top: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accentColor.withOpacity(
                              0.12 + pulseCtrl.value * 0.06),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Product image (falls back to illustrated placeholder)
              Center(
                child: isHeadband
                    ? _headbandVisual(accentColor)
                    : _braceletVisual(accentColor),
              ),

              // Floating tech annotation labels
              if (isHeadband) ...[
                Positioned(
                  top: 30,
                  left: 16,
                  child: _annotationBadge('EEG', SC.violet),
                ),
                Positioned(
                  top: 80,
                  left: 16,
                  child: _annotationBadge('EMG', SC.indigo),
                ),
                Positioned(
                  bottom: 40,
                  left: 16,
                  child: _annotationBadge('Accel.', SC.blue),
                ),
              ] else ...[
                Positioned(
                  top: 30,
                  right: 16,
                  child: _annotationBadge('ECG', SC.danger),
                ),
                Positioned(
                  top: 80,
                  right: 16,
                  child: _annotationBadge('GSR', SC.blue),
                ),
                Positioned(
                  bottom: 60,
                  right: 16,
                  child: _annotationBadge('Temp', SC.eStress),
                ),
                Positioned(
                  bottom: 20,
                  right: 16,
                  child: _annotationBadge('HR', SC.eCalm),
                ),
              ],

              // Online pulse ring
              if (isOnline)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor
                          .withOpacity(0.7 + pulseCtrl.value * 0.3),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor
                              .withOpacity(0.3 + pulseCtrl.value * 0.3),
                          blurRadius: 8 + pulseCtrl.value * 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Illustrated headband visual (used when the real asset isn't present)
  Widget _headbandVisual(Color accent) {
    return Image.asset(
      _kHeadbandAsset,
      width: 160,
      height: 160,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _headbandPlaceholder(accent),
    );
  }

  Widget _headbandPlaceholder(Color accent) {
    return SizedBox(
      width: 160,
      height: 160,
      child: CustomPaint(painter: _HeadbandPainter(accent: accent)),
    );
  }

  Widget _braceletVisual(Color accent) {
    return Image.asset(
      _kBraceletAsset,
      width: 140,
      height: 140,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _braceletPlaceholder(accent),
    );
  }

  Widget _braceletPlaceholder(Color accent) {
    return SizedBox(
      width: 140,
      height: 140,
      child: CustomPaint(painter: _BraceletPainter(accent: accent)),
    );
  }

  Widget _annotationBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStat(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: SC.textPrimary),
            ),
            Text(
              label,
              style:
                  GoogleFonts.dmSans(fontSize: 9, color: SC.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sensorRow(_SensorInfo s) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: s.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(s.icon, size: 14, color: s.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.name,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: SC.textPrimary,
                  ),
                ),
                Text(
                  s.description,
                  style: GoogleFonts.dmSans(
                      fontSize: 10, color: SC.textMuted),
                ),
              ],
            ),
          ),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: s.color,
              boxShadow: [
                BoxShadow(
                  color: s.color.withOpacity(0.4),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _batteryIcon(int pct) {
    if (pct > 80) return Icons.battery_full_rounded;
    if (pct > 50) return Icons.battery_5_bar_rounded;
    if (pct > 20) return Icons.battery_3_bar_rounded;
    return Icons.battery_alert_rounded;
  }

  Color _batteryColor(int pct) {
    if (pct > 60) return SC.success;
    if (pct > 25) return SC.eStress;
    return SC.danger;
  }
}

// ─── Sensor info model ───
class _SensorInfo {
  final String name;
  final String description;
  final Color color;
  final IconData icon;
  const _SensorInfo(this.name, this.description, this.color, this.icon);
}

// ═══════════════════════════════════════════════════════
// HEADBAND PLACEHOLDER PAINTER (premium illustrated style)
// ═══════════════════════════════════════════════════════
class _HeadbandPainter extends CustomPainter {
  final Color accent;
  _HeadbandPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Outer glow
    final glowPaint = Paint()
      ..color = accent.withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(Offset(cx, cy), 64, glowPaint);

    // Main headband arc
    final bandPaint = Paint()
      ..color = accent.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCenter(
        center: Offset(cx, cy + 10), width: 110, height: 90);
    canvas.drawArc(rect, 3.5, 4.2, false, bandPaint);

    // Highlight stripe on band
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 3.8, 2.0, false, highlightPaint);

    // Electrode nodes
    final electrodePositions = [
      Offset(cx - 36, cy + 22),
      Offset(cx, cy - 2),
      Offset(cx + 36, cy + 22),
    ];

    for (final pos in electrodePositions) {
      // Node glow
      final nodeGlow = Paint()
        ..color = accent.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(pos, 10, nodeGlow);

      // Node body
      final nodePaint = Paint()..color = accent;
      canvas.drawCircle(pos, 7, nodePaint);

      // Node highlight
      final nodeHL = Paint()..color = Colors.white.withOpacity(0.4);
      canvas.drawCircle(Offset(pos.dx - 2, pos.dy - 2), 2.5, nodeHL);
    }

    // Center brand dot
    final dotPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(cx, cy - 2), 3, dotPaint);

    // LED indicator strip
    final ledPaint = Paint()
      ..color = accent.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(cx - 16 + i * 8.0, cy + 50), 3, ledPaint);
    }
  }

  @override
  bool shouldRepaint(_HeadbandPainter old) => old.accent != accent;
}

// ═══════════════════════════════════════════════════════
// BRACELET PLACEHOLDER PAINTER (premium illustrated style)
// ═══════════════════════════════════════════════════════
class _BraceletPainter extends CustomPainter {
  final Color accent;
  _BraceletPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Outer glow
    final glowPaint = Paint()
      ..color = accent.withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(Offset(cx, cy), 58, glowPaint);

    // Bracelet band (rounded rectangle)
    final bandRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: 100, height: 70),
      const Radius.circular(22),
    );
    final bandPaint = Paint()
      ..color = accent.withOpacity(0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;
    canvas.drawRRect(bandRect, bandPaint);

    // Band highlight
    final hlPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawRRect(bandRect, hlPaint);

    // Face module (ECG display area)
    final faceRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: 56, height: 44),
      const Radius.circular(10),
    );
    final facePaint = Paint()..color = const Color(0xFF0C0E18);
    canvas.drawRRect(faceRect, facePaint);

    // ECG waveform on face
    final ecgPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final ecgPath = Path()
      ..moveTo(cx - 20, cy)
      ..lineTo(cx - 10, cy)
      ..lineTo(cx - 5, cy - 12)
      ..lineTo(cx, cy + 14)
      ..lineTo(cx + 5, cy - 6)
      ..lineTo(cx + 10, cy)
      ..lineTo(cx + 20, cy);

    canvas.drawPath(ecgPath, ecgPaint);

    // Sensor bumps (bottom of face)
    final sensorPaint = Paint()..color = accent.withOpacity(0.6);
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
          Offset(cx - 8 + i * 8.0, cy + 28), 3.5, sensorPaint);
    }

    // LED indicator
    final ledPaint = Paint()
      ..color = SC.eCalm
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(cx + 20, cy - 14), 4, ledPaint);
    final ledBodyPaint = Paint()..color = SC.eCalm;
    canvas.drawCircle(Offset(cx + 20, cy - 14), 2.5, ledBodyPaint);
  }

  @override
  bool shouldRepaint(_BraceletPainter old) => old.accent != accent;
}
