import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/models.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _filter = 'All';
  final _filters = ['All', 'Distress', 'Sensor', 'System', 'Info'];

  List<AlertEvent> get _filtered {
    if (_filter == 'All') return MockDB.alerts;
    return MockDB.alerts.where((a) {
      switch (_filter) {
        case 'Distress':
          return a.type == AlertType.distressSpike ||
              a.type == AlertType.emotionTransition;
        case 'Sensor':
          return a.type == AlertType.sensorDisconnect;
        case 'System':
          return a.type == AlertType.calibrationReminder ||
              a.type == AlertType.lowBattery;
        default:
          return true;
      }
    }).toList();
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
              child: isWeb
                  ? _buildWebLayout()
                  : _buildMobileLayout(),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Alerts & Events',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: SC.textPrimary,
                ),
              ),
              Text('Real-time notifications for all monitored patients',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: SC.textMuted,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Unread badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: SC.danger.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: SC.danger.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: SC.danger,
                  ),
                ),
                const SizedBox(width: 5),
                Text('${MockDB.alerts.where((a) => !a.isRead).length} unread',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SC.danger,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: alert list
        Expanded(
          flex: 3,
          child: Column(
            children: [
              _buildFilterRow(),
              const SizedBox(height: 16),
              _buildAlertList(),
            ],
          ),
        ),
        const SizedBox(width: 20),
        // Right: stats + summary
        Expanded(
          flex: 2,
          child: Column(
            children: [
              _buildAlertStats(),
              const SizedBox(height: 16),
              _buildUrgencyOverview(),
              const SizedBox(height: 16),
              _buildRecentActivity(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        _buildAlertStats(),
        const SizedBox(height: 16),
        _buildFilterRow(),
        const SizedBox(height: 16),
        _buildAlertList(),
      ],
    );
  }

  Widget _buildFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((f) {
          final active = _filter == f;
          return GestureDetector(
            onTap: () => setState(() => _filter = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? SC.indigo : SC.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? SC.indigo : SC.border,
                ),
              ),
              child: Text(f,
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : SC.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAlertList() {
    final alerts = _filtered;
    if (alerts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: SC.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SC.border),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.notifications_off_outlined,
                size: 36, color: SC.textMuted),
              const SizedBox(height: 12),
              Text('No alerts in this category',
                style: GoogleFonts.dmSans(
                  fontSize: 14, color: SC.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: alerts.map((a) => _AlertDetailCard(alert: a)).toList(),
    );
  }

  Widget _buildAlertStats() {
    final total = MockDB.alerts.length;
    final critical = MockDB.alerts
        .where((a) => a.urgency == UrgencyLevel.critical).length;
    final high = MockDB.alerts
        .where((a) => a.urgency == UrgencyLevel.high).length;
    final resolved = MockDB.alerts.where((a) => a.isRead).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Alert Summary',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: SC.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _statTile('Total', '$total', SC.indigo),
              const SizedBox(width: 10),
              _statTile('Critical', '$critical', SC.danger),
              const SizedBox(width: 10),
              _statTile('High', '$high', SC.eStress),
              const SizedBox(width: 10),
              _statTile('Resolved', '$resolved', SC.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statTile(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Text(value,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(label,
              style: GoogleFonts.dmSans(
                fontSize: 10,
                color: SC.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUrgencyOverview() {
    final levels = [
      (UrgencyLevel.critical, 'Critical'),
      (UrgencyLevel.high, 'High'),
      (UrgencyLevel.medium, 'Medium'),
      (UrgencyLevel.low, 'Low'),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('By Urgency',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: SC.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...levels.map((l) {
            final count = MockDB.alerts
                .where((a) => a.urgency == l.$1)
                .length;
            final pct = MockDB.alerts.isEmpty
                ? 0.0
                : count / MockDB.alerts.length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: l.$1.color,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 60,
                    child: Text(l.$2,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: SC.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: SC.border,
                        valueColor: AlwaysStoppedAnimation(l.$1.color),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('$count',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SC.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Reference',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: SC.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          _refItem(
            Icons.priority_high_rounded,
            'Critical alerts require immediate caregiver response.',
            SC.danger,
          ),
          _refItem(
            Icons.sensors_outlined,
            'Sensor alerts may indicate device repositioning needed.',
            SC.blue,
          ),
          _refItem(
            Icons.person_outline_rounded,
            'Always validate AI estimates with direct patient observation.',
            SC.violet,
          ),
          _refItem(
            Icons.info_outline_rounded,
            'Calibration reminders ensure optimal signal quality.',
            SC.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _refItem(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: SC.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertDetailCard extends StatefulWidget {
  final AlertEvent alert;
  const _AlertDetailCard({required this.alert});

  @override
  State<_AlertDetailCard> createState() => _AlertDetailCardState();
}

class _AlertDetailCardState extends State<_AlertDetailCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.alert;
    final color = a.type.color;

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: SC.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: !a.isRead ? color.withOpacity(0.3) : SC.border,
            width: !a.isRead ? 1.5 : 1,
          ),
          boxShadow: SShadow.soft,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(a.type.icon, size: 18, color: color),
                  ),
                  const SizedBox(width: 12),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(a.title,
                                style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: SC.textPrimary,
                                ),
                              ),
                            ),
                            if (!a.isRead)
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(left: 6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(a.message,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: SC.textSecondary,
                          ),
                          maxLines: _expanded ? null : 1,
                          overflow: _expanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Time + urgency
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(_timeAgo(a.timestamp),
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          color: SC.textMuted,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: a.urgency.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(a.urgency.label,
                          style: GoogleFonts.dmSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: a.urgency.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_expanded) ...[
              Divider(height: 1, color: color.withOpacity(0.15)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detailRow('Patient', a.patientName),
                          _detailRow('Type', a.type.name
                              .replaceAllMapped(
                                RegExp(r'([A-Z])'),
                                (m) => ' ${m.group(0)}',
                              ).trim()),
                          _detailRow('Time', _fullTime(a.timestamp)),
                          _detailRow('Status', a.isRead ? 'Acknowledged' : 'Unreviewed'),
                        ],
                      ),
                    ),
                    // Action buttons
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _actionBtn('Acknowledge', SC.indigo),
                        const SizedBox(height: 6),
                        _actionBtn('View Patient', SC.textSecondary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Text('$label: ',
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: SC.textMuted,
            ),
          ),
          Text(value,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: SC.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(label,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  String _fullTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }
}
