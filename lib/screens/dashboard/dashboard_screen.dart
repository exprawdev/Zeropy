
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../providers/auth_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final parent = authState.parent;

    final displayName =
        parent?.displayName?.trim().isNotEmpty == true
            ? parent!.displayName!
            : 'Parent';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1675C8),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Zeropy',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Account',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AccountInfoPage(),
                ),
              );
            },
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, $displayName',
                style: const TextStyle(
                  color: Color(0xFF172B4D),
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Manage your connected devices.',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.devices_rounded,
                          color: Color(0xFF1675C8),
                          size: 25,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Connected Devices',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      '0',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1675C8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Devices connected',
                      style: TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Maximum capacity: 4 devices',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Device Management',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172B4D),
                ),
              ),

              const SizedBox(height: 14),

              _DashboardMenuCard(
                icon: Icons.add_link_rounded,
                title: 'Pair New Device',
                subtitle: 'Connect a device using a pairing code.',
                onTap: () {
                  _openPlaceholder(
                    context,
                    'Device Pairing',
                  );
                },
              ),

              _DashboardMenuCard(
                icon: Icons.phone_android_rounded,
                title: 'My Devices',
                subtitle: 'View your connected devices.',
                onTap: () {
                  _openPlaceholder(
                    context,
                    'Connected Devices',
                  );
                },
              ),

              const SizedBox(height: 24),

              const Text(
                'Monitoring Features',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172B4D),
                ),
              ),

              const SizedBox(height: 14),

              _DashboardMenuCard(
                icon: Icons.location_on_outlined,
                title: 'Live Location',
                subtitle: 'View authorized device locations.',
                onTap: () {
                  _openPlaceholder(
                    context,
                    'Live Location',
                  );
                },
              ),

              _DashboardMenuCard(
                icon: Icons.videocam_outlined,
                title: 'Remote Camera',
                subtitle: 'Access camera with device-owner consent.',
                onTap: () {
                  _openPlaceholder(
                    context,
                    'Remote Camera',
                  );
                },
              ),

              _DashboardMenuCard(
                icon: Icons.graphic_eq_rounded,
                title: 'Sound Around',
                subtitle: 'Use audio features with explicit consent.',
                onTap: () {
                  _openPlaceholder(
                    context,
                    'Sound Around',
                  );
                },
              ),

              _DashboardMenuCard(
                icon: Icons.screen_share_outlined,
                title: 'Live Screen',
                subtitle: 'View an authorized device screen.',
                onTap: () {
                  _openPlaceholder(
                    context,
                    'Live Screen',
                  );
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: authState.status ==
                          AuthStatus.loading
                      ? null
                      : () async {
                          try {
                            await ref
                                .read(authProvider.notifier)
                                .signOut();
                          } catch (error) {
                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Sign out failed: $error',
                                ),
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    side: const BorderSide(
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _openPlaceholder(
    BuildContext context,
    String title,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoutePlaceholder(
          title: title,
        ),
      ),
    );
  }
}

class _DashboardMenuCard extends StatelessWidget {
  const _DashboardMenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: Color(0xFFE5EAF0),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE3F0FC),
          child: Icon(
            icon,
            color: const Color(0xFF1675C8),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.black45,
        ),
        onTap: onTap,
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
      appBar: AppBar(
        title: const Text('Parent Account'),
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
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 4),
            Text(
              parent?.displayName ?? 'Not available',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Email Address',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 4),
            Text(
              parent?.email ?? 'Not available',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Firebase User ID',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 4),
            SelectableText(
              parent?.firebaseUid ?? 'Not available',
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
