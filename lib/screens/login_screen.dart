import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  final Function(UserModel) onLogin;
  const LoginScreen({super.key, required this.onLogin});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _mCtrl = TextEditingController(); // mobile
  final _pCtrl = TextEditingController(); // password
  final _nCtrl = TextEditingController(); // name (signup)
  final _wCtrl = TextEditingController(); // ward (signup)
  final _cp    = TextEditingController(); // confirm password
  final _oCtrl = TextEditingController(); // otp
  bool _otpSent = false, _loading = false, _obscure = true;
  String _err = '', _otp = '', _mode = 'login';
  int _timer = 0;

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); _tab.addListener(() => setState(() { _mode = _tab.index == 0 ? 'login' : 'signup'; _err = ''; _otpSent = false; })); }

  void _startTimer() { setState(() => _timer = 60); Future.doWhile(() async { await Future.delayed(const Duration(seconds: 1)); if (!mounted) return false; setState(() => _timer--); return _timer > 0; }); }

  Future<void> _sendOTP() async {
    if (_mCtrl.text.trim().length != 10) { setState(() => _err = 'Valid 10-digit mobile enter karein'); return; }
    if (_pCtrl.text.isEmpty) { setState(() => _err = 'Password enter karein'); return; }
    if (_mode == 'signup') {
      if (_nCtrl.text.trim().isEmpty) { setState(() => _err = 'Apna naam enter karein'); return; }
      if (_pCtrl.text != _cp.text) { setState(() => _err = 'Passwords match nahi karte'); return; }
      if (_pCtrl.text.length < 6) { setState(() => _err = 'Password min 6 characters'); return; }
    }
    setState(() { _loading = true; _err = ''; });
    await Future.delayed(const Duration(milliseconds: 500));
    final otp = AuthService.generateOTP(_mCtrl.text.trim());
    setState(() { _otp = otp; _otpSent = true; _loading = false; });
    _startTimer();
  }

  Future<void> _verify() async {
    if (!AuthService.verifyOTP(_mCtrl.text.trim(), _oCtrl.text.trim())) {
      setState(() => _err = 'Galat OTP! Upar dikhaya hua OTP enter karein.'); return;
    }
    setState(() { _loading = true; _err = ''; });

    Map<String, dynamic> result;
    if (_mode == 'login') {
      result = await ApiService.login(_mCtrl.text.trim(), _pCtrl.text);
    } else {
      result = await ApiService.register(_nCtrl.text.trim(), _mCtrl.text.trim(), _pCtrl.text, _wCtrl.text.isEmpty ? 'Ward 1' : _wCtrl.text.trim());
    }

    if (result['ok'] == true) {
      await AuthService.saveSession(result['user'] as UserModel);
      if (mounted) widget.onLogin(result['user'] as UserModel);
    } else {
      setState(() { _err = result['msg'] ?? 'Failed. Try again.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        // Header
        Container(
          decoration: const BoxDecoration(gradient: AppColors.govGradient),
          child: SafeArea(bottom: false, child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: AppColors.primaryDark,
              child: Row(children: [
                const Text('🇮🇳', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 8),
                Expanded(child: Text(L.govIndia, style: GoogleFonts.notoSans(color: Colors.white70, fontSize: 10))),
                GestureDetector(
                  onTap: () => setState(() => L.isHindi = !L.isHindi),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                    child: Text(L.isHindi ? 'EN' : 'हि', style: GoogleFonts.notoSans(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
                ),
              ]),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(24, 20, 24, 24), child: Column(children: [
              Container(width: 68, height: 68,
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.4), width: 2)),
                child: const Center(child: Text('👁', style: TextStyle(fontSize: 30)))),
              const SizedBox(height: 10),
              Text(L.appName, style: GoogleFonts.notoSans(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              Text(L.tagline, style: GoogleFonts.notoSans(color: Colors.white70, fontSize: 11)),
              const SizedBox(height: 14),
              if (!_otpSent) TabBar(
                controller: _tab,
                indicator: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                dividerColor: Colors.transparent,
                labelStyle: GoogleFonts.notoSans(fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelStyle: GoogleFonts.notoSans(fontSize: 13),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                tabs: [Tab(text: L.login), Tab(text: L.signup)],
              ),
            ])),
          ])),
        ),

        // Form
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _otpSent ? _buildOTP() : TabBarView(
            controller: _tab,
            children: [_buildLogin(), _buildSignup()],
          ),
        )),
      ]),
    );
  }

  Widget _buildLogin() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 4),
    _lbl('Mobile Number'), const SizedBox(height: 6),
    TextField(controller: _mCtrl, keyboardType: TextInputType.phone, maxLength: 10, onSubmitted: (_) => _sendOTP(),
      decoration: const InputDecoration(counterText: '', prefixIcon: Icon(Icons.phone_outlined, size: 20), hintText: '10-digit mobile')),
    const SizedBox(height: 14),
    _lbl('Password'), const SizedBox(height: 6),
    TextField(controller: _pCtrl, obscureText: _obscure, onSubmitted: (_) => _sendOTP(),
      decoration: InputDecoration(hintText: 'Password', prefixIcon: const Icon(Icons.lock_outline, size: 20),
        suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20), onPressed: () => setState(() => _obscure = !_obscure)))),
    const SizedBox(height: 20),
    GovButton(label: L.sendOtp, onPressed: _sendOTP, loading: _loading, icon: Icons.send_outlined),
    const SizedBox(height: 20),
    _demoBox(),
  ]);

  Widget _buildSignup() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 4),
    _lbl('Poora Naam *'), const SizedBox(height: 6),
    TextField(controller: _nCtrl, decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline, size: 20), hintText: 'Apna poora naam')),
    const SizedBox(height: 12),
    _lbl('Mobile Number *'), const SizedBox(height: 6),
    TextField(controller: _mCtrl, keyboardType: TextInputType.phone, maxLength: 10,
      decoration: const InputDecoration(counterText: '', prefixIcon: Icon(Icons.phone_outlined, size: 20), hintText: '10-digit mobile')),
    const SizedBox(height: 12),
    _lbl('Ward / Area'), const SizedBox(height: 6),
    TextField(controller: _wCtrl, decoration: const InputDecoration(prefixIcon: Icon(Icons.location_on_outlined, size: 20), hintText: 'Ward 1, 2, 3...')),
    const SizedBox(height: 12),
    _lbl('Password *'), const SizedBox(height: 6),
    TextField(controller: _pCtrl, obscureText: _obscure,
      decoration: InputDecoration(hintText: 'Min 6 characters', prefixIcon: const Icon(Icons.lock_outline, size: 20),
        suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20), onPressed: () => setState(() => _obscure = !_obscure)))),
    const SizedBox(height: 12),
    _lbl('Confirm Password *'), const SizedBox(height: 6),
    TextField(controller: _cp, obscureText: true, onSubmitted: (_) => _sendOTP(),
      decoration: const InputDecoration(hintText: 'Same password dobara', prefixIcon: Icon(Icons.lock_outline, size: 20))),
    const SizedBox(height: 20),
    GovButton(label: L.sendOtp, onPressed: _sendOTP, loading: _loading, icon: Icons.send_outlined),
  ]);

  Widget _buildOTP() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      IconButton(onPressed: () => setState(() { _otpSent = false; _err = ''; _oCtrl.clear(); }), icon: const Icon(Icons.arrow_back_ios, size: 18)),
      Text('OTP Verification', style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text)),
    ]),
    const SizedBox(height: 4),
    Text('+91 ${_mCtrl.text}', style: GoogleFonts.notoSans(fontSize: 12, color: AppColors.textLight)),
    const SizedBox(height: 20),
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.success.withOpacity(0.06), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.success.withOpacity(0.3))),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.key, color: AppColors.success, size: 20)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Aapka OTP', style: GoogleFonts.notoSans(fontSize: 11, color: AppColors.textLight)),
          Text(_otp, style: GoogleFonts.notoSans(fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.success, letterSpacing: 8)),
        ]),
      ]),
    ),
    const SizedBox(height: 20),
    _lbl('OTP Enter Karein'), const SizedBox(height: 6),
    TextField(
      controller: _oCtrl, keyboardType: TextInputType.number, maxLength: 6,
      textAlign: TextAlign.center, onSubmitted: (_) => _verify(),
      style: GoogleFonts.notoSans(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 10),
      decoration: const InputDecoration(counterText: '', hintText: '• • • • • •'),
    ),
    const SizedBox(height: 20),
    GovButton(label: L.verify, onPressed: _verify, loading: _loading, icon: Icons.verified_outlined, color: AppColors.success),
    const SizedBox(height: 10),
    Center(child: _timer > 0
      ? Text('Resend OTP in $_timer sec', style: GoogleFonts.notoSans(fontSize: 11, color: AppColors.textLight))
      : TextButton(onPressed: _sendOTP, child: Text('OTP Dubara Bhejein', style: GoogleFonts.notoSans(color: AppColors.primary, fontWeight: FontWeight.w600)))),
    if (_err.isNotEmpty) ...[
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.06), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.danger.withOpacity(0.3))),
        child: Row(children: [const Icon(Icons.error_outline, color: AppColors.danger, size: 16), const SizedBox(width: 8), Expanded(child: Text(_err, style: GoogleFonts.notoSans(color: AppColors.danger, fontSize: 12)))])),
    ],
  ]);

  Widget _demoBox() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.info.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.info.withOpacity(0.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Icon(Icons.info_outline, color: AppColors.info, size: 14), const SizedBox(width: 6), Text('Demo Credentials — Tap to fill', style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.info))]),
      const SizedBox(height: 10),
      ...[
        {'role': '👑 Admin',   'm': '8888888888', 'p': 'admin@123'},
        {'role': '👮 Officer', 'm': '9999999999', 'p': 'officer@123'},
        {'role': '🧑 Citizen', 'm': '7777777777', 'p': 'citizen@123'},
      ].map((d) => GestureDetector(
        onTap: () { _mCtrl.text = d['m']!; _pCtrl.text = d['p']!; setState(() { _err = ''; _otpSent = false; }); },
        child: Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            Text(d['role']!, style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text)),
            const Spacer(),
            Text('${d['m']} / ${d['p']}', style: GoogleFonts.notoSans(fontSize: 10, color: AppColors.textLight)),
            const SizedBox(width: 4),
            const Icon(Icons.touch_app_outlined, size: 14, color: AppColors.primary),
          ])),
      )),
    ]),
  );

  Widget _lbl(String t) => Text(t, style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMid));

  @override
  void dispose() { _tab.dispose(); _mCtrl.dispose(); _pCtrl.dispose(); _nCtrl.dispose(); _wCtrl.dispose(); _cp.dispose(); _oCtrl.dispose(); super.dispose(); }
}
