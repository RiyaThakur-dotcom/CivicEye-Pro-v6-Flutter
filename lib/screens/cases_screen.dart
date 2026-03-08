import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class CasesScreen extends StatefulWidget {
  final UserModel user;
  final List<ComplaintModel> complaints;
  final Function(ComplaintModel) onUpdate;
  final VoidCallback? onRefresh;

  final String? token;
  const CasesScreen({super.key, required this.user, required this.complaints, required this.onUpdate, this.onRefresh, this.token});

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _search = '';
  String _filter = 'All';
  final _searchCtrl = TextEditingController();

  final _filters = ['All', 'Pending', 'In Progress', 'Resolved', 'Critical'];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  List<ComplaintModel> get _filtered {
    var list = widget.complaints;
    final isOfficerOrAdmin = widget.user.role == UserRole.officer || widget.user.role == UserRole.admin;
    if (!isOfficerOrAdmin) list = list.where((c) => c.citizenMobile == widget.user.mobile).toList();
    if (_search.isNotEmpty) list = list.where((c) => c.title.toLowerCase().contains(_search.toLowerCase()) || c.id.contains(_search)).toList();
    if (_filter == 'Pending')     list = list.where((c) => c.status == ComplaintStatus.pending).toList();
    if (_filter == 'In Progress') list = list.where((c) => c.status == ComplaintStatus.inProgress).toList();
    if (_filter == 'Resolved')    list = list.where((c) => c.status == ComplaintStatus.resolved).toList();
    if (_filter == 'Critical')    list = list.where((c) => c.aiScore >= 85).toList();
    return list;
  }

  void _resolve(ComplaintModel c) {
    // Create updated copy
    final updated = ComplaintModel(
      id: c.id, title: c.title, description: c.description, category: c.category,
      ward: c.ward, status: ComplaintStatus.resolved, aiScore: c.aiScore,
      citizenName: c.citizenName, citizenMobile: c.citizenMobile, officer: c.officer,
      createdAt: c.createdAt, corruptFlag: c.corruptFlag, sla: c.sla,
    );
    widget.onUpdate(updated);
    setState(() {});
    widget.onRefresh?.call();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${c.id} resolved kar diya gaya!'),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isOfficerOrAdmin = widget.user.role == UserRole.officer || widget.user.role == UserRole.admin;
    final filtered = _filtered;

    return Column(children: [
      GovHeader(
        title: isOfficerOrAdmin ? 'All Cases' : 'Meri Shikayatein',
        subtitle: '${filtered.length} complaints',
      ),

      // Search bar
      Container(
        color: AppColors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            hintText: 'Complaint ID ya title search karein...',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _search.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); }) : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            fillColor: AppColors.bg,
          ),
        ),
      ),

      // Filter chips
      Container(
        color: AppColors.white,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: _filters.map((f) {
            final active = _filter == f;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.bg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: active ? AppColors.primary : AppColors.border),
                  ),
                  child: Text(f, style: GoogleFonts.notoSans(fontSize: 11, color: active ? Colors.white : AppColors.textMid, fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
                ),
              ),
            );
          }).toList()),
        ),
      ),
      const Divider(height: 1),

      Expanded(
        child: filtered.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.inbox_outlined, size: 48, color: AppColors.textLight),
              const SizedBox(height: 12),
              Text(L.noComplaints, style: GoogleFonts.notoSans(color: AppColors.textLight, fontSize: 14)),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: filtered.length,
              itemBuilder: (_, i) => ComplaintCard(
                c: filtered[i],
                showActions: isOfficerOrAdmin,
                onResolve: () => _resolve(filtered[i]),
                onTap: () => _showDetail(filtered[i]),
              ),
            ),
      ),
    ]);
  }

  void _showDetail(ComplaintModel c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.only(top: 12, bottom: 16), decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(c.categoryEmoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.title, style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text)),
                  Text(c.id, style: GoogleFonts.notoSans(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: c.statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: c.statusColor.withOpacity(0.3))),
                  child: Text(c.statusLabel, style: GoogleFonts.notoSans(fontSize: 11, color: c.statusColor, fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 16),
              Text('Description', style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMid)),
              const SizedBox(height: 4),
              Text(c.description, style: GoogleFonts.notoSans(fontSize: 13, color: AppColors.text, height: 1.5)),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              _detailRow(Icons.location_on_outlined, 'Ward', c.ward),
              _detailRow(Icons.person_outline, 'Citizen', c.citizenName),
              _detailRow(Icons.phone_outlined, 'Mobile', c.citizenMobile),
              _detailRow(Icons.supervisor_account_outlined, 'Officer', c.officer),
              _detailRow(Icons.timer_outlined, 'SLA', c.sla),
              _detailRow(Icons.calendar_today_outlined, 'Filed On', '${c.createdAt.day}/${c.createdAt.month}/${c.createdAt.year}'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (c.aiScore >= 85 ? AppColors.danger : AppColors.primary).withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  const Text('🤖', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('AI Score: ${c.aiScore}/100', style: GoogleFonts.notoSans(fontWeight: FontWeight.w700, fontSize: 13, color: c.aiScore >= 85 ? AppColors.danger : AppColors.primary)),
                    Text(c.aiScore >= 85 ? 'Critical — Turant karwai zaruri' : c.aiScore >= 70 ? 'High Priority' : 'Normal Priority', style: GoogleFonts.notoSans(fontSize: 11, color: AppColors.textMid)),
                  ]),
                ]),
              ),
            ]),
          )),
        ]),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, size: 16, color: AppColors.textLight),
        const SizedBox(width: 8),
        Text('$label:', style: GoogleFonts.notoSans(fontSize: 12, color: AppColors.textMid)),
        const SizedBox(width: 6),
        Expanded(child: Text(value, style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text))),
      ]),
    );
  }

  @override
  void dispose() { _tabs.dispose(); _searchCtrl.dispose(); super.dispose(); }
}
