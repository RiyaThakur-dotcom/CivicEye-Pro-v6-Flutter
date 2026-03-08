import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;
  final VoidCallback onLogout;
  final VoidCallback onLanguageToggle;

  const ProfileScreen({super.key, required this.user, required this.onLogout, required this.onLanguageToggle});

  @override
  Widget build(BuildContext context) {
    final roleLabel = user.role == UserRole.admin ? 'Admin' : user.role == UserRole.officer ? 'Officer' : 'Citizen';
    final roleColor = user.role == UserRole.admin ? AppColors.danger : user.role == UserRole.officer ? AppColors.warning : AppColors.primary;
    final roleIcon  = user.role == UserRole.admin ? '👑' : user.role == UserRole.officer ? '👮' : '🧑';

    return Column(children: [
      GovHeader(title: L.profile, subtitle: 'Account & Settings'),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Avatar card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.govGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                ),
                child: Center(child: Text(roleIcon, style: const TextStyle(fontSize: 32))),
              ),
              const SizedBox(height: 12),
              Text(user.name, style: GoogleFonts.notoSans(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              Text('+91 ${user.mobile}', style: GoogleFonts.notoSans(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: roleColor.withOpacity(0.3), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.3))),
                  child: Text(roleLabel, style: GoogleFonts.notoSans(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                  child: Text(user.ward, style: GoogleFonts.notoSans(color: Colors.white, fontSize: 11)),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // Settings
          _Section(title: 'Settings', items: [
            _Item(
              icon: Icons.language,
              label: 'Language / भाषा',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(L.isHindi ? 'हिंदी' : 'English', style: GoogleFonts.notoSans(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              onTap: onLanguageToggle,
            ),
            _Item(icon: Icons.notifications_outlined, label: 'Notifications', trailing: const _Toggle(value: true), onTap: () {}),
            _Item(icon: Icons.lock_outline, label: 'Privacy & Security', onTap: () {}),
          ]),
          const SizedBox(height: 14),

          _Section(title: 'About', items: [
            _Item(icon: Icons.info_outline, label: 'About CivicEye Pro', onTap: () => _showAbout(context)),
            _Item(icon: Icons.help_outline, label: 'Help & Support', onTap: () {}),
            _Item(icon: Icons.star_outline, label: 'Rate this App', onTap: () {}),
          ]),
          const SizedBox(height: 14),

          // App info
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              const Text('👁', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('CivicEye Pro v6.0', style: GoogleFonts.notoSans(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text)),
                Text('AI + Blockchain Civic Governance', style: GoogleFonts.notoSans(fontSize: 11, color: AppColors.textLight)),
                Text('civiceye-v6.vercel.app', style: GoogleFonts.notoSans(fontSize: 10, color: AppColors.primary)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          // Logout
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              icon: const Icon(Icons.logout, color: AppColors.danger, size: 18),
              label: Text(L.logout, style: GoogleFonts.notoSans(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 14)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.danger, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      )),
    ]);
  }

  void _showAbout(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('👁', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 8),
        Text('CivicEye Pro v6.0', style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text)),
        const SizedBox(height: 4),
        Text('"Aapki Awaaz, Sarkar Tak"', style: GoogleFonts.notoSans(fontSize: 12, color: AppColors.textMid, fontStyle: FontStyle.italic)),
        const SizedBox(height: 16),
        Text('AI + Blockchain powered civic governance platform jo citizens ko government se directly connect karta hai.',
          style: GoogleFonts.notoSans(fontSize: 12, color: AppColors.textMid, height: 1.5), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text('Hackathon 2026 · Team CivicEye', style: GoogleFonts.notoSans(fontSize: 11, color: AppColors.textLight)),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('OK', style: GoogleFonts.notoSans(color: AppColors.primary, fontWeight: FontWeight.w700)))],
    ));
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<_Item> items;
  const _Section({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title, style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMid, letterSpacing: 0.5)),
      ),
      Container(
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
        child: Column(children: items.asMap().entries.map((e) {
          final i = e.key; final item = e.value;
          return Column(children: [
            if (i > 0) const Divider(height: 1, indent: 52),
            ListTile(
              leading: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
                child: Icon(item.icon, size: 18, color: AppColors.primary),
              ),
              title: Text(item.label, style: GoogleFonts.notoSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.text)),
              trailing: item.trailing ?? const Icon(Icons.chevron_right, color: AppColors.textLight, size: 18),
              onTap: item.onTap,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              dense: true,
            ),
          ]);
        }).toList()),
      ),
    ]);
  }
}

class _Item {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _Item({required this.icon, required this.label, this.trailing, this.onTap});
}

class _Toggle extends StatelessWidget {
  final bool value;
  const _Toggle({required this.value});

  @override
  Widget build(BuildContext context) {
    return Switch(value: value, onChanged: (_) {}, activeColor: AppColors.primary, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap);
  }
}
