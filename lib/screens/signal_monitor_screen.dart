import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/design_system.dart';
import '../core/theme.dart';
import '../models/srt_connection.dart';
import '../providers/gateway_provider.dart';
import '../widgets/metric_card.dart';
import 'live_preview_screen.dart';
import 'route_editor_screen.dart';
import 'welcome_server_screen.dart';
import 'camera_broadcaster_screen.dart';

class SignalMonitorScreen extends StatefulWidget {
  const SignalMonitorScreen({Key? key});

  @override
  State<SignalMonitorScreen> createState() => _SignalMonitorScreenState();
}

class _SignalMonitorScreenState extends State<SignalMonitorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    showMakasnaSnackBar(context, '$label disalin ke clipboard.',
        tone: MakasnaTone.success, duration: const Duration(seconds: 2));
  }

  MakasnaTone _healthTone(String health) {
    switch (health) {
      case 'Healthy':
        return MakasnaTone.success;
      case 'Degraded':
        return MakasnaTone.warning;
      default:
        return MakasnaTone.danger;
    }
  }

  Widget _buildConnectionCard(SrtConnection conn, bool isPublisher) {
    final gateway = context.read<GatewayProvider>();
    final srtUrl = isPublisher
        ? gateway.config.buildSrtPublishUrl(conn.streamId)
        : gateway.config.buildSrtReadUrl(conn.streamId);

    return MakasnaCard(
      padding: const EdgeInsets.all(MakasnaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: MakasnaSpacing.sm, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPublisher
                        ? MakasnaTheme.cyanDim
                        : MakasnaTheme.blueDim,
                    borderRadius: BorderRadius.circular(MakasnaRadius.sm),
                    border: Border.all(
                      color: (isPublisher
                              ? MakasnaTheme.cyan
                              : MakasnaTheme.blueLight)
                          .withOpacity(0.4),
                    ),
                  ),
                  child: Text(
                    '${isPublisher ? 'publish' : 'read'}:${conn.streamId}',
                    style: MakasnaText.mono.copyWith(
                      fontSize: 12,
                      color: isPublisher
                          ? MakasnaTheme.cyan
                          : MakasnaTheme.blueLight,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: MakasnaSpacing.sm),
              StatusChip(label: conn.health, tone: _healthTone(conn.health)),
            ],
          ),
          const SizedBox(height: MakasnaSpacing.md),
          Row(
            children: [
              const Icon(Icons.language, size: 14, color: MakasnaTheme.textDim),
              const SizedBox(width: MakasnaSpacing.sm),
              Expanded(
                child: Text(
                  conn.remoteAddr,
                  style: MakasnaText.mono,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(conn.formattedDuration, style: MakasnaText.monoSmall),
            ],
          ),
          const Divider(height: MakasnaSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatCell(
                label: 'Throughput',
                value: isPublisher
                    ? '↓ ${conn.mbpsRx} Mbps'
                    : '↑ ${conn.mbpsTx} Mbps',
              ),
              _StatCell(
                label: 'Loss',
                value: '${conn.lossPct}% (${conn.droppedPackets} drops)',
                valueColor:
                    conn.lossPct > 1 ? MakasnaTheme.red : MakasnaTheme.green,
              ),
              _StatCell(label: 'RTT Latency', value: '${conn.rttMs} ms'),
            ],
          ),
          const SizedBox(height: MakasnaSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isPublisher) ...[
                MakasnaCardAction(
                  label: 'Buat Route',
                  icon: Icons.alt_route,
                  color: MakasnaTheme.amber,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RouteEditorScreen(
                            prefillInboundStream: conn.streamId),
                      ),
                    );
                  },
                ),
                const SizedBox(width: MakasnaSpacing.sm),
              ],
              MakasnaCardAction(
                label: 'Salin URL',
                icon: Icons.copy,
                color: MakasnaTheme.cyan,
                onPressed: () => _copyToClipboard(srtUrl, 'SRT URL'),
              ),
              const SizedBox(width: MakasnaSpacing.sm),
              MakasnaCardAction(
                label: 'Preview',
                icon: Icons.play_arrow,
                color: Colors.white,
                filled: true,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          LivePreviewScreen(streamId: conn.streamId),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gateway = context.watch<GatewayProvider>();
    final srt = gateway.srtData;

    return Scaffold(
      appBar: makasnaAppBar(
        title: 'Signal Monitor',
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam),
            tooltip: 'Buka Camera Broadcaster',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const CameraBroadcasterScreen(isTabActive: true),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.dns_outlined),
            tooltip: 'Ganti server / panduan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        const WelcomeServerScreen(isSwitching: true)),
              );
            },
          ),
          IconButton(
            icon: gateway.isConnecting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: MakasnaTheme.cyan),
                  )
                : const Icon(Icons.refresh),
            tooltip: 'Refresh data',
            onPressed: () => gateway.refreshAll(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                MakasnaSpacing.md, MakasnaSpacing.md, MakasnaSpacing.md, 0),
            child: Row(
              children: [
                Expanded(
                  child: MetricCard(
                    label: 'Ingest In',
                    value: '↓ ${srt.totalRxMbps.toStringAsFixed(2)}',
                    subtext: '${srt.totalPublishers} camera feeds',
                    icon: Icons.download,
                    accentColor: MakasnaTheme.cyan,
                  ),
                ),
                const SizedBox(width: MakasnaSpacing.md),
                Expanded(
                  child: MetricCard(
                    label: 'Listeners Out',
                    value: '↑ ${srt.totalTxMbps.toStringAsFixed(2)}',
                    subtext: '${srt.totalReaders} clients connected',
                    icon: Icons.upload,
                    accentColor: MakasnaTheme.blueLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: MakasnaSpacing.md),
          Container(
            color: MakasnaTheme.panel,
            child: TabBar(
              controller: _tabController,
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('INGEST PUBLISHERS'),
                      const SizedBox(width: MakasnaSpacing.sm),
                      NavBadge(count: srt.totalPublishers),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('ACTIVE LISTENERS'),
                      const SizedBox(width: MakasnaSpacing.sm),
                      NavBadge(
                          count: srt.totalReaders,
                          color: MakasnaTheme.blueLight),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                srt.publishers.isEmpty
                    ? EmptyState(
                        icon: Icons.videocam_off_outlined,
                        title: 'Belum ada encoder terhubung',
                        subtitle:
                            'Tidak ada publisher di port SRT ${gateway.config.srtPort}. '
                            'Kirim feed dari OBS/vMix, atau broadcast langsung dari HP ini.',
                        actionLabel: 'Broadcast dari HP ini',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CameraBroadcasterScreen(
                                  isTabActive: true),
                            ),
                          );
                        },
                      )
                    : RefreshIndicator(
                        color: MakasnaTheme.cyan,
                        onRefresh: () => gateway.refreshAll(),
                        child: ListView.separated(
                          padding: MakasnaSpacing.screen,
                          itemCount: srt.publishers.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: MakasnaSpacing.md),
                          itemBuilder: (context, i) =>
                              _buildConnectionCard(srt.publishers[i], true),
                        ),
                      ),
                srt.readers.isEmpty
                    ? const EmptyState(
                        icon: Icons.headphones_outlined,
                        title: 'Belum ada listener terhubung',
                        subtitle:
                            'Tidak ada client / receiver yang sedang membaca feed dari gateway.',
                      )
                    : RefreshIndicator(
                        color: MakasnaTheme.cyan,
                        onRefresh: () => gateway.refreshAll(),
                        child: ListView.separated(
                          padding: MakasnaSpacing.screen,
                          itemCount: srt.readers.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: MakasnaSpacing.md),
                          itemBuilder: (context, i) =>
                              _buildConnectionCard(srt.readers[i], false),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatCell({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: MakasnaText.overline),
        const SizedBox(height: 2),
        Text(
          value,
          style: MakasnaText.mono.copyWith(
            fontSize: 12.5,
            color: valueColor ?? MakasnaTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
