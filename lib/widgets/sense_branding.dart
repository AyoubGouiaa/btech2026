import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';

/// SENSE logo widget that loads the real logo from assets
/// Falls back to custom painted version if asset not found
class SenseLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? bgColor;
  final Color? accentColor;

  const SenseLogo({
    super.key,
    this.size = 40,
    this.showText = false,
    this.bgColor,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = size;
    final bg = bgColor ?? SC.indigo.withOpacity(0.08);
    final accent = accentColor ?? SC.indigo;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(logoSize * 0.3),
            border: Border.all(color: accent.withOpacity(0.2)),
          ),
          child: Center(
            child: _buildLogoContent(),
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 8),
          Text(
            'SENSE',
            style: GoogleFonts.outfit(
              fontSize: size * 0.4,
              fontWeight: FontWeight.w700,
              color: accent,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ],
    );
  }

  /// Build logo content - loads real asset or falls back to custom painter
  Widget _buildLogoContent() {
    return _buildLogoAsset();
  }

  Widget _buildLogoAsset() {
    return Image.asset(
      'assets/images/logo.png',
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to icons version
        return Image.asset(
          'assets/images/sense_logo.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Final fallback: use custom painted logo
            return _buildDefaultLogo();
          },
        );
      },
    );
  }

  /// Default painted logo (fallback only)
  Widget _buildDefaultLogo() {
    final accent = accentColor ?? SC.indigo;
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer ring
        Container(
          width: size * 0.6,
          height: size * 0.6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: accent.withOpacity(0.3),
              width: 1.5,
            ),
          ),
        ),
        // Center dot
        Container(
          width: size * 0.25,
          height: size * 0.25,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent,
            boxShadow: [
              BoxShadow(
                color: accent.withOpacity(0.4),
                blurRadius: size * 0.15,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Full SENSE header with logo and branding
class SenseHeader extends StatelessWidget {
  final String subtitle;
  final Color? accentColor;

  const SenseHeader({
    super.key,
    this.subtitle = 'Patient Monitoring',
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SenseLogo(
          size: 60,
          showText: true,
          accentColor: accentColor,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            color: SC.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
