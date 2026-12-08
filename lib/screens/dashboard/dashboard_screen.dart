
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../providers/auth_provider.dart';
import 'pairing_code_screen.dart';
import 'live_location_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  static const Color backgroundColor = Color(0xFF020D25);
  static const Color blueColor = Color(0xFF087BFF);
  static const Color cyanColor = Color(0xFF00D9FF);

  int _selectedIndex = 0;

  void _openPlaceholder(String title) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoutePlaceholder(title: title),
      ),
    );
  }

  void _openLiveLocation() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const LiveLocationScreen(),
      ),
    );
  }

  void _openPairingCode() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PairingCodeScreen(),
      ),
    );
  }

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        break;
      case 1:
        _openPlaceholder('Connected Devices');
        break;
      case 2:
        _openPlaceholder('Device Activity');
        break;
      case 3:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AccountInfoPage(),
          ),
        );
        break;
    }

    if (index != 0) {
      setState(() {
        _selectedIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final parent = authState.parent;

    final displayName =
        parent?.displayName?.trim().isNotEmpty == true
            ? parent!.displayName!
            : 'Parent';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMapSection(),
                    const SizedBox(height: 16),
                    _buildDeviceStatus(),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFeatureCard(
                            title: 'Remote Camera',
                            subtitle: 'View authorized device camera',
                            icon: Icons.camera_alt_rounded,
                            colors: const [
                              Color(0xFF006DFF),
                              Color(0xFF082D75),
                            ],
                            onTap: () {
                              _openPlaceholder('Remote Camera');
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildFeatureCard(
                            title: 'Sound Around',
                            subtitle: 'Authorized audio feature',
                            icon: Icons.mic_rounded,
                            colors: const [
                              Color(0xFF00B98A),
                              Color(0xFF005A63),
                            ],
                            onTap: () {
                              _openPlaceholder('Sound Around');
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFeatureCard(
                            title: 'Typed Texts',
                            subtitle: 'View permitted typed text',
                            icon: Icons.keyboard_rounded,
                            colors: const [
                              Color(0xFF8B27FF),
                              Color(0xFF361078),
                            ],
                            onTap: () {
                              _openPlaceholder('Typed Texts');
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildFeatureCard(
                            title: 'Live Screen',
                            subtitle: 'View authorized device screen',
                            icon: Icons.desktop_windows_rounded,
                            colors: const [
                              Color(0xFFFF9A16),
                              Color(0xFF8B3100),
                            ],
                            onTap: () {
                              _openPlaceholder('Live Screen');
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildWideFeature(
                      title: 'Live Location',
                      subtitle: 'Track an authorized device location',
                      icon: Icons.map_rounded,
                      colors: const [
                        Color(0xFF008BFF),
                        Color(0xFF062B70),
                      ],
                      onTap: _openLiveLocation,
                    ),
                    const SizedBox(height: 12),
                    _buildWideFeature(
                      title: 'Pair New Device',
                      subtitle: 'Connect a device using your pairing code',
                      icon: Icons.add_link_rounded,
                      colors: const [
                        Color(0xFF087BFF),
                        Color(0xFF07316D),
                      ],
                      onTap: _openPairingCode,
                    ),
                    const SizedBox(height: 24),
                    _buildSignOutButton(),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF03132F),
        border: Border(
          bottom: BorderSide(
            color: blueColor.withValues(alpha: 0.65),
            width: 1.2,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: blueColor.withValues(alpha: 0.18),
            blurRadius: 18,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF00D9FF),
                  Color(0xFF075BFF),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: cyanColor.withValues(alpha: 0.35),
                  blurRadius: 16,
                ),
              ],
            ),
            child: const Icon(
              Icons.shield_rounded,
              size: 38,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ZEROPY',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'SMART DEVICE CONTROL',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: Color(0xFFB7D9FF),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              _openPlaceholder('Notifications');
            },
            icon: const Icon(
              Icons.notifications_rounded,
              color: Colors.white,
              size: 29,
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              _openPlaceholder('Settings');
            },
            icon: const Icon(
              Icons.settings_rounded,
              color: Colors.white,
              size: 29,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection() {
    return Container(
      height: 290,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: blueColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: blueColor.withValues(alpha: 0.25),
            blurRadius: 18,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            FlutterMap(
              options: const MapOptions(
                initialCenter: LatLng(-2.5, 118.0),
                initialZoom: 4.5,
                minZoom: 3,
                maxZoom: 18,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.exprawdev.zeropy',
                ),
              ],
            ),
            Positioned(
              top: 14,
              left: 14,
              child: _mapActionButton(
                icon: Icons.map_rounded,
                title: 'Live Location',
                onTap: _openLiveLocation,
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: _mapCircleButton(
                icon: Icons.my_location_rounded,
                onTap: _openLiveLocation,
              ),
            ),
            Positioned(
              right: 14,
              bottom: 58,
              child: Column(
                children: [
                  _mapCircleButton(
                    icon: Icons.add,
                    onTap: () {},
                  ),
                  const SizedBox(height: 5),
                  _mapCircleButton(
                    icon: Icons.remove,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xE8172D4D),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: cyanColor.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: cyanColor,
                      size: 30,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Device Location',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Waiting for device location',
                            style: TextStyle(
                              color: Color(0xFFBBD7F5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 12,
              top: 92,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Text(
                  '© OpenStreetMap',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mapActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 11,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: blueColor,
                size: 23,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF08265A),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.chevron_right,
                color: blueColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mapCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(
            icon,
            color: const Color(0xFF08265A),
            size: 25,
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF071C3D),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: blueColor.withValues(alpha: 0.8),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: blueColor.withValues(alpha: 0.12),
            blurRadius: 14,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: const BoxDecoration(
              color: Color(0xFF35E66B),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perangkat Terhubung',
                  style: TextStyle(
                    color: Color(0xFFBBD7F5),
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'No device connected',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 42,
            color: const Color(0xFF45658D),
          ),
          const SizedBox(width: 12),
          const Icon(
            Icons.battery_full_rounded,
            color: Color(0xFF35E66B),
            size: 25,
          ),
          const SizedBox(width: 5),
          const Text(
            '--%',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            tooltip: 'Pair New Device',
            onPressed: _openPairingCode,
            icon: const Icon(
              Icons.add_circle,
              color: cyanColor,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: onTap,
        child: Container(
          height: 150,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.first.withValues(alpha: 0.22),
                blurRadius: 13,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 29,
                ),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFE0EDFF),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWideFeature({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: cyanColor.withValues(alpha: 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.first.withValues(alpha: 0.2),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 38,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFFD7E9FF),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final items = [
      Icons.home_rounded,
      Icons.phone_android_rounded,
      Icons.bar_chart_rounded,
      Icons.person_rounded,
    ];

    final labels = [
      'Home',
      'Devices',
      'Activity',
      'Account',
    ];

    return Container(
      padding: const EdgeInsets.only(
        top: 10,
        bottom: 22,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF061631),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(30),
        ),
        border: Border.all(
          color: blueColor.withValues(alpha: 0.65),
        ),
        boxShadow: [
          BoxShadow(
            color: blueColor.withValues(alpha: 0.2),
            blurRadius: 18,
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = _selectedIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => _onNavigationTap(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: index == 0
                      ? null
                      : const Border(
                          left: BorderSide(
                            color: Color(0xFF29466D),
                          ),
                        ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      items[index],
                      size: 29,
                      color: selected
                          ? cyanColor
                          : const Color(0xFF9BBBE4),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      labels[index],
                      style: TextStyle(
                        color: selected
                            ? cyanColor
                            : const Color(0xFF9BBBE4),
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSignOutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: ref.watch(authProvider).status == AuthStatus.loading
            ? null
            : () async {
                try {
                  await ref
                      .read(authProvider.notifier)
                      .signOut();

                  if (!mounted) return;

                  context.go(AppRoutes.login);
                } catch (error) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Sign out failed: $error'),
                    ),
                  );
                }
              },
        icon: const Icon(Icons.logout),
        label: const Text('Sign Out'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFFF6B78),
          side: const BorderSide(
            color: Color(0xFFFF6B78),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class RoutePlaceholder extends StatelessWidget {
  final String title;

  const RoutePlaceholder(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020D25),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF03132F),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text(
          '$title is coming soon',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

class AccountInfoPage extends ConsumerWidget {
  const AccountInfoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parent = ref.watch(authProvider).parent;

    return Scaffold(
      backgroundColor: const Color(0xFF020D25),
      appBar: AppBar(
        title: const Text('Parent Account'),
        backgroundColor: const Color(0xFF03132F),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 32,
              backgroundColor: Color(0xFFE3F0FC),
              child: Icon(
                Icons.person,
                size: 36,
                color: Color(0xFF1675C8),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Display Name',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 4),
            Text(
              parent?.displayName ?? 'Not available',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Email Address',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 4),
            Text(
              parent?.email ?? 'Not available',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Firebase User ID',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 4),
            SelectableText(
              parent?.firebaseUid ?? 'Not available',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
