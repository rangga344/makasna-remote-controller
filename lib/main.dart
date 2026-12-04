import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/design_system.dart';
import 'core/theme.dart';
import 'providers/gateway_provider.dart';
import 'providers/recorder_provider.dart';
import 'screens/home_navigation_screen.dart';
import 'screens/welcome_server_screen.dart';
import 'services/preferences_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Force dark system navigation bar styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: MakasnaTheme.panel,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GatewayProvider()),
        ChangeNotifierProvider(create: (_) => RecorderProvider()),
      ],
      child: const MakasnaRemoteApp(),
    ),
  );
}

class MakasnaRemoteApp extends StatelessWidget {
  const MakasnaRemoteApp({Key? key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MAKASNA GATEWAY REMOTE',
      debugShowCheckedModeBanner: false,
      theme: MakasnaTheme.themeData,
      home: const AppLauncher(),
    );
  }
}

/// Splash / session resolver: restores a cached server session, shows
/// exactly what it is doing, and never leaves the user on a dead spinner —
/// any failure lands on a clear error state with a retry action.
class AppLauncher extends StatefulWidget {
  const AppLauncher({Key? key});

  @override
  State<AppLauncher> createState() => _AppLauncherState();
}

class _AppLauncherState extends State<AppLauncher>
    with SingleTickerProviderStateMixin {
  final PreferencesService _prefs = PreferencesService();
  late final AnimationController _anim;
  late final Animation<double> _logoScale;
  late final Animation<double> _fade;

  String _status = 'Memeriksa sesi tersimpan…';
  String? _error;
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _logoScale = Tween<double>(begin: 0.85, end: 1).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeOutBack),
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeIn),
    );
    _anim.forward();
    _checkSavedSession();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _setStatus(String status) {
    if (mounted) setState(() => _status = status);
  }

  Future<void> _checkSavedSession() async {
    setState(() {
      _error = null;
      _status = 'Memeriksa sesi tersimpan…';
    });
    // Let the logo animation breathe before resolving.
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted || _navigating) return;

    try {
      final hasSession = await _prefs
          .hasCachedValidSession()
          .timeout(const Duration(seconds: 5));
      if (!mounted || _navigating) return;

      if (hasSession) {
        _setStatus('Memuat konfigurasi server…');
        final config = await _prefs.loadServerConfig();
        if (mounted && config.hasValidHost) {
          _setStatus('Menghubungkan ke ${config.cleanHost}…');
          final gateway = context.read<GatewayProvider>();
          await gateway.updateConfig(config);
          _goTo(const HomeNavigationScreen());
          return;
        }
      }
      _goTo(const WelcomeServerScreen());
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'Sesi tersimpan tidak dapat dibaca (${e.toString().split(':').first}). '
            'Kamu tetap bisa masuk manual — tidak ada data yang hilang.';
        _status = 'Gagal memeriksa sesi';
      });
    }
  }

  void _goTo(Widget screen) {
    if (_navigating || !mounted) return;
    _navigating = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MakasnaTheme.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: Center(
            child: Padding(
              padding: MakasnaSpacing.screen,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _logoScale,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(MakasnaRadius.xl),
                        boxShadow: [
                          BoxShadow(
                            color: MakasnaTheme.cyan.withOpacity(0.25),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(MakasnaRadius.lg),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 88,
                          height: 88,
                          errorBuilder: (_, __, ___) => Container(
                            width: 88,
                            height: 88,
                            color: MakasnaTheme.panel,
                            child: const Icon(
                              Icons.live_tv,
                              size: 44,
                              color: MakasnaTheme.cyan,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: MakasnaSpacing.xxl),
                  const Text(
                    'MAKASNA REMOTE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: MakasnaSpacing.xs),
                  const Text(
                    'Mobile Broadcast Controller',
                    style: TextStyle(
                      color: MakasnaTheme.textSecondary,
                      fontSize: 12.5,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: MakasnaSpacing.xxxl),
                  if (_error == null) ...[
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: MakasnaTheme.cyan,
                      ),
                    ),
                    const SizedBox(height: MakasnaSpacing.lg),
                    Text(
                      _status,
                      style: const TextStyle(
                        color: MakasnaTheme.cyan,
                        fontSize: 12.5,
                        letterSpacing: 0.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: MakasnaBanner(
                        message: _error!,
                        tone: MakasnaTone.warning,
                      ),
                    ),
                    const SizedBox(height: MakasnaSpacing.xl),
                    SizedBox(
                      width: 240,
                      child: MakasnaButton(
                        label: 'Coba lagi',
                        onPressed: _checkSavedSession,
                        icon: Icons.refresh,
                      ),
                    ),
                    const SizedBox(height: MakasnaSpacing.md),
                    MakasnaButton(
                      label: 'Masuk manual',
                      kind: MakasnaButtonKind.ghost,
                      onPressed: () => _goTo(const WelcomeServerScreen()),
                    ),
                  ],
                  const SizedBox(height: MakasnaSpacing.xxxl),
                  const Text(
                    'MAKASNA BROADCAST INFRASTRUCTURE',
                    style: TextStyle(
                      color: MakasnaTheme.textDim,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
