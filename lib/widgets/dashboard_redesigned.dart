import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/theme.dart';
import '../core/models.dart';

// ═══════════════════════════════════════════════════════════════════════════
// PRIMARY SECTION: Immediate Understanding
// ═══════════════════════════════════════════════════════════════════════════

class PrimaryEmotionWidget extends StatelessWidget {
  final EmotionReading reading;
  final String patientName;

  const PrimaryEmotionWidget({
    super.key,
    required this.reading,
    required this.patientName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.card,
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          _buildPatientHeader(),
          const SizedBox(height: 28),
          _buildEmotionDisplay(),
          const SizedBox(height: 28),
          _buildActionPrompt(),
        ],
      ),
    );
  }

  Widget _buildPatientHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient Status',
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: SC.textMuted,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              patientName,
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: SC.textPrimary,
              ),
            ),
          ],
        ),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green.withOpacity(0.1),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: const Center(
            child: Icon(Icons.check_circle, color: Colors.green, size: 24),
          ),
        ),
      ],
    );
  }

  Widget _buildEmotionDisplay() {
    final color = reading.state.color;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.08), color.withOpacity(0.02)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(reading.state.icon, color: color, size: 48),
          const SizedBox(height: 16),
          Text(
            'Currently',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: SC.textMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            reading.state.label,
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: SC.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _confidenceChip('Confidence', '${(reading.confidence * 100).toStringAsFixed(0)}%', color),
              const SizedBox(width: 16),
              _urgencyChip(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _confidenceChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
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
    );
  }

  Widget _urgencyChip() {
    final colors = {
      UrgencyLevel.low: Colors.green,
      UrgencyLevel.medium: Colors.orange,
      UrgencyLevel.high: Colors.red,
      UrgencyLevel.critical: const Color(0xFFB91C1C),
    };
    final color = colors[reading.urgency]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            'Urgency',
            style: GoogleFonts.dmSans(
              fontSize: 10,
              color: SC.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            reading.urgency.label,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionPrompt() {
    final reconList = MockDB.recommendations;
    if (reconList.isEmpty) {
      return const SizedBox();
    }
    final rec = reconList.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: rec.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: rec.color.withOpacity(0.2), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: rec.color.withOpacity(0.15),
            ),
            child: Icon(rec.icon, color: rec.color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recommended Action',
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    color: SC.textMuted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rec.title,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: SC.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SECONDARY SECTION: Active Monitoring (4 Key Metrics Only)
// ═══════════════════════════════════════════════════════════════════════════

class KeyMetricsSection extends StatelessWidget {
  final List<SignalData> signals;

  const KeyMetricsSection({super.key, required this.signals});

  @override
  Widget build(BuildContext context) {
    // Show only 4 key metrics: Heart Rate, Stress, Signal Quality, Battery
    final filtered = signals.where((s) => 
      s.name == 'Heart Rate' || 
      s.name == 'EEG Alpha'
    ).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Key Health Indicators',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: SC.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Live biosignals snapshot',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: SC.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 1.4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // Heart Rate
            _KeyMetricCard(
              title: 'Heart Rate',
              value: '72',
              unit: 'bpm',
              status: 'Normal',
              icon: Icons.favorite_border,
              color: SC.danger,
              isNormal: true,
            ),
            // Stress Level
            _KeyMetricCard(
              title: 'Stress Level',
              value: '32',
              unit: '%',
              status: 'Calm',
              icon: Icons.trending_down_outlined,
              color: SC.eCalm,
              isNormal: true,
            ),
            // Signal Quality
            _KeyMetricCard(
              title: 'Signal Quality',
              value: '93',
              unit: '%',
              status: 'Excellent',
              icon: Icons.sensors_outlined,
              color: SC.cyan,
              isNormal: true,
            ),
            // Battery
            _KeyMetricCard(
              title: 'Device Battery',
              value: '18',
              unit: '%',
              status: 'Low',
              icon: Icons.battery_alert_outlined,
              color: SC.warning,
              isNormal: false,
            ),
          ],
        ),
      ],
    );
  }
}

class _KeyMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final String status;
  final IconData icon;
  final Color color;
  final bool isNormal;

  const _KeyMetricCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    required this.icon,
    required this.color,
    required this.isNormal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isNormal ? SC.border : color.withOpacity(0.3),
        ),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isNormal ? Colors.green : color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.dmSans(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: SC.textMuted,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          Row(
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [
    Text(
      value,
      style: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: SC.textPrimary,
      ),
    ),
    const SizedBox(width: 4),
    Text(
      unit,
      style: GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: SC.textSecondary,
      ),
    ),
  ],
),
          const Spacer(),
          Text(
            status,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// LEVEL 3: Emotion History with Single-Line Selection
// ═══════════════════════════════════════════════════════════════════════════

class SimplifiedHistorySection extends StatefulWidget {
  final List<HistoricalPoint> points;

  const SimplifiedHistorySection({super.key, required this.points});

  @override
  State<SimplifiedHistorySection> createState() => _SimplifiedHistorySectionState();
}

class _SimplifiedHistorySectionState extends State<SimplifiedHistorySection> {
  EmotionState _selectedEmotion = EmotionState.calm;
  String _selectedRange = '24h';
  final _ranges = ['6h', '24h', '7d'];

  List<HistoricalPoint> get _displayPoints {
    int count;
    switch (_selectedRange) {
      case '6h': count = 12; break;
      case '24h': count = 48; break;
      case '7d': count = 48; break;
      default: count = 48;
    }
    final pts = widget.points;
    return pts.length > count ? pts.sublist(pts.length - count) : pts;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      padding: const EdgeInsets.all(20),
      constraints: const BoxConstraints(minHeight: 300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Emotional Trend',
            style: GoogleFonts.outfit(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: SC.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildEmotionSelector(),
          const SizedBox(height: 20),
          Expanded(
            child: _buildChart(),
          ),
          const SizedBox(height: 16),
          _buildRangeSelector(),
        ],
      ),
    );
  }

  Widget _buildEmotionSelector() {
    final emotions = [EmotionState.calm, EmotionState.stress, EmotionState.anxiety];
    return Row(
      children: emotions.map((emotion) {
        final isSelected = _selectedEmotion == emotion;
        return GestureDetector(
          onTap: () => setState(() => _selectedEmotion = emotion),
          child: Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? emotion.color.withOpacity(0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? emotion.color : SC.border,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Text(
              emotion.label,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? emotion.color : SC.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChart() {
    final points = _displayPoints;
    if (points.isEmpty) return const SizedBox();

    final spots = <FlSpot>[];
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final include = p.emotion == _selectedEmotion;
      spots.add(FlSpot(i.toDouble(), include ? p.intensity * 10 : 0));
    }

    final color = _selectedEmotion.color;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 2,
          getDrawingHorizontalLine: (_) => FlLine(
            color: SC.border,
            strokeWidth: 0.8,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: color,
            barWidth: 3,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: color.withOpacity(0.08),
            ),
          ),
        ],
        minY: 0,
        maxY: 10,
      ),
    );
  }

  Widget _buildRangeSelector() {
    return Row(
      children: _ranges.map((range) {
        final isSelected = _selectedRange == range;
        return GestureDetector(
          onTap: () => setState(() => _selectedRange = range),
          child: Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? SC.indigo.withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? SC.indigo : SC.border,
              ),
            ),
            child: Text(
              range,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? SC.indigo : SC.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
