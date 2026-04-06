import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../core/theme.dart';
import '../core/models.dart';
import '../core/painters.dart';

class LiveEmotionCard extends StatefulWidget {
  final EmotionReading reading;

  const LiveEmotionCard({super.key, required this.reading});

  @override
  State<LiveEmotionCard> createState() => _LiveEmotionCardState();
}

class _LiveEmotionCardState extends State<LiveEmotionCard>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _orbitCtrl;
  late AnimationController _breatheCtrl;

  late Animation<double> _breatheAnim;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _breatheCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    _breatheAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _breatheCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _orbitCtrl.dispose();
    _breatheCtrl.dispose();
    super.dispose();
  }

  Color get _emotionColor => widget.reading.state.color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: SShadow.card,
        border: Border.all(color: SC.border),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildCentralOrb(),
          const SizedBox(height: 24),
          _buildMetrics(),
          const SizedBox(height: 20),
          _buildUrgencyBadge(),
          const SizedBox(height: 16),
          _buildConfidenceBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text('Live Emotional State',
          style: GoogleFonts.outfit(
            fontSize: 16, fontWeight: FontWeight.w600, color: SC.textPrimary,
          ),
        ),
        const Spacer(),
        _LiveBadge(),
      ],
    );
  }

  Widget _buildCentralOrb() {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseCtrl, _orbitCtrl, _breatheCtrl]),
      builder: (_, __) {
        return Center(
          child: SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Orbit ring
                CustomPaint(
                  size: const Size(200, 200),
                  painter: EmotionOrbitPainter(
                    rotation: _orbitCtrl.value * 2 * math.pi,
                    color: _emotionColor,
                  ),
                ),

                // Outer pulse rings
                CustomPaint(
                  size: const Size(200, 200),
                  painter: PulsePainter(
                    animValue: _pulseCtrl.value,
                    color: _emotionColor,
                    ringCount: 3,
                  ),
                ),

                // Breathing glow aura
                Transform.scale(
                  scale: _breatheAnim.value,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _emotionColor.withOpacity(0.18),
                          _emotionColor.withOpacity(0.06),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // Core circle
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _emotionColor.withOpacity(0.22),
                        _emotionColor.withOpacity(0.08),
                      ],
                    ),
                    border: Border.all(
                      color: _emotionColor.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _emotionColor.withOpacity(
                          0.25 * _breatheAnim.value,
                        ),
                        blurRadius: 30,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.reading.state.icon,
                        color: _emotionColor,
                        size: 28,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.reading.state.label,
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _emotionColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetrics() {
    return Row(
      children: [
        Expanded(
          child: _metricTile(
            'Confidence',
            '${(widget.reading.confidence * 100).toStringAsFixed(0)}%',
            _emotionColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _metricTile(
            'Intensity',
            '${(widget.reading.intensity * 100).toStringAsFixed(0)}%',
            SC.indigo,
          ),
        ),
      ],
    );
  }

  Widget _metricTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
            style: GoogleFonts.dmSans(
              fontSize: 10, fontWeight: FontWeight.w600,
              color: color, letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(value,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 22, fontWeight: FontWeight.w700, color: SC.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgencyBadge() {
    final urgency = widget.reading.urgency;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: urgency.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: urgency.color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_outlined, color: urgency.color, size: 14),
          const SizedBox(width: 6),
          Text('Urgency: ${urgency.label}',
            style: GoogleFonts.dmSans(
              fontSize: 12, fontWeight: FontWeight.w600, color: urgency.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfidenceBar() {
    final confidence = widget.reading.confidence;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('AI Confidence',
              style: GoogleFonts.dmSans(
                fontSize: 11, fontWeight: FontWeight.w600,
                color: SC.textMuted, letterSpacing: 0.5,
              ),
            ),
            const Spacer(),
            Text('${(confidence * 100).toStringAsFixed(0)}%',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 11, fontWeight: FontWeight.w600, color: SC.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: AnimatedBuilder(
            animation: _breatheCtrl,
            builder: (_, __) => LinearProgressIndicator(
              value: confidence,
              backgroundColor: SC.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                _emotionColor.withOpacity(0.8 + 0.2 * _breatheAnim.value),
              ),
              minHeight: 5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Estimated state, not a diagnosis. Caregiver judgment remains primary.',
          style: GoogleFonts.dmSans(
            fontSize: 10, color: SC.textMuted, height: 1.4, fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

// ─── Live Badge ──────────────────────────────────────────────────────────────
class _LiveBadge extends StatefulWidget {
  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: SC.eCalm.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: SC.eCalm.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SC.eCalm.withOpacity(_anim.value),
                boxShadow: [
                  BoxShadow(
                    color: SC.eCalm.withOpacity(_anim.value * 0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text('LIVE',
              style: GoogleFonts.dmSans(
                fontSize: 10, fontWeight: FontWeight.w700,
                color: SC.eCalm, letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Compact Emotion Chip ─────────────────────────────────────────────────────
class EmotionChip extends StatelessWidget {
  final EmotionState state;
  final bool selected;
  final VoidCallback? onTap;

  const EmotionChip({
    super.key,
    required this.state,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? state.color.withOpacity(0.14)
              : SC.bgAlt,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? state.color.withOpacity(0.4)
                : SC.border,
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
                color: state.color,
              ),
            ),
            const SizedBox(width: 6),
            Text(state.label,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? state.color : SC.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
