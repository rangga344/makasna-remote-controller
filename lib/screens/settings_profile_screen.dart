import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/design_system.dart';
import '../core/theme.dart';
import '../models/server_config.dart';
import '../providers/gateway_provider.dart';
import '../services/preferences_service.dart';
import 'welcome_server_screen.dart';

class SettingsProfileScreen extends StatefulWidget {
  const SettingsProfileScreen({Key? key});

  @override
  State<SettingsProfileScreen> createState() => _SettingsProfileScreenState();
}

class _SettingsProfileScreenState extends State<SettingsProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _hostController;
  late TextEditingController _httpPortController;
  late TextEditingController _srtPortController;
  late TextEditingController _userController;
  late TextEditingController _passController;
  bool _useHttps = false;
  int _pollInterval = 2;

  bool _isTesting = false;
  String? _testResultMessage;
  bool? _testResultSuccess;

  static const List<int> _pollOptions = [2, 5, 10];

  @override
  void initState() {
    super.initState();
    final config = context.read<GatewayProvider>().config;
    _hostController = TextEditingController(text: config.host);
    _httpPortController =
        TextEditingController(text: config.httpPort.toString());
    _srtPortController = TextEditingController(text: config.srtPort.toString());
    _userController = TextEditingController(text: config.username);
    _passController = TextEditingController(text: config.password);
    _useHttps = config.useHttps;
    _pollInterval = config.pollIntervalSec;
  }

  @override
  void dispose() {
    _hostController.dispose();
    _httpPortController.dispose();
    _srtPortController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  ServerConfig _buildConfigFromForm() {
    return ServerConfig(
      host: _hostController.text.trim(),
      httpPort: int.tryParse(_httpPortController.text.trim()) ?? 8080,
      srtPort: int.tryParse(_srtPortController.text.trim()) ?? 8890,
      username: _userController.text.trim(),
      password: _passController.text.trim(),
      useHttps: _useHttps,
      pollIntervalSec: _pollInterval,
    );
  }

  Future<void> _handleTestConnection() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isTesting = true;
      _testResultMessage = null;
      _testResultSuccess = null;
    });

    final testCfg = _buildConfigFromForm();
    Map<String, dynamic> res;
    try {
      res = await context.read<GatewayProvider>().testConnection(testCfg);
    } catch (e) {
      res = {'success': false, 'message': e.toString()};
    }
    if (!mounted) return;
    final ok = res['success'] == true;
    setState(() {
      _isTesting = false;
      _testResultSuccess = ok;
      _testResultMessage = ok
          ? 'Terhubung! Latency: ${res['latency_ms']} ms'
          : humanConnectionError(res['message']?.toString(), testCfg.cleanHost);
    });
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final newConfig = _buildConfigFromForm();

    await context.read<GatewayProvider>().updateConfig(newConfig);

    if (mounted) {
      showMakasnaSnackBar(
        context,
        'Konfigurasi server tersimpan & dimuat ulang.',
        tone: MakasnaTone.success,
      );
      Navigator.pop(context);
    }
  }

  Future<void> _handleDisconnect() async {
    final confirm = await showMakasnaConfirmDialog(
      context,
      title: 'Putuskan dari server?',
      message: 'Sesi tersimpan akan dihapus dan kamu kembali ke layar login. '
          'Route dan rekaman yang sedang berjalan di server tidak terpengaruh.',
      confirmLabel: 'Ya, putuskan',
    );
    if (confirm && mounted) {
      await PreferencesService().clearSession();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeServerScreen()),
          (route) => false,
        );
      }
    }
  }

  Widget _infoRow(String label, String value, {bool mono = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: MakasnaSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: MakasnaText.caption),
          ),
          Expanded(
            child: Text(
              value,
              style: mono ? MakasnaText.mono : MakasnaText.body,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gateway = context.watch<GatewayProvider>();
    final config = gateway.config;

    return Scaffold(
      appBar: makasnaAppBar(
        title: 'Gateway Server Profile',
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: 'Panduan broadcast & parameter server',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const WelcomeServerScreen(isSwitching: true)),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: MakasnaSpacing.screen,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- Status koneksi saat ini ----
              MakasnaCard(
                color: MakasnaTheme.panelElevated,
                padding: const EdgeInsets.all(MakasnaSpacing.md),
                child: Row(
                  children: [
                    StatusChip(
                      label: gateway.isConnected ? 'Terhubung' : 'Terputus',
                      tone: gateway.isConnected
                          ? MakasnaTone.success
                          : MakasnaTone.warning,
                    ),
                    const SizedBox(width: MakasnaSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            config.hasValidHost
                                ? config.cleanHost
                                : 'Belum ada server',
                            style: MakasnaText.mono,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            gateway.isConnected
                                ? 'API :${config.httpPort} • SRT :${config.srtPort}'
                                : 'Ubah IP dan port kapan pun — aplikasi akan terhubung ulang otomatis.',
                            style: MakasnaText.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MakasnaSpacing.xl),

              // ---- Server ----
              const SectionHeader(
                title: 'Server',
                subtitle: 'Alamat gateway yang dipakai semua fitur remote',
                icon: Icons.dns_outlined,
              ),
              MakasnaCard(
                padding: const EdgeInsets.all(MakasnaSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MakasnaField(
                      label: 'Server IP / Hostname *',
                      controller: _hostController,
                      hint: 'Contoh: 103.177.96.62 atau server.domain.com',
                      prefixIcon: Icons.dns_outlined,
                      prefixIconColor: MakasnaTheme.cyan,
                      textInputAction: TextInputAction.next,
                      validator: validateHost,
                    ),
                    const SizedBox(height: MakasnaSpacing.fieldGap),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: MakasnaField(
                            label: 'API Port',
                            controller: _httpPortController,
                            hint: '8080',
                            prefixIcon: Icons.api_outlined,
                            prefixIconColor: MakasnaTheme.cyan,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textInputAction: TextInputAction.next,
                            validator: (v) => validatePort(v, fallback: 8080),
                          ),
                        ),
                        const SizedBox(width: MakasnaSpacing.md),
                        Expanded(
                          child: MakasnaField(
                            label: 'SRT Port',
                            controller: _srtPortController,
                            hint: '8890',
                            prefixIcon: Icons.stream,
                            prefixIconColor: MakasnaTheme.blueLight,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textInputAction: TextInputAction.next,
                            validator: (v) => validatePort(v, fallback: 8890),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: MakasnaSpacing.fieldGap),
                    MakasnaField(
                      label: 'Username Dashboard',
                      controller: _userController,
                      hint: 'admin',
                      prefixIcon: Icons.person_outline,
                      textInputAction: TextInputAction.next,
                      validator: (v) => validateRequired(v, 'Username'),
                    ),
                    const SizedBox(height: MakasnaSpacing.fieldGap),
                    MakasnaField(
                      label: 'Password Dashboard',
                      controller: _passController,
                      hint: 'password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: true,
                      obscureToggle: true,
                      textInputAction: TextInputAction.done,
                      validator: (v) => validateRequired(v, 'Password'),
                    ),
                    const SizedBox(height: MakasnaSpacing.sm),
                    MakasnaSwitchRow(
                      title: 'Gunakan koneksi aman HTTPS',
                      subtitle:
                          'Aktifkan jika gateway menggunakan sertifikat SSL',
                      value: _useHttps,
                      onChanged: (val) => setState(() => _useHttps = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MakasnaSpacing.xl),

              // ---- Koneksi / polling ----
              const SectionHeader(
                title: 'Koneksi & Sinkronisasi',
                subtitle: 'Seberapa sering aplikasi mengambil data gateway',
                icon: Icons.sync,
              ),
              MakasnaCard(
                padding: const EdgeInsets.all(MakasnaSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Interval refresh data',
                        style: MakasnaText.fieldLabel),
                    const SizedBox(height: MakasnaSpacing.sm),
                    Wrap(
                      spacing: MakasnaSpacing.sm,
                      children: _pollOptions.map((seconds) {
                        final selected = _pollInterval == seconds;
                        return ChoiceChip(
                          label: Text('$seconds detik'),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _pollInterval = seconds),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: MakasnaSpacing.sm),
                    const Text(
                      'Interval lebih pendek memberi data lebih segar, '
                      'tapi memakai lebih banyak baterai dan data.',
                      style: MakasnaText.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MakasnaSpacing.md),
              if (_testResultMessage != null) ...[
                MakasnaBanner(
                  message: _testResultMessage!,
                  tone: _testResultSuccess == true
                      ? MakasnaTone.success
                      : MakasnaTone.danger,
                ),
                const SizedBox(height: MakasnaSpacing.md),
              ],
              MakasnaButton(
                label: 'Uji koneksi server',
                kind: MakasnaButtonKind.outline,
                icon: Icons.network_check,
                isLoading: _isTesting,
                loadingLabel: 'Memeriksa koneksi…',
                onPressed: _handleTestConnection,
              ),
              const SizedBox(height: MakasnaSpacing.md),
              MakasnaButton.primary(
                label: 'Save & apply configuration',
                icon: Icons.save,
                onPressed: _handleSave,
              ),
              const SizedBox(height: MakasnaSpacing.xl),

              // ---- Tentang ----
              const SectionHeader(
                title: 'Tentang',
                subtitle: 'Versi aplikasi dan server yang terhubung',
                icon: Icons.info_outline,
              ),
              MakasnaCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: MakasnaSpacing.lg,
                  vertical: MakasnaSpacing.sm,
                ),
                child: Column(
                  children: [
                    _infoRow('Aplikasi', AppConstants.appName),
                    const Divider(height: 1),
                    _infoRow('Versi', AppConstants.appVersion, mono: true),
                    const Divider(height: 1),
                    _infoRow('Gateway', config.baseUrl, mono: true),
                    const Divider(height: 1),
                    _infoRow('SRT', config.srtListenBaseUrl, mono: true),
                  ],
                ),
              ),
              const SizedBox(height: MakasnaSpacing.xl),

              // ---- Zona berbahaya ----
              const SectionHeader(
                title: 'Zona Berbahaya',
                icon: Icons.warning_amber_rounded,
              ),
              MakasnaButton(
                label: 'Switch server / reset saved session',
                kind: MakasnaButtonKind.danger,
                icon: Icons.logout,
                onPressed: _handleDisconnect,
              ),
              const SizedBox(height: MakasnaSpacing.sm),
              const Text(
                'Sesi tersimpan dihapus dan kamu kembali ke layar login.',
                style: MakasnaText.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: MakasnaSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
