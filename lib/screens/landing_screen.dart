import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/painters.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _heroCtrl;
  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    _heroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _heroFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut),
    );
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut));

    Future.delayed(const Duration(milliseconds: 100), () {
      _heroCtrl.forward();
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _heroCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = SBreak.isWeb(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: SC.bg,
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => CustomPaint(
              painter: SenseBackgroundPainter(animValue: _pulseCtrl.value),
              size: size,
            ),
          ),

          // Scrollable content
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildNavBar(isWeb),
                _buildHeroSection(isWeb),
                _buildHowItWorksSection(isWeb),
                _buildFeaturesSection(isWeb),
                _buildForWhomSection(isWeb),
                _buildCTASection(isWeb),
                _buildFooter(isWeb),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavBar(bool isWeb) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 60 : 24,
        vertical: 20,
      ),
      child: Row(
        children: [
          // Logo
          _buildLogoMark(size: 36),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (b) => SG.brand.createShader(b),
            child: Text(
              'SENSE',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
          ),
          const Spacer(),
          if (isWeb) ...[
            _navLink('About'),
            _navLink('How it Works'),
            _navLink('Research'),
            const SizedBox(width: 12),
          ],
          _buildCTAButton(
            'Open Dashboard',
            onTap: () => Navigator.of(context).pushNamed('/dashboard'),
            gradient: SG.brand,
            small: true,
          ),
        ],
      ),
    );
  }

  Widget _navLink(String label) {
    return TextButton(
      onPressed: () {},
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: SC.textSecondary,
        ),
      ),
    );
  }

  Widget _buildHeroSection(bool isWeb) {
    return AnimatedBuilder(
      animation: _heroCtrl,
      builder: (_, __) => FadeTransition(
        opacity: _heroFade,
        child: SlideTransition(
          position: _heroSlide,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isWeb ? 80 : 28,
              vertical: isWeb ? 80 : 52,
            ),
            child: isWeb
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 5, child: _heroText()),
                      const SizedBox(width: 60),
                      Expanded(flex: 4, child: _heroVisual()),
                    ],
                  )
                : Column(
                    children: [
                      _heroVisual(),
                      const SizedBox(height: 40),
                      _heroText(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _heroText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: SC.indigo.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SC.indigo.withOpacity(0.2)),
          ),
          child: Text(
            '◎  Wearable Neural Monitoring',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: SC.indigo,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 20),
        RichText(
          text: TextSpan(
            style: GoogleFonts.outfit(
              fontSize: 50,
              fontWeight: FontWeight.w700,
              color: SC.textPrimary,
              letterSpacing: -1.8,
              height: 1.1,
            ),
            children: [
              const TextSpan(text: 'Giving voice\nto the '),
              WidgetSpan(
                child: ShaderMask(
                  shaderCallback: (b) => SG.violetCyan.createShader(b),
                  child: Text(
                    'unspoken',
                    style: GoogleFonts.outfit(
                      fontSize: 50,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.8,
                      height: 1.1,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'SENSE translates physiological and neural signals into emotional context — helping caregivers understand and respond to non-verbal patients with greater empathy and precision.',
          style: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: SC.textSecondary,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 36),
        Row(
          children: [
            _buildCTAButton(
              'Open Dashboard',
              onTap: () => Navigator.of(context).pushNamed('/dashboard'),
              gradient: SG.brand,
            ),
            const SizedBox(width: 14),
            _buildOutlineButton('Watch Demo'),
          ],
        ),
        const SizedBox(height: 48),
        _buildHeroStats(),
      ],
    );
  }

  Widget _heroStats() => Row(
    children: [
      _statItem('94%', 'Emotion accuracy'),
      _vertDiv(),
      _statItem('<2s', 'Response latency'),
      _vertDiv(),
      _statItem('6+', 'Bio-signals tracked'),
    ],
  );

  Widget _buildHeroStats() => _heroStats();

  Widget _statItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          shaderCallback: (b) => SG.brand.createShader(b),
          child: Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: SC.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _vertDiv() => Container(
    height: 36,
    width: 1,
    color: SC.border,
    margin: const EdgeInsets.symmetric(horizontal: 20),
  );

  Widget _heroVisual() {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) {
        return Container(
          height: 380,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              colors: [
                SC.indigo.withOpacity(0.06),
                SC.violet.withOpacity(0.04),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: SC.border),
          ),
          child: Stack(
            children: [
              // Glowing orb
              Positioned(
                top: -40,
                right: -40,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      SC.cyan.withOpacity(0.12),
                      Colors.transparent,
                    ]),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mini patient card preview
                    _miniPatientCard(),
                    const SizedBox(height: 16),
                    // Mini emotion orb
                    _miniEmotionDisplay(),
                    const SizedBox(height: 16),
                    // Mini signals
                    _miniSignalRow(),
                  ],
                ),
              ),
              // Corner badge
              Positioned(
                top: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: SC.eCalm.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: SC.eCalm.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: SC.eCalm,
                          boxShadow: SShadow.glow(SC.eCalm),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Live',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: SC.eCalm,
                        ),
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

  Widget _miniPatientCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: SShadow.soft,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SG.violetIndigo,
            ),
            child: Center(
              child: Text('LH',
                style: GoogleFonts.outfit(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Liam Hassan',
                style: GoogleFonts.outfit(
                  fontSize: 13, fontWeight: FontWeight.w600, color: SC.textPrimary,
                ),
              ),
              Text('Non-verbal Autism · Age 14',
                style: GoogleFonts.dmSans(fontSize: 10, color: SC.textMuted),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: SC.eCalm.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('Monitoring',
              style: GoogleFonts.dmSans(
                fontSize: 10, fontWeight: FontWeight.w600, color: SC.eCalm,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniEmotionDisplay() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: SShadow.soft,
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  SC.eCalm.withOpacity(0.25),
                  SC.eCalm.withOpacity(0.05),
                ]),
                boxShadow: [
                  BoxShadow(
                    color: SC.eCalm.withOpacity(0.2 * _pulseCtrl.value),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Icon(Icons.spa_outlined, color: SC.eCalm, size: 22),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Calm',
                      style: GoogleFonts.outfit(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: SC.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text('87%',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13, fontWeight: FontWeight.w600, color: SC.eCalm,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Confidence · Low urgency',
                  style: GoogleFonts.dmSans(fontSize: 11, color: SC.textMuted),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: 0.87,
                    backgroundColor: SC.border,
                    valueColor: AlwaysStoppedAnimation<Color>(SC.eCalm),
                    minHeight: 3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniSignalRow() {
    final signals = [
      ('EEG', '12.4 μV', SC.indigo),
      ('HR', '72 bpm', SC.eCalm),
      ('GSR', '4.2 μS', SC.violet),
    ];
    return Row(
      children: signals.map((s) => Expanded(
        child: Container(
          margin: EdgeInsets.only(right: s != signals.last ? 8 : 0),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: SC.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: SShadow.soft,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.$1,
                style: GoogleFonts.dmSans(
                  fontSize: 9, fontWeight: FontWeight.w600,
                  color: s.$3, letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(s.$2,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: SC.textPrimary,
                ),
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildHowItWorksSection(bool isWeb) {
    final steps = [
      (
        Icons.sensors,
        'Wearable Capture',
        'EEG headband and biosignal bracelet continuously capture neural and physiological data.',
        SG.brand,
      ),
      (
        Icons.memory_outlined,
        'AI Processing',
        'Proprietary algorithms fuse multimodal signals to estimate emotional state in real time.',
        SG.violetIndigo,
      ),
      (
        Icons.dashboard_outlined,
        'Caregiver Interface',
        'Clinicians and family receive clear, actionable insights without medical jargon.',
        SG.violetCyan,
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 80 : 28,
        vertical: 64,
      ),
      child: Column(
        children: [
          _sectionLabel('HOW IT WORKS'),
          const SizedBox(height: 12),
          Text('From signal to understanding',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: isWeb ? 36 : 28,
              fontWeight: FontWeight.w700,
              color: SC.textPrimary,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 48),
          isWeb
              ? Row(
                  children: steps.asMap().entries.map((e) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: e.key < steps.length - 1 ? 20 : 0,
                      ),
                      child: _howItWorksCard(e.value),
                    ),
                  )).toList(),
                )
              : Column(
                  children: steps.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _howItWorksCard(s),
                  )).toList(),
                ),
        ],
      ),
    );
  }

  Widget _howItWorksCard(
      (IconData, String, String, LinearGradient) step) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: step.$4,
            ),
            child: Icon(step.$1, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 18),
          Text(step.$2,
            style: GoogleFonts.outfit(
              fontSize: 17, fontWeight: FontWeight.w600, color: SC.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(step.$3,
            style: GoogleFonts.dmSans(
              fontSize: 13, color: SC.textSecondary, height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection(bool isWeb) {
    final features = [
      (Icons.monitor_heart_outlined, 'Real-time Emotion Estimation', SC.eCalm),
      (Icons.notification_important_outlined, 'Smart Alerts', SC.eStress),
      (Icons.people_outline, 'Multi-patient Dashboard', SC.indigo),
      (Icons.history_outlined, 'Longitudinal Trends', SC.violet),
      (Icons.devices_outlined, 'Dual Wearable Sync', SC.blue),
      (Icons.lock_outline, 'Privacy-first Design', SC.teal),
    ];

    return Container(
      color: SC.bgAlt,
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 80 : 28,
        vertical: 64,
      ),
      child: Column(
        children: [
          _sectionLabel('CAPABILITIES'),
          const SizedBox(height: 12),
          Text('Built for the complexity\nof real care environments',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: isWeb ? 36 : 26,
              fontWeight: FontWeight.w700,
              color: SC.textPrimary,
              letterSpacing: -1,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 48),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: features.map((f) => _featureChip(f)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _featureChip((IconData, String, Color) f) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(f.$1, color: f.$3, size: 16),
          const SizedBox(width: 8),
          Text(f.$2,
            style: GoogleFonts.dmSans(
              fontSize: 13, fontWeight: FontWeight.w500, color: SC.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForWhomSection(bool isWeb) {
    final groups = [
      (
        Icons.medical_services_outlined,
        SC.indigo,
        'Clinicians & Care Teams',
        'Get objective emotional context to complement clinical observation. Reduce guesswork in care decisions.',
      ),
      (
        Icons.family_restroom_outlined,
        SC.violet,
        'Families & Loved Ones',
        'Understand when your non-verbal family member is distressed, content, or in pain — even when words aren\'t possible.',
      ),
      (
        Icons.support_agent_outlined,
        SC.cyan,
        'Support Workers',
        'Act with confidence. SENSE gives care workers the data they need to de-escalate, comfort, and respond.',
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 80 : 28,
        vertical: 64,
      ),
      child: Column(
        children: [
          _sectionLabel('FOR WHOM'),
          const SizedBox(height: 12),
          Text('Designed for everyone\nin the care circle',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: isWeb ? 36 : 26,
              fontWeight: FontWeight.w700,
              color: SC.textPrimary,
              letterSpacing: -1,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 48),
          isWeb
              ? Row(
                  children: groups.map((g) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: _forWhomCard(g),
                    ),
                  )).toList(),
                )
              : Column(
                  children: groups.map((g) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _forWhomCard(g),
                  )).toList(),
                ),
        ],
      ),
    );
  }

  Widget _forWhomCard(
      (IconData, Color, String, String) g) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SC.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: g.$2.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(g.$1, color: g.$2, size: 22),
          ),
          const SizedBox(height: 16),
          Text(g.$3,
            style: GoogleFonts.outfit(
              fontSize: 16, fontWeight: FontWeight.w600, color: SC.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(g.$4,
            style: GoogleFonts.dmSans(
              fontSize: 13, color: SC.textSecondary, height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCTASection(bool isWeb) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isWeb ? 80 : 28, vertical: 48),
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 60 : 28,
        vertical: 56,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF2D3A8C), Color(0xFF1A2144)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background orbs
          Positioned(
            top: -30, right: -20,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  SC.cyan.withOpacity(0.15),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          Column(
            children: [
              Text('Experience SENSE today',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: isWeb ? 38 : 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Explore the prototype dashboard and see how SENSE\ntransforms emotional data into meaningful care.',
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  color: Colors.white.withOpacity(0.65),
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 36),
              _buildCTAButton(
                'Open Live Dashboard →',
                onTap: () => Navigator.of(context).pushNamed('/dashboard'),
                gradient: const LinearGradient(
                  colors: [SC.cyan, SC.indigo],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(bool isWeb) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWeb ? 80 : 28,
        vertical: 32,
      ),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: SC.border)),
      ),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (b) => SG.brand.createShader(b),
            child: Text('SENSE',
              style: GoogleFonts.outfit(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: Colors.white, letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('Neuro-Emotion Monitoring',
            style: GoogleFonts.dmSans(fontSize: 12, color: SC.textMuted),
          ),
          const Spacer(),
          Text('© 2025 SENSE Technologies',
            style: GoogleFonts.dmSans(fontSize: 12, color: SC.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: SC.indigo,
        letterSpacing: 2.5,
      ),
    );
  }

  Widget _buildCTAButton(
    String label, {
    required VoidCallback onTap,
    required LinearGradient gradient,
    bool small = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: small ? 18 : 28,
          vertical: small ? 10 : 14,
        ),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(50),
          boxShadow: SShadow.glow(SC.indigo),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: small ? 13 : 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildOutlineButton(String label) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: SC.border, width: 1.5),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 15, fontWeight: FontWeight.w600, color: SC.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildLogoMark({required double size}) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            'assets/icons/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              // Fallback: custom painted logo
              return Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SG.violetIndigo,
                  boxShadow: [BoxShadow(color: SC.indigo.withOpacity(0.3), blurRadius: 12)],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: size * 0.55,
                      height: size * 0.55,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.4), width: 1),
                      ),
                    ),
                    Container(
                      width: size * 0.22,
                      height: size * 0.22,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
