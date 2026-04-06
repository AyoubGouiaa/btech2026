import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/painters.dart';
import 'overview_screen.dart';
import 'patients_screen.dart';
import 'alerts_screen.dart';
import 'devices_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _bgCtrl;

  final List<_NavItem> _navItems = [
    _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, label: 'Overview'),
    _NavItem(icon: Icons.people_outline, activeIcon: Icons.people_rounded, label: 'Patients'),
    _NavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded, label: 'Alerts'),
    _NavItem(icon: Icons.devices_outlined, activeIcon: Icons.devices_rounded, label: 'Devices'),
  ];

  final List<Widget> _screens = [
    const OverviewScreen(),
    const PatientsScreen(),
    const AlertsScreen(),
    const DevicesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = SBreak.isWeb(context);
    return Scaffold(
      backgroundColor: SC.bg,
      body: Stack(
        children: [
          // Subtle background
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
              painter: SenseBackgroundPainter(animValue: _bgCtrl.value),
              size: MediaQuery.of(context).size,
            ),
          ),
          // Layout
          isWeb ? _buildWebLayout() : _buildMobileLayout(),
        ],
      ),
      bottomNavigationBar: isWeb ? null : _buildBottomNav(),
    );
  }

  Widget _buildWebLayout() {
    return Row(
      children: [
        _buildSidebar(),
        const VerticalDivider(width: 1, color: SC.border),
        Expanded(child: _screens[_selectedIndex]),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return _screens[_selectedIndex];
  }

  Widget _buildSidebar() {
    return Container(
      width: 220,
      color: SC.surface,
      child: Column(
        children: [
          // Logo header
          _buildSidebarHeader(),
          const Divider(height: 1, color: SC.border),
          const SizedBox(height: 8),
          // Nav items
          ..._navItems.asMap().entries.map(
            (e) => _buildNavItem(e.key, e.value),
          ),
          const Spacer(),
          // Footer
          _buildSidebarFooter(),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Row(
        children: [
          // Professional SENSE logo mark
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SG.violetIndigo,
              boxShadow: [BoxShadow(color: SC.indigo.withOpacity(0.3), blurRadius: 8)],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.4), width: 1),
                  ),
                ),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (b) => SG.brand.createShader(b),
            child: Text('SENSE',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
          ),
          const Spacer(),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: SC.eCalm,
              boxShadow: SShadow.glow(SC.eCalm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, _NavItem item) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? SC.indigo.withOpacity(0.08) : Colors.transparent,
        ),
        child: Row(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                key: ValueKey(isSelected),
                color: isSelected ? SC.indigo : SC.textMuted,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              item.label,
              style: GoogleFonts.dmSans(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? SC.indigo : SC.textSecondary,
              ),
            ),
            if (item.badge != null) ...[
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: SC.danger.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item.badge!,
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: SC.danger,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarFooter() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SC.bgAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: SG.brand,
            ),
            child: Center(
              child: Text('RN',
                style: GoogleFonts.outfit(
                  fontSize: 11, fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Doctor',
                  style: GoogleFonts.outfit(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: SC.textPrimary,
                  ),
                ),
                Text('Care Team Lead',
                  style: GoogleFonts.dmSans(
                    fontSize: 10, color: SC.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.more_horiz, color: SC.textMuted, size: 18),
        ],
      ),
    );
  }

  BottomNavigationBar _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (i) => setState(() => _selectedIndex = i),
      items: _navItems.map((item) => BottomNavigationBarItem(
        icon: Icon(item.icon),
        activeIcon: Icon(item.activeIcon),
        label: item.label,
      )).toList(),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String? badge;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badge,
  });
}
