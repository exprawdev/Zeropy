
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../models/device_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/parent_api_service.dart';
import 'pairing_code_screen.dart';
import 'live_location_screen.dart';
import 'parent_live_map.dart';
import 'remote_camera_screen.dart';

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

  final ParentApiService _parentApi = ParentApiService();

  int _selectedIndex = 0;

  List<DeviceModel> _children = [];

  bool _isLoadingChildren = true;
  String? _childrenError;
  String? _revokingChildId;

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    if (!mounted) return;

    setState(() {
      _isLoadingChildren = true;
      _childrenError = null;
    });

    try {
      final devices = await _parentApi.getChildren();

      if (!mounted) return;

      setState(() {
        _children = devices;
        _isLoadingChildren = false;
        _childrenError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingChildren = false;
        _childrenError = error.toString();
      });
    }
  }

  Future<void> _revokeChild(DeviceModel device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF071C3D),
          title: const Text(
            'Revoke Device?',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Cabut akses perangkat ${device.deviceName} '
            'dengan akun ${device.email ?? "Unknown email"}?',
            style: const TextStyle(
              color: Color(0xFFBBD7F5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Revoke',
                style: TextStyle(
                  color: Color(0xFFFF6B78),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _revokingChildId = device.id;
    });

    try {
      await _parentApi.revokeChild(device.id);

      if (!mounted) return;

      setState(() {
        _children.removeWhere(
          (item) => item.id == device.id,
        );
        _revokingChildId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Device access revoked successfully.'),
          backgroundColor: Color(0xFF087B55),
        ),
      );

      await _loadChildren();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _revokingChildId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Revoke failed: $error'),
          backgroundColor: Colors.red.shade800,
        ),
      );
    }
  }

  void _openPlaceholder(String title) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoutePlaceholder(title),
      ),
    );
  }

  void _openRemoteCamera() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RemoteCameraScreen(
          devices: List<DeviceModel>.unmodifiable(_children),
        ),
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

  Future<void> _openPairingCode() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PairingCodeScreen(),
      ),
    );

    if (mounted) {
      _loadChildren();
    }
  }

  void _openRouteHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const RouteHistoryScreen(),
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
                    const ParentLiveMap(),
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
                            onTap: _openRemoteCamera,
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
                    _buildFeatureCard(
                      title: 'Route History',
                      subtitle: 'View saved routes by date and time',
                      icon: Icons.route_rounded,
                      colors: const [
                        Color(0xFF00A6C7),
                        Color(0xFF06446F),
                      ],
                      onTap: _openRouteHistory,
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

  Widget _buildDeviceStatus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _children.isNotEmpty
                      ? const Color(0xFF35E66B)
                      : const Color(0xFFFFA726),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Perangkat Terhubung',
                  style: TextStyle(
                    color: Color(0xFFBBD7F5),
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh Devices',
                onPressed: _isLoadingChildren
                    ? null
                    : _loadChildren,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: cyanColor,
                ),
              ),
              IconButton(
                tooltip: 'Pair New Device',
                onPressed: _openPairingCode,
                icon: const Icon(
                  Icons.add_circle,
                  color: cyanColor,
                  size: 29,
                ),
              ),
            ],
          ),
          if (_isLoadingChildren) ...[
            const SizedBox(height: 8),
            const Text(
              'Loading devices...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            const LinearProgressIndicator(
              color: cyanColor,
              backgroundColor: Color(0xFF19385F),
            ),
          ] else if (_childrenError != null) ...[
            const SizedBox(height: 8),
            const Text(
              'Unable to load devices',
              style: TextStyle(
                color: Color(0xFFFF8585),
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _childrenError!,
              style: const TextStyle(
                color: Color(0xFFFFAAAA),
                fontSize: 11,
              ),
            ),
            TextButton.icon(
              onPressed: _loadChildren,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ] else if (_children.isEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'No device connected',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Connect a Zerocy device using your pairing code.',
              style: TextStyle(
                color: Color(0xFF9BBBE4),
                fontSize: 12,
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            const Divider(
              color: Color(0xFF29466D),
            ),
            ..._children.map(_buildDeviceItem),
          ],
        ],
      ),
    );
  }

  Widget _buildDeviceItem(DeviceModel device) {
    final bool online = device.status == DeviceStatus.online;
    final bool revoking = _revokingChildId == device.id;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 7),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2549),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF23466F),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFF0B315D),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.phone_android_rounded,
                  color: cyanColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.deviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      device.email ?? 'Email unavailable',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF9BBBE4),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: online
                      ? const Color(0xFF124C35)
                      : const Color(0xFF49351E),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  online ? 'Online' : 'Offline',
                  style: TextStyle(
                    color: online
                        ? const Color(0xFF65F59A)
                        : const Color(0xFFFFC078),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (device.batteryLevel != null) ...[
                const Icon(
                  Icons.battery_std_rounded,
                  color: Color(0xFF35E66B),
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${device.batteryLevel}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(width: 14),
              ],
              if (device.hasLocation) ...[
                const Icon(
                  Icons.location_on_rounded,
                  color: cyanColor,
                  size: 17,
                ),
                const SizedBox(width: 4),
                const Text(
                  'Location available',
                  style: TextStyle(
                    color: Color(0xFFBBD7F5),
                    fontSize: 11,
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                height: 34,
                child: OutlinedButton(
                  onPressed: revoking || _revokingChildId != null
                      ? null
                      : () => _revokeChild(device),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF7785),
                    side: const BorderSide(
                      color: Color(0xFFFF596B),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: revoking
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFFF7785),
                          ),
                        )
                      : const Text(
                          'Revoke',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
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
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 12,
          ),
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
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.45),
                    width: 1.2,
                  ),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 39,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFE0EDFF),
                  fontSize: 9,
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

class RouteHistoryScreen extends StatelessWidget {
  const RouteHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020D25),
      appBar: AppBar(
        title: const Text('Route History'),
        backgroundColor: const Color(0xFF03132F),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.route_rounded,
                color: Color(0xFF00D9FF),
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'Route History',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Travel routes from the connected Zerocy device '
                'will appear here with their date, month, start time, '
                'end time, and recorded location points.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFB7D9FF),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF09264A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF087BFF),
                  ),
                ),
                child: const Text(
                  'Route data connection is not configured yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF8FDFFF),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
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
          ],
        ),
      ),
    );
  }
}
