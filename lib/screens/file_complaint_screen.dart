import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../services/api_service.dart';
import '../services/api_service.dart';

class FileComplaintScreen extends StatefulWidget {
  final UserModel user;
  final Function(ComplaintModel) onSubmit;

  final String? token;
  const FileComplaintScreen({super.key, required this.user, required this.onSubmit, this.token});

  @override
  State<FileComplaintScreen> createState() => _FileComplaintScreenState();
}

class _FileComplaintScreenState extends State<FileComplaintScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _wardCtrl  = TextEditingController();
  String _category = '';
  bool _submitting = false;
  bool _submitted = false;
  ComplaintModel? _result;

  String _classifyAI(String text) {
    final t = text.toLowerCase();
    final scores = <String, int>{
      'Road':        ['sadak','pothole','road','gaddha','crack','toot'].where((k) => t.contains(k)).length,
      'Water':       ['paani','water','pipe','leak','supply','nal'].where((k) => t.contains(k)).length,
      'Electricity': ['bijli','light','electricity','power','wire','current'].where((k) => t.contains(k)).length,
      'Sanitation':  ['garbage','kachra','drain','naali','sewage','dustbin'].where((k) => t.contains(k)).length,
      'Corruption':  ['rishwat','bribe','ghoos','corrupt','dalali'].where((k) => t.contains(k)).length,
      'Parks':       ['park','garden','swing','jhula','green'].where((k) => t.contains(k)).length,
      'Health':      ['hospital','doctor','medicine','health','clinic'].where((k) => t.contains(k)).length,
      'Noise':       ['noise','awaaz','loud','dhol','dj','music'].where((k) => t.contains(k)).length,
    };
    final best = scores.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return best.value > 0 ? best.key : (_category.isNotEmpty ? _category : 'Road');
  }

  int _calcScore(String category, String desc) {
    final base = {'Road': 60, 'Water': 65, 'Electricity': 70, 'Corruption': 90, 'Sanitation': 55, 'Health': 75, 'Parks': 45, 'Noise': 50};
    int score = base[category] ?? 55;
    final d = desc.toLowerCase();
    for (final w in ['urgent','emergency','jaldi','turant','immediately','bahut']) {
      if (d.contains(w)) score += 8;
    }
    if (category == 'Corruption') score = 95;
    if (desc.length > 200) score += 5;
    return min(score, 100);
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty) { _snack('Complaint title enter karein'); return; }
    if (_descCtrl.text.trim().isEmpty)  { _snack('Samasya ka vivaran enter karein'); return; }
    if (_category.isEmpty)              { _snack('Category chunein'); return; }

    setState(() => _submitting = true);

    final cat   = _classifyAI(_descCtrl.text);
    final score = _calcScore(cat, _descCtrl.text);
    final officers = ['Sh. Ramesh Sharma', 'Smt. Priya Meena', 'Sh. Anil Verma'];
    final sla = score >= 85 ? '4 hrs' : score >= 70 ? '24 hrs' : score >= 55 ? '72 hrs' : '168 hrs';
    final id = 'CEP${100000 + Random().nextInt(900000)}';

    final complaint = ComplaintModel(
      id: id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: cat,
      ward: _wardCtrl.text.isEmpty ? widget.user.ward : _wardCtrl.text.trim(),
      status: ComplaintStatus.pending,
      aiScore: score,
      citizenName: widget.user.name,
      citizenMobile: widget.user.mobile,
      officer: officers[Random().nextInt(officers.length)],
      createdAt: DateTime.now(),
      corruptFlag: cat == 'Corruption',
      sla: sla,
    );

    // Try backend submit
    final res = await ApiService.submitComplaint(
      title: complaint.title, description: complaint.description,
      category: complaint.category, ward: complaint.ward,
      citizenName: complaint.citizenName, citizenMobile: complaint.citizenMobile,
      aiScore: complaint.aiScore, officer: complaint.officer, sla: complaint.sla,
      token: widget.user.token,
    );
    final finalComplaint = res['ok'] == true ? res['complaint'] as ComplaintModel : complaint;
    widget.onSubmit(finalComplaint);
    setState(() { _submitting = false; _submitted = true; _result = finalComplaint; });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating));
  }

  void _reset() => setState(() { _submitted = false; _result = null; _titleCtrl.clear(); _descCtrl.clear(); _wardCtrl.clear(); _category = ''; });

  @override
  Widget build(BuildContext context) {
    if (_submitted && _result != null) return _buildSuccess();
    return Column(children: [
      GovHeader(title: L.fileComplaint, subtitle: 'Apni samasya darj karein'),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Title
          _Label('Samasya ka Sheersh (Title) *'),
          const SizedBox(height: 6),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(hintText: 'e.g. Meri gali mein sadak toot gayi hai'),
          ),
          const SizedBox(height: 16),

          // Category
          _Label('${L.selectCategory} *'),
          const SizedBox(height: 8),
          CategorySelector(selected: _category, onSelect: (c) => setState(() => _category = c)),
          const SizedBox(height: 16),

          // Description
          _Label('Vivaran (Description) *'),
          const SizedBox(height: 6),
          TextField(
            controller: _descCtrl,
            maxLines: 4,
            decoration: InputDecoration(hintText: L.describeIssue, alignLabelWithHint: true),
          ),
          const SizedBox(height: 16),

          // Ward
          _Label('${L.ward} / Area'),
          const SizedBox(height: 6),
          TextField(
            controller: _wardCtrl,
            decoration: InputDecoration(hintText: widget.user.ward, prefixIcon: const Icon(Icons.location_on_outlined, size: 20)),
          ),
          const SizedBox(height: 20),

          // AI note
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primary.withOpacity(0.15)),
            ),
            child: Row(children: [
              const Text('🤖', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'AI automatic category detect karega aur ek urgency score assign karega',
                style: GoogleFonts.notoSans(fontSize: 11, color: AppColors.textMid),
              )),
            ]),
          ),
          const SizedBox(height: 20),
          GovButton(label: L.submit, onPressed: _submit, loading: _submitting, icon: Icons.send_outlined),
          const SizedBox(height: 30),
        ]),
      )),
    ]);
  }

  Widget _buildSuccess() {
    final c = _result!;
    return Column(children: [
      GovHeader(title: 'Shikayat Darj Hui!', subtitle: c.id),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const SizedBox(height: 20),
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: AppColors.success.withOpacity(0.3), width: 2)),
            child: const Icon(Icons.check_circle, color: AppColors.success, size: 40),
          ),
          const SizedBox(height: 16),
          Text('Aapki shikayat safaltapurvak darj ho gayi!', style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text), textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text('Complaint ID: ${c.id}', style: GoogleFonts.notoSans(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 24),

          // AI Result card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Column(children: [
              Row(children: [
                const Text('🤖', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text('AI Analysis Report', style: GoogleFonts.notoSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.text)),
              ]),
              const Divider(height: 20),
              _resultRow('Category', '${c.categoryEmoji} ${c.category}', AppColors.primary),
              _resultRow('AI Score', '${c.aiScore}/100', c.aiScore >= 85 ? AppColors.danger : c.aiScore >= 70 ? AppColors.warning : AppColors.success),
              _resultRow('SLA Deadline', c.sla, AppColors.warning),
              _resultRow('Assigned Officer', c.officer, AppColors.primary),
              _resultRow('Status', c.statusLabel, c.statusColor),
              if (c.corruptFlag) ...[
                const Divider(height: 16),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.06), borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    const Icon(Icons.warning_amber, color: AppColors.danger, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Corruption complaint flagged! Vigilance department ko bheja gaya.', style: GoogleFonts.notoSans(fontSize: 11, color: AppColors.danger))),
                  ]),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 20),
          GovButton(label: 'Nayi Shikayat Darj Karein', onPressed: _reset, icon: Icons.add_circle_outline, outlined: true),
          const SizedBox(height: 12),
        ]),
      )),
    ]);
  }

  Widget _resultRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Text(label, style: GoogleFonts.notoSans(fontSize: 12, color: AppColors.textMid)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
          child: Text(value, style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ),
      ]),
    );
  }

  @override
  void dispose() { _titleCtrl.dispose(); _descCtrl.dispose(); _wardCtrl.dispose(); super.dispose(); }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Text(text, style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMid));
}
