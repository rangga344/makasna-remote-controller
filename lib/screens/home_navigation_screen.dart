import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/design_system.dart';
import '../core/theme.dart';
import '../providers/gateway_provider.dart';
import 'signal_monitor_screen.dart';
import 'overlay_studio_screen.dart';
import 'camera_broadcaster_screen.dart';
import 'routes_screen.dart';
import 'settings_profile_screen.dart';

class HomeNavigationScreen extends StatefulWidget {
  const HomeNavigationScreen({Key? key});

  @override
  State<HomeNavigationScreen> createState() => _HomeNavigationScreenState();
}

class _HomeNavigationScreenState extends State<HomeNavigationScreen> {
  int _currentIndex = 0;

  Widget _badgedIcon(IconData icon, int? count,
      {Color badgeColor = MakasnaTheme.cyan}) {
    if (count == null || count <= 0) return Icon(icon);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        Positioned(
          right: -8,
          top: -4,
          child: NavBadge(count: count, color: badgeColor),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final gateway = context.watch<GatewayProvider>();

    // CameraBroadcasterScreen hanya aktif ketika tab index 2 dipilih —
    // isTabActive=false mencegah inisialisasi kamera saat tab belum dibuka.
    final screens = [
      const SignalMonitorScreen(),
      const OverlayStudioScreen(),
      CameraBroadcasterScreen(isTabActive: _currentIndex == 2),
      const RoutesScreen(),
      const SettingsProfileScreen(),
    ];

    return Scaffold(
      body: Column(
        children: [
          ConnectionBanner(
            isConnected: gateway.isConnected,
            isConnecting: gateway.isConnecting,
            lastError: gateway.lastError,
            onRetry: () => gateway.refreshAll(),
          ),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: _badgedIcon(
                Icons.show_chart_outlined, gateway.srtData.totalPublishers),
            activeIcon:
                _badgedIcon(Icons.show_chart, gateway.srtData.totalPublishers),
            label: 'Signal',
            tooltip: 'Signal Monitor',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.layers_outlined),
            activeIcon: Icon(Icons.layers, color: MakasnaTheme.cyan),
            label: 'Overlay',
            tooltip: 'Overlay Studio',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.videocam_outlined),
            activeIcon: Icon(Icons.videocam, color: MakasnaTheme.cyan),
            label: 'Camera',
            tooltip: 'Camera Broadcaster',
          ),
          BottomNavigationBarItem(
            icon: _badgedIcon(
              Icons.alt_route_outlined,
              gateway.stats.activeRoutes,
              badgeColor: MakasnaTheme.green,
            ),
            activeIcon: _badgedIcon(
              Icons.alt_route,
              gateway.stats.activeRoutes,
              badgeColor: MakasnaTheme.green,
            ),
            label: 'Routes',
            tooltip: 'Broadcast Routes',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.tune_outlined,
              color: gateway.isConnected ? null : MakasnaTheme.amber,
            ),
            activeIcon: Icon(
              Icons.tune,
              color:
                  gateway.isConnected ? MakasnaTheme.cyan : MakasnaTheme.amber,
            ),
            label: 'Settings',
            tooltip: gateway.isConnected
                ? 'Settings'
                : 'Settings — gateway terputus',
          ),
        ],
      ),
    );
  }
}
