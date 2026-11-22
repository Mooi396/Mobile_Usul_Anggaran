// Flutter 3.50 documents material_ui, but it is not available in this project's SDK package set.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'core/config/api_config.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/models/auth_user.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/dashboard/data/unit_dashboard_api.dart';
import 'features/dashboard/presentation/screens/operator_home_screen.dart';
import 'features/guidebook/data/guidebook_api.dart';
import 'features/guidebook/presentation/screens/guidebook_screen.dart';
import 'features/verification/data/verification_api.dart';
import 'features/verification/presentation/screens/verifier_home_screen.dart';

void main() {
  runApp(const UsulAnggaranApp());
}

class UsulAnggaranApp extends StatelessWidget {
  const UsulAnggaranApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService(baseUrl: ApiConfig.baseUrl);
    final api = GuidebookApi(
      baseUrl: ApiConfig.baseUrl,
      accessTokenProvider: auth.getAccessToken,
    );
    final dashboardApi = UnitDashboardApi(
      baseUrl: ApiConfig.baseUrl,
      accessTokenProvider: auth.getAccessToken,
    );
    final verificationApi = VerificationApi(
      baseUrl: ApiConfig.baseUrl,
      accessTokenProvider: auth.getAccessToken,
    );

    return MaterialApp(
      title: 'Guide Book Usul Anggaran',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          surface: const Color(0xFFFFFFFF),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8FAFC),
          foregroundColor: Color(0xFF1E293B),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
      ),
      home: _AuthGate(
        authService: auth,
        guidebookApi: api,
        dashboardApi: dashboardApi,
        verificationApi: verificationApi,
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate({
    required this.authService,
    required this.guidebookApi,
    required this.dashboardApi,
    required this.verificationApi,
  });

  final AuthService authService;
  final GuidebookApi guidebookApi;
  final UnitDashboardApi dashboardApi;
  final VerificationApi verificationApi;

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  AuthUser? _user;
  bool _checkingSession = true;
  bool _showLogin = false;
  String? _sessionError;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    setState(() {
      _checkingSession = true;
      _sessionError = null;
    });
    try {
      final user = await widget.authService.restoreSession();
      if (!mounted) return;
      setState(() {
        _user = user;
        _showLogin = user == null;
        _checkingSession = false;
      });
    } on AuthServiceException catch (error) {
      if (!mounted) return;
      setState(() {
        _sessionError = error.message;
        _checkingSession = false;
      });
    }
  }

  void _onLogin(AuthUser user) {
    setState(() {
      _user = user;
      _showLogin = false;
      _sessionError = null;
    });
  }

  Future<void> _onLogout() async {
    String? logoutError;
    try {
      await widget.authService.logout();
    } on AuthServiceException catch (error) {
      logoutError = error.message;
    }

    if (!mounted) return;
    setState(() {
      _user = null;
      _showLogin = true;
    });
    if (logoutError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sesi di perangkat ini sudah dihapus, tetapi server gagal merespons: $logoutError',
          ),
        ),
      );
    }
  }

  Future<void> _continueToLogin() async {
    await widget.authService.clearSavedSession();
    if (!mounted) return;
    setState(() {
      _sessionError = null;
      _showLogin = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingSession) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_sessionError != null && !_showLogin) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 48,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(height: 16),
                  Text(_sessionError!, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _restoreSession,
                    child: const Text('Coba lagi'),
                  ),
                  TextButton(
                    onPressed: _continueToLogin,
                    child: const Text('Gunakan akun lain'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_user == null || _showLogin) {
      return LoginScreen(authService: widget.authService, onLogin: _onLogin);
    }

    if (_user!.role == 'operator') {
      return OperatorHomeScreen(
        dashboardRepository: widget.dashboardApi,
        guidebookRepository: widget.guidebookApi,
        userName: _user!.name,
        onLogout: _onLogout,
      );
    }

    if (const {'pimpinan_unit', 'tim_sakip', 'spi', 'kpa'}
        .contains(_user!.role)) {
      return VerifierHomeScreen(
        verificationRepository: widget.verificationApi,
        guidebookRepository: widget.guidebookApi,
        userName: _user!.name,
        userRole: _user!.role,
        onLogout: _onLogout,
      );
    }

    return GuidebookScreen(
      repository: widget.guidebookApi,
      userName: _user!.name,
      userRole: _user!.role,
      onLogout: _onLogout,
    );
  }
}
