import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/models.dart';
import '../widgets/dashboard_redesigned.dart';
import '../widgets/sense_branding.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  int _selectedPatient = 0;

  @override
  Widget build(BuildContext context) {
    final isDesktop = SBreak.isDesktop(context);
    final isWeb = SBreak.isWeb(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          _buildTopBar(isWeb),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isWeb ? 24 : 16),
              child: isDesktop
                  ? _buildDesktopLayout()
                  : _buildMobileLayout(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isWeb) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 28 : 20,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: SC.surface,
        border: Border(bottom: BorderSide(color: SC.border)),
      ),
      child: Row(
        children: [
          // SENSE Logo
          _buildBrandLogo(),
          const SizedBox(width: 24),
          // Patient selector
          _buildPatientSelector(),
          const Spacer(),
          // Last updated
          Text('Updated just now',
            style: GoogleFonts.dmSans(fontSize: 12, color: SC.textMuted),
          ),
          const SizedBox(width: 16),
          // Notification bell
          _buildNotifBell(),
          const SizedBox(width: 12),
          // Settings
          _iconBtn(Icons.tune_outlined),
        ],
      ),
    );
  }

  Widget _buildBrandLogo() {
    return const SenseLogo(size: 40);
  }

  Widget _buildPatientSelector() {
    final patients = MockDB.patients;
    return GestureDetector(
      onTap: () => _showPatientPicker(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: SC.bgAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: SC.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: patients[_selectedPatient].avatarColor,
              ),
              child: Center(
                child: Text(
                  patients[_selectedPatient].initials,
                  style: GoogleFonts.outfit(
                    fontSize: 10, fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(patients[_selectedPatient].name,
                  style: GoogleFonts.outfit(
                    fontSize: 13, fontWeight: FontWeight.w600, color: SC.textPrimary,
                  ),
                ),
                Text(patients[_selectedPatient].diagnosis,
                  style: GoogleFonts.dmSans(fontSize: 10, color: SC.textMuted),
                ),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.unfold_more, color: SC.textMuted, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildNotifBell() {
    return Stack(
      children: [
        _iconBtn(Icons.notifications_outlined),
        Positioned(
          right: 6, top: 6,
          child: Container(
            width: 8, height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: SC.danger,
            ),
          ),
        ),
      ],
    );
  }

  Widget _iconBtn(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: SC.bgAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SC.border),
      ),
      child: Icon(icon, size: 17, color: SC.textSecondary),
    );
  }

  Widget _buildDesktopLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Top: Primary emotion - Full Width
          PrimaryEmotionWidget(
            reading: MockDB.currentEmotion,
            patientName: MockDB.currentPatient.name,
          ),
          
          const SizedBox(height: 24),
          
          // Bottom: Two columns - Emotional Trend (left) + Metrics (right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Emotional Trend
              Expanded(
                flex: 1,
                child: SizedBox(
                  height: 280,
                  child: SimplifiedHistorySection(points: MockDB.history24h),
                ),
              ),
              const SizedBox(width: 24),
              // Right: Heart Rate, Stress Level, etc.
              Expanded(
                flex: 1,
                child: KeyMetricsSection(signals: MockDB.signals),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Top: Primary emotion - Full Width
        PrimaryEmotionWidget(
          reading: MockDB.currentEmotion,
          patientName: MockDB.currentPatient.name,
        ),
        const SizedBox(height: 24),
        // Bottom: Emotional Trend
        SizedBox(
          height: 280,
          child: SimplifiedHistorySection(points: MockDB.history24h),
        ),
        const SizedBox(height: 24),
        // Bottom: Key Metrics
        KeyMetricsSection(signals: MockDB.signals),
      ],
    );
  }

  void _showPatientPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: SC.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Patient',
              style: GoogleFonts.outfit(
                fontSize: 18, fontWeight: FontWeight.w700, color: SC.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text('${MockDB.patients.length} patients under monitoring',
              style: GoogleFonts.dmSans(fontSize: 12, color: SC.textMuted),
            ),
            const SizedBox(height: 20),
            ...MockDB.patients.asMap().entries.map((e) => GestureDetector(
              onTap: () {
                setState(() => _selectedPatient = e.key);
                Navigator.pop(ctx);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _selectedPatient == e.key
                      ? SC.indigo.withOpacity(0.06)
                      : SC.bgAlt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _selectedPatient == e.key
                        ? SC.indigo.withOpacity(0.3)
                        : SC.border,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: e.value.avatarColor,
                      ),
                      child: Center(
                        child: Text(e.value.initials,
                          style: GoogleFonts.outfit(
                            fontSize: 13, fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.value.name,
                            style: GoogleFonts.outfit(
                              fontSize: 14, fontWeight: FontWeight.w600,
                              color: SC.textPrimary,
                            ),
                          ),
                          Text('${e.value.diagnosis} · Age ${e.value.age}',
                            style: GoogleFonts.dmSans(
                              fontSize: 11, color: SC.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_selectedPatient == e.key)
                      const Icon(Icons.check_circle_rounded, color: SC.indigo, size: 18),
                    // Urgency indicator
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: SC.eCalm,
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}
