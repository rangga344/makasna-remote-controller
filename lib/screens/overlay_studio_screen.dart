import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/gateway_provider.dart';

class OverlayStudioScreen extends StatefulWidget {
  const OverlayStudioScreen({Key? key}) : super(key: key);

  @override
  State<OverlayStudioScreen> createState() => _OverlayStudioScreenState();
}

class _OverlayStudioScreenState extends State<OverlayStudioScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _masterEnabled = true;

  // Layer 1: Station ID Logo
  bool _ov1Enabled = true;
  double _ov1X = 88.0;
  double _ov1Y = 6.0;
  double _ov1Scale = 14.0;
  double _ov1Opacity = 0.95;
  String _ov1File = '/static/overlays/station_logo.png';

  // Layer 2: Lower-Third / Bug
  bool _ov2Enabled = true;
  double _ov2X = 6.0;
  double _ov2Y = 86.0;
  double _ov2Scale = 18.0;
  double _ov2Opacity = 1.0;
  String _ov2File = '/static/overlays/live_badge.png';

  bool _showGuides = true;

  @override
  void initState() {
    super.initState();
    _fetchOverlayConfig();
  }

  Future<void> _fetchOverlayConfig() async {
    final gateway = context.read<GatewayProvider>();
    try {
      final cfg = await gateway.apiClient.getOverlayConfig();
      if (cfg != null && mounted) {
        setState(() {
          _masterEnabled = cfg['enabled'] ?? true;
          final ov1 = cfg['overlay_1'] as Map<String, dynamic>?;
          if (ov1 != null) {
            _ov1Enabled = ov1['enabled'] ?? true;
            _ov1X = (ov1['x_percent'] as num?)?.toDouble() ?? 88.0;
            _ov1Y = (ov1['y_percent'] as num?)?.toDouble() ?? 6.0;
            _ov1Scale = (ov1['scale_percent'] as num?)?.toDouble() ?? 14.0;
            _ov1Opacity = (ov1['opacity'] as num?)?.toDouble() ?? 0.95;
            _ov1File = ov1['file'] ?? _ov1File;
          }
          final ov2 = cfg['overlay_2'] as Map<String, dynamic>?;
          if (ov2 != null) {
            _ov2Enabled = ov2['enabled'] ?? true;
            _ov2X = (ov2['x_percent'] as num?)?.toDouble() ?? 6.0;
            _ov2Y = (ov2['y_percent'] as num?)?.toDouble() ?? 86.0;
            _ov2Scale = (ov2['scale_percent'] as num?)?.toDouble() ?? 18.0;
            _ov2Opacity = (ov2['opacity'] as num?)?.toDouble() ?? 1.0;
            _ov2File = ov2['file'] ?? _ov2File;
          }
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveConfig() async {
    setState(() => _isSaving = true);
    final gateway = context.read<GatewayProvider>();

    final payload = {
      'enabled': _masterEnabled,
      'apply_to_egress': true,
      'overlay_1': {
        'enabled': _ov1Enabled,
        'file': _ov1File,
        'x_percent': _ov1X,
        'y_percent': _ov1Y,
        'scale_percent': _ov1Scale,
        'opacity': _ov1Opacity,
      },
      'overlay_2': {
        'enabled': _ov2Enabled,
        'file': _ov2File,
        'x_percent': _ov2X,
        'y_percent': _ov2Y,
        'scale_percent': _ov2Scale,
        'opacity': _ov2Opacity,
      },
    };

    final ok = await gateway.apiClient.saveOverlayConfig(payload);
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Overlay configuration saved! Output egress updated.'
              : 'Failed to save overlay configuration to server.',
        ),
        backgroundColor: ok ? MakasnaTheme.green : MakasnaTheme.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _applyPreset(int layer, double x, double y) {
    setState(() {
      if (layer == 1) {
        _ov1X = x;
        _ov1Y = y;
      } else {
        _ov2X = x;
        _ov2Y = y;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MakasnaTheme.background,
      appBar: AppBar(
        title: const Text('OVERLAY STUDIO'),
        actions: [
          IconButton(
            icon: Icon(
              _showGuides ? Icons.grid_on : Icons.grid_off,
              color: _showGuides ? MakasnaTheme.cyan : Colors.grey,
            ),
            tooltip: 'Toggle Broadcast Safe Guides',
            onPressed: () => setState(() => _showGuides = !_showGuides),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _fetchOverlayConfig,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 16:9 Broadcast Monitor Card with interactive Touch Dragging
                _buildInteractiveMonitor(),

                const SizedBox(height: 16),

                // Master Egress Card
                _buildMasterSwitchCard(),

                const SizedBox(height: 14),

                // Layer 1 Card: Station ID Logo
                _buildLayer1Card(),

                const SizedBox(height: 14),

                // Layer 2 Card: Lower-Third / Bug
                _buildLayer2Card(),

                const SizedBox(height: 20),

                // Save Action Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MakasnaTheme.cyan,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _isSaving ? null : _saveConfig,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : const Icon(Icons.save, size: 20),
                    label: Text(
                      _isSaving ? 'SAVING TO GATEWAY...' : 'SAVE OVERLAY CONFIGURATION',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Widget _buildInteractiveMonitor() {
    return Card(
      color: const Color(0xFF090A0F),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: MakasnaTheme.border),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.white.withOpacity(0.03),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: MakasnaTheme.cyan,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: MakasnaTheme.cyan, blurRadius: 6),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '16:9 MONITOR (TOUCH & DRAG)',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: MakasnaTheme.cyan.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: MakasnaTheme.cyan, width: 0.5),
                  ),
                  child: const Text(
                    '1080p CANVAS',
                    style: TextStyle(
                      color: MakasnaTheme.cyan,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 16:9 Aspect Ratio Viewport with Touch Dragging
          AspectRatio(
            aspectRatio: 16 / 9,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;

                return Container(
                  color: const Color(0xFF06070A),
                  child: Stack(
                    children: [
                      // Background broadcast pattern simulation
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.25,
                          child: Row(
                            children: [
                              Expanded(child: Container(color: Colors.grey)),
                              Expanded(child: Container(color: Colors.yellow)),
                              Expanded(child: Container(color: Colors.cyan)),
                              Expanded(child: Container(color: Colors.green)),
                              Expanded(child: Container(color: Colors.purple)),
                              Expanded(child: Container(color: Colors.red)),
                              Expanded(child: Container(color: Colors.blue)),
                            ],
                          ),
                        ),
                      ),

                      // Safe Guides
                      if (_showGuides) ...[
                        // Action safe (90%)
                        Positioned(
                          left: w * 0.05,
                          top: h * 0.05,
                          width: w * 0.90,
                          height: h * 0.90,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                          ),
                        ),
                        // Title safe (80%)
                        Positioned(
                          left: w * 0.10,
                          top: h * 0.10,
                          width: w * 0.80,
                          height: h * 0.80,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: MakasnaTheme.cyan.withOpacity(0.25),
                              ),
                            ),
                          ),
                        ),
                      ],

                      // Draggable Layer 1: Station ID Logo
                      if (_ov1Enabled)
                        Positioned(
                          left: (_ov1X / 100) * w,
                          top: (_ov1Y / 100) * h,
                          width: (_ov1Scale / 100) * w,
                          child: GestureDetector(
                            onPanUpdate: (details) {
                              setState(() {
                                final newX = _ov1X + (details.delta.dx / w) * 100;
                                final newY = _ov1Y + (details.delta.dy / h) * 100;
                                _ov1X = newX.clamp(0.0, 95.0 - _ov1Scale);
                                _ov1Y = newY.clamp(0.0, 90.0);
                              });
                            },
                            child: Opacity(
                              opacity: _ov1Opacity,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: MakasnaTheme.cyan.withOpacity(0.12),
                                  border: Border.all(color: MakasnaTheme.cyan, width: 1.5),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: MakasnaTheme.cyan.withOpacity(0.3),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                      color: Colors.black87,
                                      child: Text(
                                        'L1: LOGO (${_ov1X.round()}%, ${_ov1Y.round()}%)',
                                        style: const TextStyle(
                                          color: MakasnaTheme.cyan,
                                          fontSize: 7.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Image.asset(
                                      'assets/images/logo.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Draggable Layer 2: Lower-Third / Live Bug
                      if (_ov2Enabled)
                        Positioned(
                          left: (_ov2X / 100) * w,
                          top: (_ov2Y / 100) * h,
                          width: (_ov2Scale / 100) * w,
                          child: GestureDetector(
                            onPanUpdate: (details) {
                              setState(() {
                                final newX = _ov2X + (details.delta.dx / w) * 100;
                                final newY = _ov2Y + (details.delta.dy / h) * 100;
                                _ov2X = newX.clamp(0.0, 95.0 - _ov2Scale);
                                _ov2Y = newY.clamp(0.0, 92.0);
                              });
                            },
                            child: Opacity(
                              opacity: _ov2Opacity,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                decoration: BoxDecoration(
                                  color: MakasnaTheme.amber.withOpacity(0.15),
                                  border: Border.all(color: MakasnaTheme.amber, width: 1.5),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: MakasnaTheme.amber.withOpacity(0.3),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                      color: Colors.black87,
                                      child: Text(
                                        'L2: BUG (${_ov2X.round()}%, ${_ov2Y.round()}%)',
                                        style: const TextStyle(
                                          color: MakasnaTheme.amber,
                                          fontSize: 7.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: MakasnaTheme.red,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      child: const Text(
                                        '● LIVE MAKASNA',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 8,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Coordinate Telemetry Readout Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.white.withOpacity(0.02),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.circle, size: 8, color: MakasnaTheme.cyan),
                    const SizedBox(width: 6),
                    Text(
                      'L1 (LOGO): X: ${_ov1X.toStringAsFixed(1)}% | Y: ${_ov1Y.toStringAsFixed(1)}% | Scale: ${_ov1Scale.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 10.5, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.circle, size: 8, color: MakasnaTheme.amber),
                    const SizedBox(width: 6),
                    Text(
                      'L2 (BUG): X: ${_ov2X.toStringAsFixed(1)}% | Y: ${_ov2Y.toStringAsFixed(1)}% | Scale: ${_ov2Scale.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 10.5, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMasterSwitchCard() {
    return Card(
      color: MakasnaTheme.panel,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: MakasnaTheme.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SwitchListTile(
        activeColor: MakasnaTheme.cyan,
        title: const Text(
          'Burn-in on YouTube / RTMP Egress',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: const Text(
          'Renders graphic overlays directly into video frames with libx264 broadcast encoding',
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
        value: _masterEnabled,
        onChanged: (val) => setState(() => _masterEnabled = val),
      ),
    );
  }

  Widget _buildLayer1Card() {
    return Card(
      color: MakasnaTheme.panel,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: MakasnaTheme.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
              Row(
                children: const [
                  Icon(Icons.circle, size: 10, color: MakasnaTheme.cyan),
                  SizedBox(width: 8),
                  Text(
                    'LAYER 1 : STATION ID (LOGO)',
                    style: TextStyle(
                      color: MakasnaTheme.cyan,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Switch(
                activeColor: MakasnaTheme.cyan,
                value: _ov1Enabled,
                onChanged: (val) => setState(() => _ov1Enabled = val),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Quick Presets:', style: TextStyle(fontSize: 10.5, color: Colors.grey)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _presetChip('Top-Right', () => _applyPreset(1, 88.0, 6.0)),
              _presetChip('Top-Left', () => _applyPreset(1, 6.0, 6.0)),
              _presetChip('Bottom-Right', () => _applyPreset(1, 88.0, 86.0)),
              _presetChip('Bottom-Left', () => _applyPreset(1, 6.0, 86.0)),
            ],
          ),
          const SizedBox(height: 12),
          _sliderRow('Horizontal (X-Pos)', _ov1X, 0.0, 95.0, (val) => setState(() => _ov1X = val)),
          _sliderRow('Vertical (Y-Pos)', _ov1Y, 0.0, 95.0, (val) => setState(() => _ov1Y = val)),
          _sliderRow('Scale / Width', _ov1Scale, 5.0, 40.0, (val) => setState(() => _ov1Scale = val)),
          _sliderRow('Opacity', _ov1Opacity * 100, 20.0, 100.0, (val) => setState(() => _ov1Opacity = val / 100)),
        ],
        ),
      ),
    );
  }

  Widget _buildLayer2Card() {
    return Card(
      color: MakasnaTheme.panel,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: MakasnaTheme.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
              Row(
                children: const [
                  Icon(Icons.circle, size: 10, color: MakasnaTheme.amber),
                  SizedBox(width: 8),
                  Text(
                    'LAYER 2 : LOWER-THIRD / BUG',
                    style: TextStyle(
                      color: MakasnaTheme.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Switch(
                activeColor: MakasnaTheme.amber,
                value: _ov2Enabled,
                onChanged: (val) => setState(() => _ov2Enabled = val),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Quick Presets:', style: TextStyle(fontSize: 10.5, color: Colors.grey)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _presetChip('Bottom-Left', () => _applyPreset(2, 6.0, 86.0)),
              _presetChip('Bottom-Center', () => _applyPreset(2, 38.0, 88.0)),
              _presetChip('Top-Left', () => _applyPreset(2, 6.0, 6.0)),
              _presetChip('Bottom-Right', () => _applyPreset(2, 76.0, 86.0)),
            ],
          ),
          const SizedBox(height: 12),
          _sliderRow('Horizontal (X-Pos)', _ov2X, 0.0, 95.0, (val) => setState(() => _ov2X = val)),
          _sliderRow('Vertical (Y-Pos)', _ov2Y, 0.0, 95.0, (val) => setState(() => _ov2Y = val)),
          _sliderRow('Scale / Width', _ov2Scale, 5.0, 50.0, (val) => setState(() => _ov2Scale = val)),
          _sliderRow('Opacity', _ov2Opacity * 100, 20.0, 100.0, (val) => setState(() => _ov2Opacity = val / 100)),
        ],
        ),
      ),
    );
  }

  Widget _presetChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: MakasnaTheme.border),
        ),
        child: Text(label, style: const TextStyle(fontSize: 11, color: Colors.white)),
      ),
    );
  }

  Widget _sliderRow(String label, double val, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text('${val.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: val.clamp(min, max),
          min: min,
          max: max,
          activeColor: MakasnaTheme.cyan,
          inactiveColor: Colors.white10,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
