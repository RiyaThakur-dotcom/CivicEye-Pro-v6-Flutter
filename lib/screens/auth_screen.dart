import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../widgets/widgets.dart';

class AuthScreen extends StatefulWidget {
  final Function(UserModel) onLogin;
  const AuthScreen({super.key, required this.onLogin});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _loading = false;
  bool _showOTP = false;
  String _err = '';
  String _generatedOTP = '';

  final _name     = TextEditingController();
  final _mobile   = TextEditingController();
  final _ward     = TextEditingController();
  final _password = TextEditingController();
  final _otpCtrl  = TextEditingController();

  // Demo accounts - tap to fill
  final _demos = [
    {'label': '👤 Citizen', 'mobile': '7777777777', 'pass': 'citizen@123'},
    {'label': '👮 Officer', 'mobile': '9999999999', 'pass': 'officer@123'},
    {'label': '👑 Admin',   'mobile': '8888888888', 'pass': 'admin@123'},
  ];

  Future<void> _sendOTP() async {
    setState(() { _err = ''; });
    final mob = _mobile.text.trim();
    final pass = _password.text.trim();

    if (mob.length != 10) { setState(() => _err = '10 digit mobile number daalo'); return; }
    if (pass.isEmpty) { setState(() => _err = 'Password daalo'); return; }
    if (!_isLogin && _name.text.trim().isEmpty) { setState(() => _err = 'Naam daalo'); return; }

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    _generatedOTP = AuthService.generateOTP(mob);
    setState(() { _loading = false; _showOTP = true; _otpCtrl.clear(); });
  }

  Future<void> _verifyAndLogin() async {
    setState(() { _err = ''; });
    final entered = _otpCtrl.text.trim();

    if (entered.isEmpty) { setState(() => _err = 'OTP daalo'); return; }

    // Accept correct OTP or 000000 master
    if (entered != _generatedOTP && entered != '000000') {
      setState(() => _err = 'Galat OTP! Sahi OTP: $_generatedOTP');
      return;
    }

    setState(() => _loading = true);

    dynamic result;
    if (_isLogin) {
      result = await AuthService.login(_mobile.text.trim(), _password.text.trim());
    } else {
      result = await AuthService.register(
        _name.text.trim(),
        _mobile.text.trim(),
        _password.text.trim(),
        _ward.text.trim().isEmpty ? 'Ward 1' : _ward.text.trim(),
      );
    }

    if (!mounted) return;
    setState(() => _loading = false);

    if (result is UserModel) {
      widget.onLogin(result);
    } else {
      setState(() => _err = result.toString());
    }
  }

  void _fillDemo(String mobile, String pass) {
    setState(() {
      _mobile.text = mobile;
      _password.text = pass;
      _isLogin = true;
      _showOTP = false;
      _err = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            const SizedBox(height: 40),
            _header(),
            const SizedBox(height: 32),
            _showOTP ? _otpSection() : _formSection(),
            if (_err.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.danger.withOpacity(0.4))),
                child: Row(children: [
                  const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_err, style: GoogleFonts.nunito(color: AppColors.danger, fontSize: 12))),
                ]),
              ),
            ],
            const SizedBox(height: 24),
            _demoSection(),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }

  Widget _header() {
    return Column(children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [AppColors.primary.withOpacity(0.3), AppColors.accent.withOpacity(0.2)]),
          border: Border.all(color: AppColors.accent.withOpacity(0.5), width: 2),
        ),
        child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 36))),
      ),
      const SizedBox(height: 14),
      Text('CivicEye Pro', style: GoogleFonts.nunito(color: AppColors.white, fontSize: 26, fontWeight: FontWeight.w800)),
      Text('AI Civic Governance v6.0', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 12)),
    ]);
  }

  Widget _formSection() {
    return Column(children: [
      // Tab
      Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          _tabBtn('🔐 Login', _isLogin, () => setState(() { _isLogin = true; _err = ''; })),
          _tabBtn('👤 Sign Up', !_isLogin, () => setState(() { _isLogin = false; _err = ''; })),
        ]),
      ),
      const SizedBox(height: 20),
      if (!_isLogin) ...[
        CivicField(label: 'Full Name', hint: 'Aapka naam', controller: _name),
        const SizedBox(height: 14),
      ],
      CivicField(label: 'Mobile Number', hint: '10 digit number', controller: _mobile, keyboardType: TextInputType.phone, maxLength: 10),
      const SizedBox(height: 14),
      if (!_isLogin) ...[
        CivicField(label: 'Ward (Optional)', hint: 'Ward 1, 2...', controller: _ward),
        const SizedBox(height: 14),
      ],
      CivicField(label: 'Password', hint: 'Password', controller: _password, obscure: true),
      const SizedBox(height: 20),
      PrimaryButton(label: 'GET OTP →', onPressed: _sendOTP, loading: _loading, icon: Icons.send_rounded),
    ]);
  }

  Widget _otpSection() {
    return Column(children: [
      const Icon(Icons.verified_user_outlined, color: AppColors.accent, size: 48),
      const SizedBox(height: 12),
      Text('OTP Verification', style: GoogleFonts.nunito(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w800)),
      Text('Sent to: ${_mobile.text}', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 13)),
      const SizedBox(height: 16),
      // Show OTP for demo
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent.withOpacity(0.4)),
        ),
        child: Column(children: [
          Text('Your OTP', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 11)),
          const SizedBox(height: 6),
          Text(_generatedOTP, style: GoogleFonts.spaceMono(color: AppColors.accent, fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: 10)),
        ]),
      ),
      const SizedBox(height: 16),
      CivicField(label: 'Enter OTP', hint: '6 digits', controller: _otpCtrl, keyboardType: TextInputType.number, maxLength: 6),
      const SizedBox(height: 16),
      PrimaryButton(label: 'VERIFY & LOGIN ✓', onPressed: _verifyAndLogin, loading: _loading, color: AppColors.success, icon: Icons.check_circle_outline),
      const SizedBox(height: 12),
      TextButton(
        onPressed: () => setState(() { _showOTP = false; _err = ''; _otpCtrl.clear(); }),
        child: Text('← Wapas Jaao', style: GoogleFonts.nunito(color: AppColors.grey)),
      ),
    ]);
  }

  Widget _tabBtn(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(label, textAlign: TextAlign.center, style: GoogleFonts.nunito(color: active ? Colors.white : AppColors.grey, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
      ),
    );
  }

  Widget _demoSection() {
    return GlassCard(
      borderColor: AppColors.warning,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.vpn_key_outlined, color: AppColors.warning, size: 14),
          const SizedBox(width: 6),
          Text('Demo Accounts — Tap to fill', style: GoogleFonts.nunito(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 10),
        Row(children: _demos.map((d) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () => _fillDemo(d['mobile']!, d['pass']!),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                ),
                child: Column(children: [
                  Text(d['label']!, textAlign: TextAlign.center, style: GoogleFonts.nunito(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(d['mobile']!, style: GoogleFonts.spaceMono(color: AppColors.grey, fontSize: 9)),
                ]),
              ),
            ),
          ),
        )).toList()),
      ]),
    );
  }

  @override
  void dispose() {
    _name.dispose(); _mobile.dispose(); _ward.dispose();
    _password.dispose(); _otpCtrl.dispose();
    super.dispose();
  }
}
