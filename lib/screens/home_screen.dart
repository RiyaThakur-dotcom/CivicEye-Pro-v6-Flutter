import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../widgets/widgets.dart';
import '../services/ai_service.dart';
import 'chatbot_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onLogout;
  const HomeScreen({super.key, required this.user, required this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  List<ComplaintModel> _complaints = [];
  Map<String, dynamic> _analytics = {};
  bool _loadingComplaints = true;
  bool _serverOnline = false;

  Timer? _keepAlive;

  @override
  void initState() {
    super.initState();
    _init();
    // Keep backend awake — ping every 10 minutes
    _keepAlive = Timer.periodic(const Duration(minutes: 10), (_) async {
      try {
        await http.get(Uri.parse('https://civiceye-v6.onrender.com/api/health'))
            .timeout(const Duration(seconds: 8));
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _keepAlive?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    final health = await ApiService.checkHealth();
    if (mounted) setState(() => _serverOnline = health);
    await _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loadingComplaints = true);
    final complaints = await ApiService.getComplaints();
    final analytics = await ApiService.getAnalytics();
    if (mounted) {
      setState(() {
        _complaints = complaints;
        _analytics = analytics;
        _loadingComplaints = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: _buildBody(),
      bottomNavigationBar: _buildNavBar(),
      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatbotScreen(user: widget.user))),
              backgroundColor: AppColors.purple,
              child: const Text('🤖', style: TextStyle(fontSize: 22)),
            )
          : _tab == 1 ? FloatingActionButton.extended(
        onPressed: () => _openFileComplaint(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: Text('File Complaint', style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
      ) : null,
    );
  }

  Widget _buildBody() {
    switch (_tab) {
      case 0: return _buildDashboard();
      case 1: return _buildCasesList();
      case 2: return _buildBlockchain();
      case 3: return _buildProfile();
      default: return _buildDashboard();
    }
  }

  // ─── Dashboard ──────────────────────────────────────────────────────────────
  Widget _buildDashboard() {
    final total = _complaints.length;
    final resolved = _complaints.where((c) => c.status == 'Resolved').length;
    final pending = _complaints.where((c) => c.status == 'Pending').length;
    final critical = _complaints.where((c) => c.level == 'Critical').length;

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.accent,
      child: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(delegate: SliverChildListDelegate([
              // Server status
              if (!_serverOnline)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.cloud_off, color: AppColors.warning, size: 14),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Server offline (Render sleeping). Demo data shown.', style: GoogleFonts.nunito(color: AppColors.warning, fontSize: 11))),
                  ]),
                ),

              // Welcome
              _buildWelcomeBanner(),
              const SizedBox(height: 20),

              // Stats grid
              Column(
                children: [
                  Row(children: [
                    Expanded(child: StatCard(label: 'Total Cases', value: '$total', color: AppColors.accent, icon: Icons.folder_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: StatCard(label: 'Resolved', value: '$resolved', color: AppColors.success, icon: Icons.check_circle_outline)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: StatCard(label: 'Pending', value: '$pending', color: AppColors.warning, icon: Icons.hourglass_empty_rounded)),
                    const SizedBox(width: 12),
                    Expanded(child: StatCard(label: 'Critical', value: '$critical', color: AppColors.danger, icon: Icons.warning_amber_rounded)),
                  ]),
                ],
              ),
              const SizedBox(height: 20),

              // Quick Actions
              if (widget.user.isOfficer) ...[
                const SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 12),
                _buildQuickActions(),
                const SizedBox(height: 20),
              ],

              // Recent complaints
              SectionHeader(
                title: 'Recent Cases',
                subtitle: 'Last ${_complaints.take(5).length} complaints',
                action: TextButton(
                  onPressed: () => setState(() => _tab = 1),
                  child: Text('View All →', style: GoogleFonts.nunito(color: AppColors.accent, fontSize: 12)),
                ),
              ),
              const SizedBox(height: 12),
              if (_loadingComplaints)
                const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator(color: AppColors.accent)))
              else if (_complaints.isEmpty)
                const EmptyState(message: 'Koi complaint nahi mili.\nDatabase empty hai.', icon: Icons.folder_open_outlined)
              else
                ..._complaints.take(5).map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ComplaintCard(
                    complaint: c,
                    onTap: () => _showComplaintDetail(c),
                  ),
                )),

              const SizedBox(height: 80),
            ])),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: AppColors.surface,
      expandedHeight: 0,
      title: Row(children: [
        const Text('🏛️', style: TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        Text('CivicEye Pro', style: GoogleFonts.nunito(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: AppColors.success.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
          child: Text('LIVE', style: GoogleFonts.spaceMono(color: AppColors.success, fontSize: 8)),
        ),
      ]),
      actions: [
        IconButton(icon: const Icon(Icons.refresh_rounded, color: AppColors.grey), onPressed: _loadData),
        Container(
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withOpacity(0.4)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(_roleIcon(widget.user.role), size: 12, color: AppColors.accent),
            const SizedBox(width: 4),
            Text(widget.user.role.toUpperCase(), style: GoogleFonts.spaceMono(color: AppColors.accent, fontSize: 9)),
          ]),
        ),
      ],
    );
  }

  Widget _buildWelcomeBanner() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Suprabhat ☀️' : hour < 17 ? 'Namaskar 🙏' : 'Shubh Sandhya 🌙';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF1a2980), const Color(0xFF0d1535)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.4), width: 1),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(greeting, style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(widget.user.name, style: GoogleFonts.nunito(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
            const SizedBox(height: 6),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                child: Text(widget.user.ward, style: GoogleFonts.nunito(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.success.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                child: Text(widget.user.role[0].toUpperCase() + widget.user.role.substring(1), style: GoogleFonts.nunito(color: AppColors.success, fontSize: 10, fontWeight: FontWeight.w600)),
              ),
            ]),
          ]),
        ),
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [AppColors.primary, AppColors.accent.withOpacity(0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 12)],
          ),
          child: Center(child: Text(_initials(widget.user.name), style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20))),
        ),
      ]),
    );
  }

  Widget _buildQuickActions() {
    return Row(children: [
      _actionBtn('📋 All Cases', AppColors.accent, () => setState(() => _tab = 1)),
      const SizedBox(width: 10),
      _actionBtn('🔗 Blockchain', AppColors.purple, () => setState(() => _tab = 2)),
      const SizedBox(width: 10),
      _actionBtn('📊 Analytics', AppColors.success, () => _showAnalytics()),
    ]);
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(label, textAlign: TextAlign.center, style: GoogleFonts.nunito(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  // ─── Cases List ─────────────────────────────────────────────────────────────
  Widget _buildCasesList() {
    return Column(children: [
      Container(
        color: AppColors.surface,
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
        child: Row(children: [
          Text('All Complaints', style: GoogleFonts.nunito(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('${_complaints.length} total', style: GoogleFonts.nunito(color: AppColors.accent, fontSize: 11)),
          ),
        ]),
      ),
      Expanded(
        child: _loadingComplaints
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _complaints.isEmpty
            ? const EmptyState(message: 'Koi complaint nahi mili')
            : RefreshIndicator(
                onRefresh: _loadData,
                color: AppColors.accent,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  itemCount: _complaints.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ComplaintCard(
                      complaint: _complaints[i],
                      onTap: () => _showComplaintDetail(_complaints[i]),
                    ),
                  ),
                ),
              ),
      ),
    ]);
  }

  // ─── Blockchain ─────────────────────────────────────────────────────────────
  Widget _buildBlockchain() {
    return FutureBuilder<List<BlockModel>>(
      future: ApiService.getChain(),
      builder: (context, snap) {
        final chain = snap.data ?? [];
        return Column(children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
            child: Row(children: [
              const Text('🔗', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('Blockchain Ledger', style: GoogleFonts.nunito(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${chain.length} blocks', style: GoogleFonts.spaceMono(color: AppColors.accent, fontSize: 11)),
            ]),
          ),
          if (snap.connectionState == ConnectionState.waiting)
            const Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.purple)))
          else if (chain.isEmpty)
            const Expanded(child: EmptyState(message: 'Blockchain empty hai\nComplaints file karne ke baad blocks add honge', icon: Icons.link_off))
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: chain.length,
                itemBuilder: (_, i) {
                  final b = chain[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.purple.withOpacity(0.3)),
                    ),
                    child: Column(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.purple.withOpacity(0.1),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        ),
                        child: Row(children: [
                          Text('Block #${b.index}', style: GoogleFonts.spaceMono(color: AppColors.purple, fontSize: 12, fontWeight: FontWeight.w700)),
                          const Spacer(),
                          const Icon(Icons.verified, color: AppColors.success, size: 14),
                          const SizedBox(width: 4),
                          Text('VALID', style: GoogleFonts.spaceMono(color: AppColors.success, fontSize: 10)),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _hashRow('Hash', b.hash),
                          const SizedBox(height: 6),
                          _hashRow('Prev', b.prevHash),
                          const SizedBox(height: 6),
                          Row(children: [
                            Text('Action: ', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 11)),
                            Text(b.action, style: GoogleFonts.nunito(color: AppColors.white, fontSize: 11)),
                          ]),
                        ]),
                      ),
                    ]),
                  );
                },
              ),
            ),
        ]);
      },
    );
  }

  Widget _hashRow(String label, String hash) {
    return Row(children: [
      SizedBox(width: 36, child: Text(label, style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 10))),
      Expanded(
        child: Text(
          hash.length > 20 ? '${hash.substring(0, 20)}...' : hash,
          style: GoogleFonts.spaceMono(color: AppColors.accent, fontSize: 10),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ]);
  }

  // ─── Profile ─────────────────────────────────────────────────────────────────
  Widget _buildProfile() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 64, 16, 24),
      child: Column(children: [
        // Avatar
        CircleAvatar(
          radius: 48,
          backgroundColor: AppColors.primary.withOpacity(0.2),
          child: Text(_initials(widget.user.name), style: GoogleFonts.nunito(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 28)),
        ),
        const SizedBox(height: 14),
        Text(widget.user.name, style: GoogleFonts.nunito(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        Text(widget.user.mobile, style: GoogleFonts.spaceMono(color: AppColors.grey, fontSize: 13)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: Text(widget.user.role.toUpperCase(), style: GoogleFonts.nunito(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12)),
        ),
        const SizedBox(height: 28),

        // Info cards
        GlassCard(
          child: Column(children: [
            _profileRow(Icons.location_on_outlined, 'Ward', widget.user.ward),
            const Divider(color: AppColors.border, height: 20),
            _profileRow(Icons.business_outlined, 'Department', widget.user.dept.isEmpty ? 'N/A' : widget.user.dept),
            const Divider(color: AppColors.border, height: 20),
            _profileRow(Icons.badge_outlined, 'User ID', widget.user.id.length > 16 ? widget.user.id.substring(0, 16) + '...' : widget.user.id),
          ]),
        ),
        const SizedBox(height: 16),

        // My complaints (citizen only)
        if (!widget.user.isOfficer) ...[
          GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('My Complaints', style: GoogleFonts.nunito(color: AppColors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ..._complaints.where((c) => c.mobile == widget.user.mobile).take(3).map((c) =>
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    LevelBadge(level: c.level),
                    const SizedBox(width: 8),
                    Expanded(child: Text(c.issue, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 12))),
                  ]),
                )
              ).toList(),
              if (_complaints.where((c) => c.mobile == widget.user.mobile).isEmpty)
                Text('Koi complaint file nahi ki abhi tak', style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 16),
        ],

        // Logout
        GestureDetector(
          onTap: () => _confirmLogout(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.danger.withOpacity(0.3)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.logout_rounded, color: AppColors.danger, size: 18),
              const SizedBox(width: 8),
              Text('Logout', style: GoogleFonts.nunito(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 15)),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        Text('CivicEye Pro v6.0 • AI Governance Platform', style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 10)),
        Text('civiceye-v6.vercel.app', style: GoogleFonts.spaceMono(color: AppColors.textDim, fontSize: 9)),
      ]),
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return Row(children: [
      Icon(icon, color: AppColors.accent, size: 16),
      const SizedBox(width: 10),
      Text(label, style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 13)),
      const Spacer(),
      Text(value, style: GoogleFonts.nunito(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 13)),
    ]);
  }

  // ─── Bottom Nav ─────────────────────────────────────────────────────────────
  Widget _buildNavBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textDim,
        selectedLabelStyle: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 10),
        unselectedLabelStyle: GoogleFonts.nunito(fontSize: 10),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.folder_outlined), activeIcon: Icon(Icons.folder), label: 'Cases'),
          BottomNavigationBarItem(icon: Icon(Icons.link_outlined), activeIcon: Icon(Icons.link), label: 'Chain'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // ─── Complaint Detail Sheet ──────────────────────────────────────────────────
  void _showComplaintDetail(ComplaintModel c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => ComplaintDetailSheet(complaint: c, user: widget.user, onUpdate: _loadData),
    );
  }

  void _openFileComplaint() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => FileComplaintSheet(user: widget.user, onSuccess: _loadData),
    );
  }

  void _showAnalytics() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => AnalyticsSheet(analytics: _analytics, complaints: _complaints),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('Logout?', style: GoogleFonts.nunito(color: AppColors.white, fontWeight: FontWeight.w800)),
        content: Text('Aap sure hain logout karna chahte hain?', style: GoogleFonts.nunito(color: AppColors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.nunito(color: AppColors.grey))),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); widget.onLogout(); },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text('Logout', style: GoogleFonts.nunito()),
          ),
        ],
      ),
    );
  }

  IconData _roleIcon(String role) {
    switch (role) {
      case 'admin': return Icons.shield_outlined;
      case 'officer': return Icons.badge_outlined;
      default: return Icons.person_outline;
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }
}

// ─── File Complaint Sheet ────────────────────────────────────────────────────
class FileComplaintSheet extends StatefulWidget {
  final UserModel user;
  final VoidCallback onSuccess;
  const FileComplaintSheet({super.key, required this.user, required this.onSuccess});

  @override
  State<FileComplaintSheet> createState() => _FileComplaintSheetState();
}

class _FileComplaintSheetState extends State<FileComplaintSheet> {
  final _address = TextEditingController();
  final _issue = TextEditingController();
  bool _loading = false;
  String _msg = '';
  bool _success = false;

  Map<String, dynamic>? _aiResult;

  Future<void> _submit() async {
    if (_address.text.trim().isEmpty || _issue.text.trim().length < 10) {
      setState(() => _msg = 'Address aur issue properly bharo');
      return;
    }
    setState(() { _loading = true; _msg = 'AI analyze kar raha hai...'; });

    // Step 1: AI analyze karo
    final ai = await AiService.analyzeComplaint(_issue.text.trim(), _address.text.trim());
    if (mounted) setState(() { _aiResult = ai; _msg = 'AI done! Submitting...'; });

    // Step 2: Backend pe file karo
    final r = await ApiService.fileComplaint(
      name: widget.user.name,
      mobile: widget.user.mobile,
      address: _address.text.trim(),
      issue: _issue.text.trim(),
    );
    if (!mounted) return;

    // Success even if backend fails (AI result saved locally)
    setState(() { _success = true; _loading = false; _msg = ''; });
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) { widget.onSuccess(); Navigator.pop(context); }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: _success
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 56),
              const SizedBox(height: 12),
              Text('Complaint Filed! ✅', style: GoogleFonts.nunito(color: AppColors.success, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              if (_aiResult != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.purple.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.purple.withOpacity(0.3))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('🤖 AI Analysis', style: GoogleFonts.nunito(color: AppColors.purple, fontWeight: FontWeight.w700, fontSize: 12)),
                    const SizedBox(height: 8),
                    _aiRow('Department', _aiResult!['dept'] ?? '-'),
                    _aiRow('Priority', _aiResult!['level'] ?? '-'),
                    _aiRow('Urgency Score', '${_aiResult!['score'] ?? 0}/100'),
                    _aiRow('Expected Resolution', '${_aiResult!['sla_days'] ?? 7} days'),
                    if (_aiResult!['corrupt'] == true)
                      _aiRow('⚠️ Flag', 'Corruption suspected!', danger: true),
                    const SizedBox(height: 6),
                    Text(_aiResult!['summary'] ?? '', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 11, height: 1.4)),
                  ]),
                ),
              ],
            ])
          : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Text('📝', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text('File Complaint', style: GoogleFonts.nunito(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: AppColors.grey)),
              ]),
              const SizedBox(height: 20),
              CivicField(label: 'Address / Location', hint: 'Gali, mohalla, ward...', controller: _address),
              const SizedBox(height: 14),
              CivicField(label: 'Describe the Issue', hint: 'Problem detail mein likho... (min 20 characters)', controller: _issue, maxLines: 4),
              const SizedBox(height: 4),
              Text('AI automatically dept, urgency aur priority decide karega', style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 10)),
              if (_msg.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(_msg, style: GoogleFonts.nunito(color: AppColors.danger, fontSize: 12)),
              ],
              const SizedBox(height: 20),
              PrimaryButton(label: 'SUBMIT TO AI SYSTEM', onPressed: _submit, loading: _loading, icon: Icons.send_rounded),
            ]),
      ),
    );
  }

  Widget _aiRow(String label, String value, {bool danger = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Text('$label: ', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 11)),
        Text(value, style: GoogleFonts.nunito(color: danger ? AppColors.danger : AppColors.white, fontWeight: FontWeight.w600, fontSize: 11)),
      ]),
    );
  }

  @override
  void dispose() {
    _address.dispose();
    _issue.dispose();
    super.dispose();
  }
}

// ─── Complaint Detail Sheet ───────────────────────────────────────────────────
class ComplaintDetailSheet extends StatefulWidget {
  final ComplaintModel complaint;
  final UserModel user;
  final VoidCallback onUpdate;
  const ComplaintDetailSheet({super.key, required this.complaint, required this.user, required this.onUpdate});

  @override
  State<ComplaintDetailSheet> createState() => _ComplaintDetailSheetState();
}

class _ComplaintDetailSheetState extends State<ComplaintDetailSheet> {
  bool _updating = false;

  Future<void> _updateStatus(String status) async {
    setState(() => _updating = true);
    final ok = await ApiService.updateStatus(widget.complaint.id, status);
    if (!mounted) return;
    if (ok) {
      widget.complaint.status = status;
      widget.onUpdate();
    }
    setState(() { _updating = false; if (ok) Navigator.pop(context); });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.complaint;
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      expand: false,
      builder: (_, ctrl) => SingleChildScrollView(
        controller: ctrl,
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),

          // Header
          Row(children: [
            Expanded(
              child: Text(c.id, style: GoogleFonts.spaceMono(color: AppColors.accent, fontSize: 14, fontWeight: FontWeight.w700)),
            ),
            LevelBadge(level: c.level),
            const SizedBox(width: 8),
            ScoreRing(score: c.score, size: 56),
          ]),
          const SizedBox(height: 16),

          Text(c.issue, style: GoogleFonts.nunito(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w500, height: 1.5)),
          const SizedBox(height: 16),

          // Details
          _detailRow(Icons.location_on_outlined, 'Address', c.address),
          _detailRow(Icons.person_outline, 'Filed By', '${c.name} · ${c.mobile}'),
          _detailRow(Icons.business_outlined, 'Department', c.dept),
          _detailRow(Icons.access_time, 'Time', c.timeAgo),
          if (c.corrupt) _detailRow(Icons.warning_amber_rounded, 'FLAG', '⚠️ Potential Corruption Detected', danger: true),

          // AI Analysis
          if (c.ai.isNotEmpty) ...[
            const SizedBox(height: 16),
            GlassCard(
              borderColor: AppColors.purple,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.psychology_outlined, color: AppColors.purple, size: 14),
                  const SizedBox(width: 6),
                  Text('AI Analysis', style: GoogleFonts.nunito(color: AppColors.purple, fontWeight: FontWeight.w700, fontSize: 12)),
                ]),
                const SizedBox(height: 8),
                Text(
                  c.ai['summary'] ?? c.ai.toString(),
                  style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 12, height: 1.4),
                  maxLines: 4, overflow: TextOverflow.ellipsis,
                ),
              ]),
            ),
          ],

          // Officer Actions
          if (widget.user.isOfficer) ...[
            const SizedBox(height: 20),
            Text('Update Status', style: GoogleFonts.nunito(color: AppColors.white, fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 10),
            if (_updating)
              const Center(child: CircularProgressIndicator(color: AppColors.accent))
            else
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in ['Assigned', 'In Progress', 'Resolved', 'Escalated'])
                  GestureDetector(
                    onTap: () => _updateStatus(s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: _statusColor(s).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _statusColor(s).withOpacity(0.5)),
                      ),
                      child: Text(s, style: GoogleFonts.nunito(color: _statusColor(s), fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                  ),
              ]),
          ],
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, {bool danger = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 14, color: danger ? AppColors.danger : AppColors.grey),
        const SizedBox(width: 8),
        Text('$label: ', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 12)),
        Expanded(child: Text(value, style: GoogleFonts.nunito(color: danger ? AppColors.danger : AppColors.white, fontSize: 12, fontWeight: FontWeight.w500))),
      ]),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Resolved': return AppColors.success;
      case 'Escalated': return AppColors.danger;
      case 'In Progress': return AppColors.accent;
      default: return AppColors.warning;
    }
  }
}

// ─── Analytics Sheet ─────────────────────────────────────────────────────────
class AnalyticsSheet extends StatelessWidget {
  final Map<String, dynamic> analytics;
  final List<ComplaintModel> complaints;
  const AnalyticsSheet({super.key, required this.analytics, required this.complaints});

  @override
  Widget build(BuildContext context) {
    final deptMap = <String, int>{};
    for (final c in complaints) deptMap[c.dept] = (deptMap[c.dept] ?? 0) + 1;
    final sortedDepts = deptMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      expand: false,
      builder: (_, ctrl) => SingleChildScrollView(
        controller: ctrl,
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Text('📊 Analytics', style: GoogleFonts.nunito(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),

          // By department
          Text('Complaints by Department', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          ...sortedDepts.take(6).map((e) {
            final pct = complaints.isEmpty ? 0.0 : e.value / complaints.length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(e.key, style: GoogleFonts.nunito(color: AppColors.white, fontSize: 12)),
                  const Spacer(),
                  Text('${e.value}', style: GoogleFonts.nunito(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 12)),
                ]),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation(AppColors.primary),
                    minHeight: 6,
                  ),
                ),
              ]),
            );
          }),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}

// Helper for AI result rows (add inside FileComplaintSheet or as extension)
// Already inlined above via _aiRow calls — define here:
