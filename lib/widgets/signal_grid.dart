import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/models.dart';
import '../core/painters.dart';

class SignalGrid extends StatelessWidget {
  final List<SignalData> signals;

  const SignalGrid({super.key, required this.signals});

  @override
  Widget build(BuildContext context) {
    final isDesktop = SBreak.isDesktop(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Biosignals', subtitle: 'Live physiological data'),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop ? 3 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: isDesktop ? 1.7 : 1.4,
          ),
          itemCount: signals.length,
          itemBuilder: (_, i) => SignalCard(signal: signals[i]),
        ),
      ],
    );
  }
}

class SignalCard extends StatefulWidget {
  final SignalData signal;

  const SignalCard({super.key, required this.signal});

  @override
  State<SignalCard> createState() => _SignalCardState();
}

class _SignalCardState extends State<SignalCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerCtrl;
  bool _hovered = false;

  Color get _accentColor {
    switch (widget.signal.name) {
      case 'EEG Alpha': return SC.violet;
      case 'Heart Rate': return SC.danger;
      case 'GSR': return SC.blue;
      case 'Respiration': return SC.cyan;
      case 'Skin Temp': return SC.eStress;
      case 'EMG': return SC.indigo;
      default: return SC.indigo;
    }
  }

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        _shimmerCtrl.forward(from: 0);
      },
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SC.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered ? _accentColor.withOpacity(0.3) : SC.border,
          ),
          boxShadow: _hovered ? SShadow.glow(_accentColor) : SShadow.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildTop(),
            _buildSparkline(),
            _buildBottom(),
          ],
        ),
      ),
    );
  }

  Widget _buildTop() {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: _accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(widget.signal.icon, color: _accentColor, size: 14),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.signal.name,
                style: GoogleFonts.dmSans(
                  fontSize: 11, fontWeight: FontWeight.w600,
                  color: SC.textSecondary, letterSpacing: 0.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.signal.isNormal ? SC.eCalm : SC.danger,
          ),
        ),
      ],
    );
  }

  Widget _buildSparkline() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: CustomPaint(
          painter: SparklinePainter(
            data: widget.signal.sparkline,
            color: _accentColor,
            filled: true,
          ),
        ),
      ),
    );
  }

  Widget _buildBottom() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          _formatValue(widget.signal.value),
          style: GoogleFonts.spaceGrotesk(
            fontSize: 20, fontWeight: FontWeight.w700, color: SC.textPrimary,
          ),
        ),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(widget.signal.unit,
            style: GoogleFonts.dmSans(
              fontSize: 11, color: SC.textMuted, fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: widget.signal.isNormal
                ? SC.eCalm.withOpacity(0.08)
                : SC.danger.withOpacity(0.08),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            widget.signal.isNormal ? 'Normal' : 'Alert',
            style: GoogleFonts.dmSans(
              fontSize: 9, fontWeight: FontWeight.w700,
              color: widget.signal.isNormal ? SC.eCalm : SC.danger,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }

  String _formatValue(double v) {
    if (v >= 100) return v.toStringAsFixed(0);
    if (v >= 10) return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }
}

// ─── Section Header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  const _SectionHeader({required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
              style: GoogleFonts.outfit(
                fontSize: 17, fontWeight: FontWeight.w600, color: SC.textPrimary,
              ),
            ),
            if (subtitle != null)
              Text(subtitle!,
                style: GoogleFonts.dmSans(fontSize: 12, color: SC.textMuted),
              ),
          ],
        ),
        const Spacer(),
        if (action != null) action!,
      ],
    );
  }
}

// Export for use in other files
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  const SectionHeader({super.key, required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return _SectionHeader(title: title, subtitle: subtitle, action: action);
  }
}
