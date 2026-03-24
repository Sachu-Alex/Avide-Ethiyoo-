import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/permission_utils.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  LocationPermission _locationPermission = LocationPermission.denied;
  bool _locationServiceEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final enabled = await PermissionUtils.isLocationServiceEnabled();
    final perm = await PermissionUtils.getLocationPermissionStatus();
    if (mounted) {
      setState(() {
        _locationServiceEnabled = enabled;
        _locationPermission = perm;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasLocationPerm = _locationPermission == LocationPermission.always ||
        _locationPermission == LocationPermission.whileInUse;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Permissions section
          const _SectionTitle(label: 'Permissions'),
          _SettingCard(
            children: [
              _PermissionTile(
                icon: Icons.location_on_outlined,
                title: 'Location',
                subtitle: _locationPermission.name,
                granted: hasLocationPerm,
                onFix: () async {
                  await PermissionUtils.requestLocationPermission();
                  await _checkPermissions();
                },
              ),
              const Divider(height: 1),
              _PermissionTile(
                icon: Icons.location_searching,
                title: 'Location service',
                subtitle: _locationServiceEnabled ? 'Enabled' : 'Disabled',
                granted: _locationServiceEnabled,
                onFix: () async {
                  await Geolocator.openLocationSettings();
                  await _checkPermissions();
                },
              ),
              const Divider(height: 1),
              _PermissionTile(
                icon: Icons.location_on,
                title: 'Background location',
                subtitle: _locationPermission == LocationPermission.always
                    ? 'Always allowed'
                    : 'Not granted',
                granted: _locationPermission == LocationPermission.always,
                onFix: () async {
                  await PermissionUtils.requestBackgroundLocation();
                  await _checkPermissions();
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Battery optimization tips
          const _SectionTitle(label: 'Battery optimization'),
          _SettingCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.battery_saver_outlined,
                            color: colorScheme.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Tips for better performance',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...[
                      'Grant "Always On" location permission for background alerts.',
                      'Disable battery optimization for this app in system settings.',
                      'Keep GPS enabled for faster location detection.',
                      'Alerts trigger when you move more than 30 m – saves battery.',
                    ].map(
                      (tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('• ',
                                style: TextStyle(color: colorScheme.primary)),
                            Expanded(
                              child: Text(tip,
                                  style: const TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Geolocator.openAppSettings(),
                      icon: const Icon(Icons.settings_outlined, size: 16),
                      label: const Text('Open app settings'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // About
          const _SectionTitle(label: 'About'),
          const _SettingCard(
            children: [
              ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('App version'),
                trailing: Text('1.0.0', style: TextStyle(color: Colors.grey)),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.location_on_outlined),
                title: Text(AppConstants.appName),
                subtitle: Text(AppConstants.appTagline),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  const _SectionTitle({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(children: children),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool granted;
  final VoidCallback onFix;

  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.onFix,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon,
          color: granted ? colorScheme.primary : colorScheme.error),
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: granted
          ? Icon(Icons.check_circle, color: colorScheme.primary, size: 20)
          : TextButton(
              onPressed: onFix,
              child: const Text('Fix'),
            ),
    );
  }
}
