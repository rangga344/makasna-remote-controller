import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/design_system.dart';
import '../core/theme.dart';
import '../models/server_config.dart';
import '../providers/gateway_provider.dart';
import '../services/preferences_service.dart';
import 'home_navigation_screen.dart';

class WelcomeServerScreen extends StatefulWidget {
  final bool isSwitching;

  const WelcomeServerScreen({super.key, this.isSwitching = false});

  @override
  State<WelcomeServerScreen> createState() => _WelcomeServerScreenState();
}

class _WelcomeServerScreenState extends State<WelcomeServerScreen>
    with SingleTickerProviderStateMixin {
  final PreferencesService _prefs = PreferencesService();
  final _formKey = GlobalKey<FormState>();
  late TabController _tabController;

  late TextEditingController _hostController;
  late TextEditingController _httpPortController;
  late TextEditingController _srtPortController;
  late TextEditingController _userController;
  late TextEditingController _passController;
  bool _useHttps = false;
  bool _rememberSession = true;

  bool _isTesting = false;
  String? _testMessage;
  bool? _testSuccess;
  int? _testLatencyMs;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    final currentConfig = context.read<GatewayProvider>().config;
    _hostController = TextEditingController(text: currentConfig.host);
    _httpPortController =
        TextEditingController(text: currentConfig.httpPort.toString());
    _srtPortController =
        TextEditingController(text: currentConfig.srtPort.toString());
    _userController = TextEditingController(
        text: currentConfig.username.isNotEmpty
            ? currentConfig.username
            : 'admin');
    _passController = TextEditingController(text: currentConfig.password);
    _useHttps = currentConfig.useHttps;

    _hostController.addListener(_onFormChanged);
    _httpPortController.addListener(_onFormChanged);
    _srtPortController.addListener(_onFormChanged);

    _loadSavedPreferences();
  }

  Future<void> _loadSavedPreferences() async {
    final remember = await _prefs.loadRememberSession();
    final saved = await _prefs.loadServerConfig();
    if (!mounted) return;
    setState(() {
      _rememberSession = remember;
      if (_hostController.text.trim().isEmpty && saved.host.trim().isNotEmpty) {
        _hostController.text = saved.host;
        _httpPortController.text = saved.httpPort.toString();
        _srtPortController.text = saved.srtPort.toString();
        if (saved.username.isNotEmpty) _userController.text = saved.username;
        if (saved.password.isNotEmpty) _passController.text = saved.password;
        _useHttps = saved.useHttps;
      }
    });
  }

  void _onFormChanged() {
    // Rebuild so the live endpoint preview + clear button stay in sync.
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    _hostController.removeListener(_onFormChanged);
    _httpPortController.removeListener(_onFormChanged);
    _srtPortController.removeListener(_onFormChanged);
    _hostController.dispose();
    _httpPortController.dispose();
    _srtPortController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  String get _currentHost => _hostController.text.trim();
  String get _currentHttpPort => _httpPortController.text.trim().isNotEmpty
      ? _httpPortController.text.trim()
      : '8080';
  String get _currentSrtPort => _srtPortController.text.trim().isNotEmpty
      ? _srtPortController.text.trim()
      : '8890';
  bool get _hasHost => _currentHost.isNotEmpty;
  String get _displayHost => _hasHost ? _currentHost : '[MASUKKAN_IP_SERVER]';
  String get _displayScheme => _useHttps ? 'https' : 'http';

  ServerConfig _getConfigFromForm() {
    return ServerConfig(
      host: _currentHost,
      httpPort: int.tryParse(_currentHttpPort) ?? 8080,
      srtPort: int.tryParse(_currentSrtPort) ?? 8890,
      username: _userController.text.trim(),
      password: _passController.text.trim(),
      useHttps: _useHttps,
    );
  }

  Future<void> _testConnection() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      showMakasnaSnackBar(
        context,
        'Periksa lagi isian server — ada kolom yang belum valid.',
        tone: MakasnaTone.warning,
      );
      return;
    }

    setState(() {
      _isTesting = true;
      _testMessage = null;
      _testSuccess = null;
      _testLatencyMs = null;
    });

    final cfg = _getConfigFromForm();
    Map<String, dynamic> res;
    try {
      res = await context.read<GatewayProvider>().testConnection(cfg);
    } catch (e) {
      res = {'success': false, 'message': e.toString()};
    }
    if (!mounted) return;

    final ok = res['success'] == true;
    setState(() {
      _isTesting = false;
      _testSuccess = ok;
      _testLatencyMs = ok ? (res['latency_ms'] as num?)?.toInt() : null;
      _testMessage = ok
          ? 'Terhubung ke $_currentHost'
          : humanConnectionError(res['message']?.toString(), _currentHost);
    });
  }

  Future<void> _connectAndProceed() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      showMakasnaSnackBar(
        context,
        'Server IP / hostname wajib diisi sebelum terhubung.',
        tone: MakasnaTone.warning,
      );
      return;
    }

    final cfg = _getConfigFromForm();
    final gateway = context.read<GatewayProvider>();
    await _prefs.saveRememberSession(_rememberSession);
    await gateway.updateConfig(cfg);

    if (mounted) {
      if (widget.isSwitching) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeNavigationScreen()),
        );
      }
    }
  }

  void _copyValue(String value) {
    if (!_hasHost) {
      _showCopyHint('Masukkan IP server di tab "1. Server Setup" dulu.');
      return;
    }
    Clipboard.setData(ClipboardData(text: value));
    showMakasnaSnackBar(context, 'URL disalin ke clipboard.',
        tone: MakasnaTone.success, duration: const Duration(seconds: 1));
  }

  void _showCopyHint(String message) {
    if (mounted) {
      showMakasnaSnackBar(context, message, tone: MakasnaTone.warning);
    }
  }

  Widget _buildGuideSection(
      String title, IconData icon, MakasnaTone tone, List<Widget> items) {
    return MakasnaCard(
      color: MakasnaTheme.panelElevated,
      padding: const EdgeInsets.all(MakasnaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: tone.color),
              const SizedBox(width: MakasnaSpacing.sm),
              Expanded(
                child: Text(title, style: MakasnaText.subtitle),
              ),
            ],
          ),
          const Divider(height: MakasnaSpacing.xl),
          ...items,
        ],
      ),
    );
  }

  Widget _buildGuideRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: MakasnaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: MakasnaText.caption),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: MakasnaSpacing.md, vertical: MakasnaSpacing.sm),
            decoration: BoxDecoration(
              color: MakasnaTheme.panelCode,
              borderRadius: BorderRadius.circular(MakasnaRadius.sm),
              border: Border.all(
                color: _hasHost
                    ? MakasnaTheme.border
                    : MakasnaTheme.amber.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    value,
                    style: MakasnaText.monoSmall.copyWith(
                      color: _hasHost ? MakasnaTheme.cyan : MakasnaTheme.amber,
                      fontWeight: _hasHost ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: MakasnaSpacing.sm),
                InkWell(
                  onTap: () => _copyValue(value),
                  borderRadius: BorderRadius.circular(MakasnaRadius.sm),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.copy,
                        size: 16, color: MakasnaTheme.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(MakasnaRadius.sm),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 26,
                  height: 26,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.live_tv,
                    size: 22,
                    color: MakasnaTheme.cyan,
                  ),
                ),
              ),
              const SizedBox(width: MakasnaSpacing.sm),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('MAKASNA REMOTE',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6)),
                  Text('Broadcast Video Transport',
                      style: TextStyle(
                          fontSize: 10,
                          color: MakasnaTheme.cyan,
                          letterSpacing: 0.3)),
                ],
              ),
            ],
          ),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(
                  icon: Icon(Icons.dns_outlined, size: 18),
                  text: '1. SERVER SETUP'),
              Tab(
                  icon: Icon(Icons.menu_book_outlined, size: 18),
                  text: '2. BROADCAST GUIDE'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            controller: _tabController,
            children: [
              // ------------------------------------------------------
              // TAB 1: SERVER SETUP
              // ------------------------------------------------------
              SingleChildScrollView(
                padding: MakasnaSpacing.screen,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MakasnaCard(
                        color: MakasnaTheme.panelElevated,
                        padding: const EdgeInsets.all(MakasnaSpacing.md),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(MakasnaRadius.md),
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 48,
                                  height: 48,
                                  color: MakasnaTheme.panel,
                                  child: const Icon(Icons.live_tv,
                                      color: MakasnaTheme.cyan),
                                ),
                              ),
                            ),
                            const SizedBox(width: MakasnaSpacing.md),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('REMOTE SERVER CONNECTION',
                                      style: MakasnaText.subtitle),
                                  SizedBox(height: 3),
                                  Text(
                                    'Masukkan IP dan port gateway broadcast untuk mulai mengontrol dari jarak jauh.',
                                    style: MakasnaText.bodySecondary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: MakasnaSpacing.lg),
                      MakasnaCard(
                        padding: const EdgeInsets.all(MakasnaSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            MakasnaField(
                              label: 'Server IP / Hostname *',
                              controller: _hostController,
                              hint: 'Contoh: 103.177.96.62',
                              prefixIcon: Icons.dns,
                              prefixIconColor: MakasnaTheme.cyan,
                              textInputAction: TextInputAction.next,
                              validator: validateHost,
                              onChanged: (_) {},
                              suffix: _hostController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear,
                                          size: 18,
                                          color: MakasnaTheme.textDim),
                                      tooltip: 'Hapus alamat server',
                                      onPressed: () {
                                        _hostController.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                            ),
                            const SizedBox(height: MakasnaSpacing.fieldGap),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: MakasnaField(
                                    label: 'Port API / HTTP',
                                    controller: _httpPortController,
                                    hint: '8080',
                                    prefixIcon: Icons.api,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        validatePort(v, fallback: 8080),
                                  ),
                                ),
                                const SizedBox(width: MakasnaSpacing.md),
                                Expanded(
                                  child: MakasnaField(
                                    label: 'Port SRT Stream',
                                    controller: _srtPortController,
                                    hint: '8890',
                                    prefixIcon: Icons.cell_tower,
                                    prefixIconColor: MakasnaTheme.blueLight,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        validatePort(v, fallback: 8890),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: MakasnaSpacing.fieldGap),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: MakasnaField(
                                    label: 'Username',
                                    controller: _userController,
                                    hint: 'admin',
                                    prefixIcon: Icons.person_outline,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        validateRequired(v, 'Username'),
                                  ),
                                ),
                                const SizedBox(width: MakasnaSpacing.md),
                                Expanded(
                                  child: MakasnaField(
                                    label: 'Password',
                                    controller: _passController,
                                    hint: 'password',
                                    prefixIcon: Icons.lock_outline,
                                    obscureText: true,
                                    obscureToggle: true,
                                    textInputAction: TextInputAction.done,
                                    onChanged: (_) {},
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: MakasnaSpacing.md),
                            MakasnaSwitchRow(
                              title: 'Gunakan HTTPS (SSL)',
                              subtitle:
                                  'Aktifkan jika gateway memakai domain dengan sertifikat SSL',
                              value: _useHttps,
                              onChanged: (val) =>
                                  setState(() => _useHttps = val),
                            ),
                            const Divider(height: MakasnaSpacing.lg),
                            InkWell(
                              onTap: () => setState(
                                  () => _rememberSession = !_rememberSession),
                              borderRadius:
                                  BorderRadius.circular(MakasnaRadius.md),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: MakasnaSpacing.sm),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: _rememberSession,
                                        onChanged: (val) => setState(() =>
                                            _rememberSession = val ?? true),
                                      ),
                                    ),
                                    const SizedBox(width: MakasnaSpacing.sm),
                                    const Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Ingat sesi login (auto-connect)',
                                            style: MakasnaText.body,
                                          ),
                                          Text(
                                            'Atur sekali — aplikasi akan terhubung otomatis saat dibuka lagi.',
                                            style: MakasnaText.caption,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: MakasnaSpacing.md),
                      MakasnaCard(
                        color: MakasnaTheme.panelCode,
                        borderColor: _hasHost
                            ? MakasnaTheme.cyan.withOpacity(0.3)
                            : MakasnaTheme.border,
                        padding: const EdgeInsets.all(MakasnaSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _hasHost
                                      ? Icons.check_circle_outline
                                      : Icons.info_outline,
                                  size: 16,
                                  color: _hasHost
                                      ? MakasnaTheme.cyan
                                      : MakasnaTheme.amber,
                                ),
                                const SizedBox(width: MakasnaSpacing.sm),
                                Text(
                                  _hasHost
                                      ? 'LIVE ENDPOINT PREVIEW'
                                      : 'MENUNGGU IP SERVER',
                                  style: MakasnaText.fieldLabel.copyWith(
                                    color: _hasHost
                                        ? MakasnaTheme.cyan
                                        : MakasnaTheme.amber,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: MakasnaSpacing.sm),
                            SelectableText(
                              'API Endpoint: $_displayScheme://$_displayHost:$_currentHttpPort',
                              style: MakasnaText.monoSmall.copyWith(
                                color: _hasHost
                                    ? MakasnaTheme.textPrimary
                                    : MakasnaTheme.textDim,
                              ),
                            ),
                            const SizedBox(height: 4),
                            SelectableText(
                              'SRT Stream : srt://$_displayHost:$_currentSrtPort',
                              style: MakasnaText.monoSmall.copyWith(
                                color: _hasHost
                                    ? MakasnaTheme.blueLight
                                    : MakasnaTheme.textDim,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: MakasnaSpacing.md),
                      if (_testMessage != null) ...[
                        MakasnaBanner(
                          message: _testMessage!,
                          tone: _testSuccess == true
                              ? MakasnaTone.success
                              : MakasnaTone.danger,
                        ),
                        if (_testSuccess == true && _testLatencyMs != null) ...[
                          const SizedBox(height: MakasnaSpacing.sm),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: StatusChip(
                              label: 'Latency $_testLatencyMs ms',
                              tone: MakasnaTone.success,
                            ),
                          ),
                        ],
                        const SizedBox(height: MakasnaSpacing.md),
                      ],
                      MakasnaButton(
                        label: 'Test connection (ping)',
                        kind: MakasnaButtonKind.outline,
                        icon: Icons.network_check,
                        isLoading: _isTesting,
                        loadingLabel: 'Menghubungi server…',
                        onPressed: _testConnection,
                      ),
                      const SizedBox(height: MakasnaSpacing.md),
                      MakasnaButton.primary(
                        label: 'Connect & open remote controller',
                        icon: Icons.arrow_forward,
                        onPressed: _connectAndProceed,
                      ),
                      const SizedBox(height: MakasnaSpacing.md),
                      Center(
                        child: MakasnaButton(
                          label: 'Lihat panduan server & parameter URL →',
                          kind: MakasnaButtonKind.ghost,
                          onPressed: () => _tabController.animateTo(1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ------------------------------------------------------
              // TAB 2: BROADCAST GUIDE
              // ------------------------------------------------------
              SingleChildScrollView(
                padding: MakasnaSpacing.screen,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MakasnaBanner(
                      message: _hasHost
                          ? 'Target server: $_currentHost (SRT port: $_currentSrtPort). Semua URL di bawah mengikuti IP yang kamu isi.'
                          : 'IP server belum diisi. Isi di tab "1. Server Setup" agar URL endpoint terisi otomatis.',
                      tone: _hasHost ? MakasnaTone.info : MakasnaTone.warning,
                    ),
                    const SizedBox(height: MakasnaSpacing.lg),
                    _buildGuideSection(
                      '1. Ingest video (kamera / encoder ke server)',
                      Icons.upload,
                      MakasnaTone.info,
                      [
                        const Text(
                          'Kamera atau encoder (OBS / vMix) mengirim sinyal broadcast ke server via SRT Caller:',
                          style: MakasnaText.bodySecondary,
                        ),
                        const SizedBox(height: MakasnaSpacing.md),
                        _buildGuideRow(
                          'URL ingest OBS Studio (Service: Custom):',
                          'srt://$_displayHost:$_currentSrtPort?streamid=publish:STREAM_NAME&latency=2000000',
                        ),
                        _buildGuideRow(
                          'Parameter vMix (Add Input > Stream/SRT > Type: Caller):',
                          'Hostname: $_displayHost | Port: $_currentSrtPort | StreamID: publish:STREAM_NAME',
                        ),
                        const Text(
                          'Checklist encoder lapangan:\n'
                          '• Codec: H.264 atau H.265 (HEVC 8-bit Main)\n'
                          '• Keyframe GOP: 1 dtk atau 2 dtk (Closed GOP, jangan Auto)\n'
                          '• B-Frames: 0 (Zero Latency)\n'
                          '• Rate control: CBR',
                          style: MakasnaText.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: MakasnaSpacing.md),
                    _buildGuideSection(
                      '2. Receive video (studio vMix / VLC / playout)',
                      Icons.download,
                      MakasnaTone.info,
                      [
                        const Text(
                          'Playout studio atau client monitoring menarik feed dari server:',
                          style: MakasnaText.bodySecondary,
                        ),
                        const SizedBox(height: MakasnaSpacing.md),
                        _buildGuideRow(
                          'Format vMix Listener (Type: Caller):',
                          'Hostname: $_displayHost | Port: $_currentSrtPort | StreamID: read:STREAM_NAME',
                        ),
                        _buildGuideRow(
                          'Format VLC (Media > Open Network Stream):',
                          'srt://$_displayHost:$_currentSrtPort?streamid=read:STREAM_NAME',
                        ),
                        _buildGuideRow(
                          'URL web dashboard:',
                          '$_displayScheme://$_displayHost:$_currentHttpPort',
                        ),
                        const Text(
                          'Catatan: di vMix isi "read:STREAM_NAME" di kolom Stream ID tanpa awalan "streamid=".',
                          style: TextStyle(
                              color: MakasnaTheme.amber, fontSize: 11.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: MakasnaSpacing.md),
                    _buildGuideSection(
                      '3. Master ISO recording & Google Drive sync',
                      Icons.fiber_manual_record,
                      MakasnaTone.danger,
                      [
                        const Text(
                          '• Buka tab Recorder di navigasi bawah.\n'
                          '• Pilih feed di dropdown FEED SOURCE.\n'
                          '• Pilih format: MP4 Universal atau MOV QuickTime.\n'
                          '• Tekan tombol RECORD merah untuk mulai merekam.\n'
                          '• Rekaman berjalan mandiri tanpa mengganggu live stream.\n'
                          '• Segmen ISO yang selesai otomatis diunggah ke Google Drive.',
                          style: MakasnaText.bodySecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: MakasnaSpacing.md),
                    _buildGuideSection(
                      '4. Audio monitoring & digital clipping',
                      Icons.volume_up,
                      MakasnaTone.success,
                      [
                        const Text(
                          '• Pantau VU meter True Peak di tab Signal atau Recorder.\n'
                          '• Jika meter masuk zona merah dan indikator DIGITAL CLIP! menyala, sinyal audio dari mixer lapangan overload (0 dBFS).\n'
                          '• Segera minta engineer audio lapangan menurunkan gain mixer.',
                          style: MakasnaText.bodySecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
