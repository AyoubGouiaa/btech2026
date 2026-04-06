import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── SENSE Brand Color System ───────────────────────────────────────────────
class SC {
  // Core Brand (derived from logo)
  static const Color deepNavy    = Color(0xFF1A2144);
  static const Color navy        = Color(0xFF263060);
  static const Color indigo      = Color(0xFF4C5FD5);
  static const Color indigoLight = Color(0xFF6B7FE8);
  static const Color blue        = Color(0xFF3B8BEB);
  static const Color cyan        = Color(0xFF22D3C8);
  static const Color cyanLight   = Color(0xFF5DE8E2);
  static const Color teal        = Color(0xFF0EA5A0);
  static const Color violet      = Color(0xFF8B5CF6);
  static const Color violetLight = Color(0xFFC084FC);
  static const Color purple      = Color(0xFFA855F7);
  static const Color lavender    = Color(0xFFDDD6FE);

  // Surfaces
  static const Color bg          = Color(0xFFF4F6FC);
  static const Color bgAlt       = Color(0xFFEEF1FA);
  static const Color surface     = Color(0xFFFFFFFF);
  static const Color surfaceAlt  = Color(0xFFF8F9FE);
  static const Color border      = Color(0xFFE4E8F5);

  // Text
  static const Color textPrimary   = Color(0xFF1A2144);
  static const Color textSecondary = Color(0xFF5B6490);
  static const Color textMuted     = Color(0xFF9BA5C0);

  // Emotion Colors
  static const Color eCalm    = Color(0xFF22D3C8); // teal
  static const Color eHappy   = Color(0xFF34D399); // emerald
  static const Color eNeutral = Color(0xFF6B7FE8); // indigo-light
  static const Color eStress  = Color(0xFFF59E0B); // amber
  static const Color eAnxiety = Color(0xFFEF4444); // red
  static const Color ePain    = Color(0xFFDC2626); // deep red

  // Status
  static const Color success  = Color(0xFF10B981);
  static const Color warning  = Color(0xFFF59E0B);
  static const Color danger   = Color(0xFFEF4444);
  static const Color info     = Color(0xFF3B8BEB);
}

// ─── Gradients ───────────────────────────────────────────────────────────────
class SG {
  static const LinearGradient brand = LinearGradient(
    colors: [SC.indigo, SC.cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient hero = LinearGradient(
    colors: [Color(0xFF3D4FBB), Color(0xFF22D3C8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient violetCyan = LinearGradient(
    colors: [SC.violet, SC.cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient violetIndigo = LinearGradient(
    colors: [SC.violetLight, SC.indigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surface = LinearGradient(
    colors: [SC.surface, SC.surfaceAlt],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient emotionGlow(Color c) => LinearGradient(
    colors: [c.withOpacity(0.18), c.withOpacity(0.04)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─── Text Styles ──────────────────────────────────────────────────────────────
class ST {
  static TextStyle display(BuildContext ctx) => GoogleFonts.outfit(
    fontSize: 52, fontWeight: FontWeight.w700,
    color: SC.textPrimary, letterSpacing: -2.0, height: 1.1,
  );

  static TextStyle h1(BuildContext ctx) => GoogleFonts.outfit(
    fontSize: 36, fontWeight: FontWeight.w700,
    color: SC.textPrimary, letterSpacing: -1.2, height: 1.15,
  );

  static TextStyle h2(BuildContext ctx) => GoogleFonts.outfit(
    fontSize: 26, fontWeight: FontWeight.w600,
    color: SC.textPrimary, letterSpacing: -0.5,
  );

  static TextStyle h3(BuildContext ctx) => GoogleFonts.outfit(
    fontSize: 20, fontWeight: FontWeight.w600,
    color: SC.textPrimary, letterSpacing: -0.3,
  );

  static TextStyle label(BuildContext ctx) => GoogleFonts.dmSans(
    fontSize: 13, fontWeight: FontWeight.w600,
    color: SC.textSecondary, letterSpacing: 0.6,
  );

  static TextStyle body(BuildContext ctx) => GoogleFonts.dmSans(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: SC.textSecondary, height: 1.6,
  );

  static TextStyle caption(BuildContext ctx) => GoogleFonts.dmSans(
    fontSize: 11, fontWeight: FontWeight.w500,
    color: SC.textMuted, letterSpacing: 0.3,
  );

  static TextStyle mono(BuildContext ctx) => GoogleFonts.spaceGrotesk(
    fontSize: 13, fontWeight: FontWeight.w500,
    color: SC.textPrimary, letterSpacing: 0.2,
  );

  static TextStyle big(BuildContext ctx) => GoogleFonts.outfit(
    fontSize: 44, fontWeight: FontWeight.w700,
    color: SC.textPrimary, letterSpacing: -1.5,
  );
}

// ─── Theme Builder ───────────────────────────────────────────────────────────
class SenseTheme {
  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: SC.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SC.indigo,
        brightness: Brightness.light,
        surface: SC.surface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: SC.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: SC.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 18, fontWeight: FontWeight.w600,
          color: SC.textPrimary,
        ),
        iconTheme: const IconThemeData(color: SC.textPrimary),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: SC.surface,
        selectedIconTheme: const IconThemeData(color: SC.indigo),
        unselectedIconTheme: const IconThemeData(color: SC.textMuted),
        selectedLabelTextStyle: GoogleFonts.dmSans(
          fontSize: 12, fontWeight: FontWeight.w600, color: SC.indigo,
        ),
        unselectedLabelTextStyle: GoogleFonts.dmSans(
          fontSize: 12, fontWeight: FontWeight.w400, color: SC.textMuted,
        ),
        indicatorColor: SC.indigo.withOpacity(0.1),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: SC.surface,
        selectedItemColor: SC.indigo,
        unselectedItemColor: SC.textMuted,
        selectedLabelStyle: GoogleFonts.dmSans(
          fontSize: 11, fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.dmSans(
          fontSize: 11, fontWeight: FontWeight.w400,
        ),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SC.bgAlt,
        selectedColor: SC.indigo.withOpacity(0.12),
        labelStyle: GoogleFonts.dmSans(
          fontSize: 12, fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide.none,
      ),
    );
  }
}

// ─── Shadow Presets ──────────────────────────────────────────────────────────
class SShadow {
  static List<BoxShadow> soft = [
    BoxShadow(
      color: SC.deepNavy.withOpacity(0.05),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: SC.deepNavy.withOpacity(0.02),
      blurRadius: 6,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> glow(Color c) => [
    BoxShadow(
      color: c.withOpacity(0.25),
      blurRadius: 24,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> card = [
    BoxShadow(
      color: SC.indigo.withOpacity(0.06),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
}

// ─── Breakpoints ─────────────────────────────────────────────────────────────
class SBreak {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;

  static bool isWeb(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= mobile;

  static bool isDesktop(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= tablet;
}
