import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/models.dart';

class PatientsScreen extends StatelessWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWeb = SBreak.isWeb(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          _buildHeader(context, isWeb),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isWeb ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isWeb) _buildMultiPatientGrid(context),
                  if (!isWeb) _buildPatientList(context),
                  const SizedBox(height: 24),
                  _buildPatientDetail(context, MockDB.patients[0], isWeb),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isWeb) {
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
          Text('Patients',
            style: GoogleFonts.outfit(
              fontSize: 20, fontWeight: FontWeight.w700, color: SC.textPrimary,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: SC.indigo.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('${MockDB.patients.length}',
              style: GoogleFonts.dmSans(
                fontSize: 12, fontWeight: FontWeight.w700, color: SC.indigo,
              ),
            ),
          ),
          const Spacer(),
          _OutlineButton(label: '+ Add Patient', onTap: () {}),
        ],
      ),
    );
  }

  Widget _buildMultiPatientGrid(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Active Monitoring',
          style: GoogleFonts.outfit(
            fontSize: 16, fontWeight: FontWeight.w600, color: SC.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: MockDB.patients.map((p) => Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: p != MockDB.patients.last ? 16 : 0,
              ),
              child: _PatientOverviewCard(patient: p),
            ),
          )).toList(),
        ),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _buildPatientList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Active Monitoring',
          style: GoogleFonts.outfit(
            fontSize: 16, fontWeight: FontWeight.w600, color: SC.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        ...MockDB.patients.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PatientOverviewCard(patient: p),
        )),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildPatientDetail(BuildContext context, Patient p, bool isWeb) {
    return Container(
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [p.avatarColor.withOpacity(0.08), Colors.transparent],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.avatarColor,
                    boxShadow: SShadow.glow(p.avatarColor),
                  ),
                  child: Center(
                    child: Text(p.initials,
                      style: GoogleFonts.outfit(
                        fontSize: 20, fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name,
                        style: GoogleFonts.outfit(
                          fontSize: 20, fontWeight: FontWeight.w700,
                          color: SC.textPrimary,
                        ),
                      ),
                      Text('${p.diagnosis} · Age ${p.age}',
                        style: GoogleFonts.dmSans(
                          fontSize: 13, color: SC.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: SC.eCalm.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: SC.eCalm.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: SC.eCalm,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('Active',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: SC.eCalm,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: SC.border),
          Padding(
            padding: const EdgeInsets.all(24),
            child: isWeb
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _noteSection('Clinical Notes', p.notes, Icons.note_outlined)),
                      const SizedBox(width: 20),
                      Expanded(child: _noteSection('Communication Guide', p.communicationNotes, Icons.chat_outlined)),
                    ],
                  )
                : Column(
                    children: [
                      _noteSection('Clinical Notes', p.notes, Icons.note_outlined),
                      const SizedBox(height: 16),
                      _noteSection('Communication Guide', p.communicationNotes, Icons.chat_outlined),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: _buildBaselines(),
          ),
        ],
      ),
    );
  }

  Widget _noteSection(String title, String content, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: SC.indigo),
            const SizedBox(width: 6),
            Text(title,
              style: GoogleFonts.outfit(
                fontSize: 13, fontWeight: FontWeight.w600, color: SC.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SC.bgAlt,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(content,
            style: GoogleFonts.dmSans(
              fontSize: 13, color: SC.textSecondary, height: 1.65,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBaselines() {
    final baselines = [
      ('Resting HR', '68–74 bpm', SC.danger),
      ('EEG Alpha', '10–14 μV', SC.violet),
      ('Baseline GSR', '3.5–5.0 μS', SC.blue),
      ('Temp Range', '36.5–37.2 °C', SC.eStress),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Personal Baselines',
          style: GoogleFonts.outfit(
            fontSize: 13, fontWeight: FontWeight.w600, color: SC.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: baselines.map((b) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: b.$3.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: b.$3.withOpacity(0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.$1,
                  style: GoogleFonts.dmSans(
                    fontSize: 10, fontWeight: FontWeight.w600,
                    color: b.$3, letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(b.$2,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: SC.textPrimary,
                  ),
                ),
              ],
            ),
          )).toList(),
        ),
      ],
    );
  }
}

class _PatientOverviewCard extends StatelessWidget {
  final Patient patient;
  const _PatientOverviewCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SC.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SC.border),
        boxShadow: SShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: patient.avatarColor,
                ),
                child: Center(
                  child: Text(patient.initials,
                    style: GoogleFonts.outfit(
                      fontSize: 13, fontWeight: FontWeight.w700,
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
                    Text(patient.name,
                      style: GoogleFonts.outfit(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: SC.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('Age ${patient.age}',
                      style: GoogleFonts.dmSans(fontSize: 11, color: SC.textMuted),
                    ),
                  ],
                ),
              ),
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
          const SizedBox(height: 12),
          Text(patient.diagnosis,
            style: GoogleFonts.dmSans(
              fontSize: 11, color: SC.textSecondary, height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statusChip('Calm', SC.eCalm),
              const SizedBox(width: 6),
              _statusChip('Low urgency', SC.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
        style: GoogleFonts.dmSans(
          fontSize: 10, fontWeight: FontWeight.w600, color: color,
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OutlineButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: SC.border),
          color: SC.surface,
        ),
        child: Text(label,
          style: GoogleFonts.dmSans(
            fontSize: 13, fontWeight: FontWeight.w500, color: SC.textSecondary,
          ),
        ),
      ),
    );
  }
}
