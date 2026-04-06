import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/theme.dart';
import '../core/models.dart';

// ─── Care Recommendations ─────────────────────────────────────────────────────
class CareRecommendationsSection extends StatelessWidget {
  final List<CareRecommendation> recommendations;

  const CareRecommendationsSection({super.key, required this.recommendations});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: SC.indigo.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.lightbulb_outline, color: SC.indigo, size: 16),
              ),
              const SizedBox(width: 10),
              Text('Care Recommendations',
                style: GoogleFonts.outfit(
                  fontSize: 16, fontWeight: FontWeight.w600, color: SC.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...recommendations.map((r) => _CareItem(rec: r)),
        ],
      ),
    );
  }
}

class _CareItem extends StatelessWidget {
  final CareRecommendation rec;
  const _CareItem({required this.rec});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: rec.color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rec.color.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: rec.color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(rec.icon, color: rec.color, size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rec.title,
                  style: GoogleFonts.outfit(
                    fontSize: 13, fontWeight: FontWeight.w600, color: SC.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(rec.description,
                  style: GoogleFonts.dmSans(
                    fontSize: 12, color: SC.textSecondary, height: 1.5,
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

// ─── Emotion History Chart ────────────────────────────────────────────────────
class HistorySection extends StatefulWidget {
  final List<HistoricalPoint> points;

  const HistorySection({super.key, required this.points});

  @override
  State<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends State<HistorySection> {
  String _selectedRange = '24h';
  final _ranges = ['6h', '24h', '7d', '30d'];

  List<HistoricalPoint> get _displayPoints {
    int count;
    switch (_selectedRange) {
      case '6h': count = 12; break;
      case '24h': count = 48; break;
      case '7d': count = 48; break;
      case '30d': count = 48; break;
      default: count = 48;
    }
    final pts = widget.points;
    return pts.length > count ? pts.sublist(pts.length - count) : pts;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Emotion History',
                style: GoogleFonts.outfit(
                  fontSize: 16, fontWeight: FontWeight.w600, color: SC.textPrimary,
                ),
              ),
              const Spacer(),
              ..._ranges.map((r) => _RangeChip(
                label: r,
                selected: _selectedRange == r,
                onTap: () => setState(() => _selectedRange = r),
              )),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(height: 140, child: _buildChart()),
          const SizedBox(height: 16),
          _buildEmotionLegend(),
          const SizedBox(height: 16),
          _buildMiniTimeline(),
        ],
      ),
    );
  }

  Widget _buildChart() {
    final points = _displayPoints;
    if (points.isEmpty) return const SizedBox();

    // Build spots for each emotion track
    final calmSpots = <FlSpot>[];
    final stressSpots = <FlSpot>[];
    final anxietySpots = <FlSpot>[];

    for (int i = 0; i < points.length; i++) {
      final x = i.toDouble();
      final p = points[i];
      final v = p.intensity;

      calmSpots.add(FlSpot(x, p.emotion == EmotionState.calm ? v * 10 : 0));
      stressSpots.add(FlSpot(x, p.emotion == EmotionState.stress ? v * 10 : 0));
      anxietySpots.add(FlSpot(x, p.emotion == EmotionState.anxiety ? v * 10 : 0));
    }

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
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => SC.deepNavy.withOpacity(0.9),
            tooltipRoundedRadius: 8,
          ),
        ),
        lineBarsData: [
          _lineBar(calmSpots, SC.eCalm),
          _lineBar(stressSpots, SC.eStress),
          _lineBar(anxietySpots, SC.eAnxiety),
        ],
        minY: 0,
        maxY: 10,
      ),
    );
  }

  LineChartBarData _lineBar(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      curveSmoothness: 0.3,
      color: color,
      barWidth: 2,
      dotData: FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withOpacity(0.08),
      ),
    );
  }

  Widget _buildEmotionLegend() {
    final items = [
      (SC.eCalm, 'Calm'),
      (SC.eStress, 'Stress'),
      (SC.eAnxiety, 'Anxiety'),
    ];
    return Row(
      children: items.map((item) => Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 3,
              decoration: BoxDecoration(
                color: item.$1,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(item.$2,
              style: GoogleFonts.dmSans(
                fontSize: 11, color: SC.textMuted,
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildMiniTimeline() {
    final points = _displayPoints;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('State timeline',
          style: GoogleFonts.dmSans(
            fontSize: 11, fontWeight: FontWeight.w600,
            color: SC.textMuted, letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 16,
          child: Row(
            children: points.map((p) => Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 1),
                decoration: BoxDecoration(
                  color: p.emotion.color.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }
}

class _RangeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? SC.indigo : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
          style: GoogleFonts.dmSans(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: selected ? Colors.white : SC.textMuted,
          ),
        ),
      ),
    );
  }
}

// ─── Alerts Section ───────────────────────────────────────────────────────────
class AlertsSection extends StatelessWidget {
  final List<AlertEvent> alerts;
  final bool compact;

  const AlertsSection({
    super.key,
    required this.alerts,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final displayAlerts = compact ? alerts.take(3).toList() : alerts;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Recent Events',
                style: GoogleFonts.outfit(
                  fontSize: 16, fontWeight: FontWeight.w600, color: SC.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: SC.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('${alerts.length}',
                  style: GoogleFonts.dmSans(
                    fontSize: 11, fontWeight: FontWeight.w700, color: SC.danger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...displayAlerts.map((a) => AlertItem(alert: a)),
        ],
      ),
    );
  }
}

class AlertItem extends StatelessWidget {
  final AlertEvent alert;

  const AlertItem({super.key, required this.alert});

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final color = alert.type.color;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(alert.type.icon, color: color, size: 15),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(alert.title,
                        style: GoogleFonts.outfit(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: SC.textPrimary,
                        ),
                      ),
                    ),
                    Text(_timeAgo(alert.timestamp),
                      style: GoogleFonts.dmSans(
                        fontSize: 10, color: SC.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(alert.description,
                  style: GoogleFonts.dmSans(
                    fontSize: 12, color: SC.textSecondary, height: 1.5,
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
