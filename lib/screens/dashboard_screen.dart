import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class DashboardScreen extends StatelessWidget {
  final UserModel user;
  final List<ComplaintModel> complaints;
  final bool loading;
  final VoidCallback onRefresh;
  final Function(int) onNavigate;

  const DashboardScreen({super.key, required this.user, required this.complaints, required this.onNavigate, this.loading = false, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final total    = complaints.length;
    final resolved = complaints.where((c) => c.status == ComplaintStatus.resolved).length;
    final pending  = complaints.where((c) => c.status == ComplaintStatus.pending).length;
    final critical = complaints.where((c) => c.aiScore >= 85).length;
    final corrupt  = complaints.where((c) => c.corruptFlag).length;
    final recent   = complaints.take(3).toList();
    final isOfficer = user.role == UserRole.officer || user.role == UserRole.admin;

    return Column(children: [
      GovHeader(
        title: '${L.hello}, ${user.name.split(' ').first}',
        subtitle: user.role.name.toUpperCase() + ' · ' + user.ward,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Text('LIVE', style: GoogleFonts.notoSans(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
            ]),
          ),
        ],
      ),

      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Stats
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10, mainAxisSpacing: 10,
            childAspectRatio: 1.6,
            children: [
              StatTile(label: L.totalComplaints, value: '$total', color: AppColors.primary, icon: Icons.assignment_outlined, onTap: () => onNavigate(2)),
              StatTile(label: L.resolved, value: '$resolved', color: AppColors.success, icon: Icons.check_circle_outline, onTap: () => onNavigate(2)),
              StatTile(label: L.pending, value: '$pending', color: AppColors.warning, icon: Icons.pending_outlined, onTap: () => onNavigate(2)),
              StatTile(label: L.critical, value: '$critical', color: AppColors.danger, icon: Icons.warning_amber_outlined, onTap: () => onNavigate(2)),
            ],
          ),
          const SizedBox(height: 20),

          // Chart
          SectionHeader(title: 'Status Overview'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              SizedBox(
                width: 120, height: 120,
                child: PieChart(PieChartData(
                  sections: [
                    PieChartSectionData(value: resolved.toDouble(), color: AppColors.success, title: '', radius: 40),
                    PieChartSectionData(value: pending.toDouble(), color: AppColors.warning, title: '', radius: 40),
                    PieChartSectionData(value: (total - resolved - pending).toDouble(), color: AppColors.info, title: '', radius: 40),
                  ],
                  centerSpaceRadius: 28,
                  sectionsSpace: 2,
                )),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _legendItem(AppColors.success, 'Resolved', resolved),
                const SizedBox(height: 8),
                _legendItem(AppColors.warning, 'Pending', pending),
                const SizedBox(height: 8),
                _legendItem(AppColors.info, 'In Progress', total - resolved - pending),
                if (corrupt > 0) ...[
                  const SizedBox(height: 8),
                  _legendItem(AppColors.danger, 'Corruption', corrupt),
                ],
              ])),
            ]),
          ),
          const SizedBox(height: 20),

          // Quick actions
          SectionHeader(title: 'Quick Actions'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _ActionCard(
              icon: Icons.add_circle_outline,
              label: L.fileComplaint,
              color: AppColors.primary,
              onTap: () => onNavigate(1),
            )),
            const SizedBox(width: 10),
            Expanded(child: _ActionCard(
              icon: Icons.search,
              label: 'Track Status',
              color: AppColors.info,
              onTap: () => onNavigate(2),
            )),
          ]),
          const SizedBox(height: 10),
          if (isOfficer) Row(children: [
            Expanded(child: _ActionCard(icon: Icons.pending_actions, label: 'Pending Cases', color: AppColors.warning, onTap: () => onNavigate(2))),
            const SizedBox(width: 10),
            Expanded(child: _ActionCard(icon: Icons.warning_amber, label: 'Critical Cases', color: AppColors.danger, onTap: () => onNavigate(2))),
          ]),
          const SizedBox(height: 20),

          // Recent complaints
          SectionHeader(title: 'Recent Complaints', action: 'View All', onAction: () => onNavigate(2)),
          const SizedBox(height: 12),
          ...recent.map((c) => ComplaintCard(c: c)),

          // Corruption alert
          if (corrupt > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.danger.withOpacity(0.3)),
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.gavel, color: AppColors.danger, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Corruption Alert', style: GoogleFonts.notoSans(fontWeight: FontWeight.w700, color: AppColors.danger, fontSize: 13)),
                  Text('$corrupt complaints corruption ke liye flagged hain', style: GoogleFonts.notoSans(fontSize: 11, color: AppColors.textMid)),
                ])),
                Text('$corrupt', style: GoogleFonts.notoSans(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.danger)),
              ]),
            ),
          ],
          const SizedBox(height: 20),
        ]),
      )),
    ]);
  }

  Widget _legendItem(Color color, String label, int value) {
    return Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 6),
      Text(label, style: GoogleFonts.notoSans(fontSize: 12, color: AppColors.textMid)),
      const Spacer(),
      Text('$value', style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text)),
    ]);
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text), maxLines: 2)),
        ]),
      ),
    );
  }
}
