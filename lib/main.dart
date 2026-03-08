import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/theme.dart';
import 'models/models.dart';
import 'services/auth_service.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const CivicEyeApp());
}

// Global key to restart app from anywhere
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class CivicEyeApp extends StatelessWidget {
  const CivicEyeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CivicEye Pro',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: buildTheme(),
      home: const SplashGate(),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<double> _scale;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _anim, curve: Curves.easeIn));
    _scale = Tween<double>(begin: 0.85, end: 1).animate(CurvedAnimation(parent: _anim, curve: Curves.elasticOut));
    _anim.forward();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(milliseconds: 1600));
    final user = await AuthService.getSession();
    if (!mounted) return;
    setState(() => _checking = false);
    if (user != null) {
      _goHome(user);
    }
  }

  void _goHome(UserModel user) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => HomeScreen(user: user, onLogout: _doLogout),
        transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  // Clean logout — clears session and restarts to login
  static Future<void> _doLogout() async {
    await AuthService.clearSession();
    // Full app restart — navigates to fresh AuthScreen
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => AuthScreen(
        onLogin: (user) async {
          await AuthService.saveSession(user);
          navigatorKey.currentState?.pushAndRemoveUntil(
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => HomeScreen(user: user, onLogout: _doLogout),
              transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
              transitionDuration: const Duration(milliseconds: 350),
            ),
            (route) => false,
          );
        },
      )),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_checking) {
      return AuthScreen(onLogin: (user) async {
        await AuthService.saveSession(user);
        _goHome(user);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [AppColors.primary.withOpacity(0.3), AppColors.accent.withOpacity(0.05)]),
                    border: Border.all(color: AppColors.accent.withOpacity(0.4), width: 2),
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 40)],
                  ),
                  child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 48))),
                ),
                const SizedBox(height: 24),
                Text('CivicEye Pro', style: _font(28, FontWeight.w800, AppColors.white)),
                const SizedBox(height: 6),
                Text('AI Civic Governance Platform', style: _font(13, FontWeight.w400, AppColors.grey)),
                const SizedBox(height: 6),
                Text('v6.0 · Hackathon Edition', style: _font(11, FontWeight.w500, AppColors.accent)),
                const SizedBox(height: 48),
                SizedBox(
                  width: 160,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation(AppColors.primary),
                      minHeight: 3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TextStyle _font(double size, FontWeight w, Color c) =>
      TextStyle(fontFamily: 'Nunito', fontSize: size, fontWeight: w, color: c);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }
}
