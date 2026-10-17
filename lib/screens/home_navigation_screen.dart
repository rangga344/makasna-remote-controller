import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/gateway_provider.dart';
import 'signal_monitor_screen.dart';
import 'overlay_studio_screen.dart';
import 'camera_broadcaster_screen.dart';
import 'routes_screen.dart';
import 'settings_profile_screen.dart';

class HomeNavigationScreen extends StatefulWidget {
  const HomeNavigationScreen({Key? key}) : super(key: key);

  @override
  State<HomeNavigationScreen> createState() => _HomeNavigationScreenState();
}

class _HomeNavigationScreenState extends State<HomeNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final gateway = context.watch<GatewayProvider>();

    // CameraBroadcasterScreen hanya aktif ketika tab index 2 dipilih
    // isTabActive=false mencegah inisialisasi kamera saat tab belum dibuka
    final screens = [
      const SignalMonitorScreen(),
      const OverlayStudioScreen(),
      CameraBroadcasterScreen(isTabActive: _currentIndex == 2),
      const RoutesScreen(),
      const SettingsProfileScreen(),
    ];

    // Lazy-load: hanya bangun Camera tab ketika pertama kali dibuka
    // IndexedStack tetap dipakai agar state tidak hilang saat pindah tab

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.show_chart),
                if (gateway.srtData.totalPublishers > 0)
                  Positioned(
                    right: -6,
                    top: -3,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: MakasnaTheme.cyan,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${gateway.srtData.totalPublishers}',
                        style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Signal',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.layers_outlined),
            activeIcon: Icon(Icons.layers, color: MakasnaTheme.cyan),
            label: 'Overlay',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.videocam_outlined),
            activeIcon: Icon(Icons.videocam, color: MakasnaTheme.cyan),
            label: 'Camera',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.alt_route),
                if (gateway.stats.activeRoutes > 0)
                  Positioned(
                    right: -6,
                    top: -3,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: MakasnaTheme.green,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${gateway.stats.activeRoutes}',
                        style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Routes',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.tune,
              color: gateway.isConnected ? null : MakasnaTheme.amber,
            ),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
