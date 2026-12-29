import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/device_profile.dart';
import '../../models/device_models.dart';
import '../../models/enums.dart';
import '../../providers/connection_provider.dart';
import '../../widgets/battery_indicator.dart';
import '../../widgets/neumorphic_tile.dart';
import '../../widgets/volume_indicator.dart';
import 'tile_button.dart';

class DevicesSection extends StatelessWidget {
  const DevicesSection({
    required this.onOpenDeviceDetail,
    required this.onOpenCalibration,
    required this.onConnectProfile,
    required this.onDisconnectProfile,
    super.key,
  });

  final VoidCallback onOpenDeviceDetail;
  final Future<void> Function(DeviceProfile profile) onOpenCalibration;
  final Future<void> Function(DeviceProfile profile) onConnectProfile;
  final Future<void> Function(DeviceProfile profile) onDisconnectProfile;

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectionProvider>(
      builder: (_, ConnectionProvider connection, _) {
        final List<DeviceProfile> profiles = connection.savedDeviceProfiles;
        final List<DeviceProfile> visibleProfiles = profiles.length > 4
            ? profiles.take(4).toList(growable: false)
            : profiles;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.hub_outlined, color: kAccentCyan, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'DEVICES',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(width: 8),
                _SectionCountChip(count: profiles.length),
                const Spacer(),
                HomeTileButton(
                  icon: Icons.tune,
                  size: 18,
                  onPressed: onOpenDeviceDetail,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (visibleProfiles.isEmpty)
              NeumorphicTile(
                depth: 5,
                sunken: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'No saved devices yet',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Open Device Connection to add or test your first endpoint.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: onOpenDeviceDetail,
                        child: const Text('Open Device Connection'),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...visibleProfiles.map(
                (DeviceProfile profile) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _DeviceCard(
                    profile: profile,
                    onOpenDeviceDetail: onOpenDeviceDetail,
                    onOpenCalibration: () => onOpenCalibration(profile),
                    onConnect: () => onConnectProfile(profile),
                    onDisconnect: () => onDisconnectProfile(profile),
                  ),
                ),
              ),
            if (profiles.length > visibleProfiles.length)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onOpenDeviceDetail,
                  child: const Text('View All Devices'),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({
    required this.profile,
    required this.onOpenDeviceDetail,
    required this.onOpenCalibration,
    required this.onConnect,
    required this.onDisconnect,
  });

  final DeviceProfile profile;
  final VoidCallback onOpenDeviceDetail;
  final Future<void> Function() onOpenCalibration;
  final Future<void> Function() onConnect;
  final Future<void> Function() onDisconnect;

  @override
  Widget build(BuildContext context) {
    final ConnectionProvider connection = context.watch<ConnectionProvider>();
    final runtime = connection.runtimeForProfile(profile.id);
    final bool selected = connection.selectedDeviceProfileId == profile.id;
    final FocstimConnectionState runtimeConnectionState =
        runtime?.connectionState ?? FocstimConnectionState.disconnected;
    final bool connected =
        runtimeConnectionState == FocstimConnectionState.connected;
    final bool connecting =
        runtimeConnectionState == FocstimConnectionState.connecting;
    final bool running = runtime?.sessionRunning ?? false;
    final bool muted = runtime?.buttonStateMachine.buttonHoldMuted ?? false;
    final bool inPlayGroup = connection.isProfileInPlayGroup(profile.id);
    final bool calibrating =
        runtime?.calibrationController.pattern != CalibrationPattern.none;
    final bool canSelect =
        selected || connection.canChangeSelectedDeviceProfile;
    final double batterySoc = runtime?.telemetryState.batterySoc ?? 0.0;
    final bool wallPowerPresent =
        runtime?.telemetryState.wallPowerPresent ?? false;
    final double deviceVolume = runtime?.telemetryState.deviceVolume ?? 0.0;
    final bool deviceVolumeLocked =
        runtime?.telemetryState.deviceVolumeLocked ?? false;

    if (!connected && !connecting) {
      return NeumorphicTile(
        depth: 3,
        sunken: !selected,
        onTap: canSelect && !selected
            ? () => unawaited(connection.selectSavedDeviceProfile(profile.id))
            : null,
        child: Row(
          children: <Widget>[
            Icon(
              selected ? Icons.wifi_tethering : Icons.wifi_off,
              size: 16,
              color: selected ? kAccentCyan : Colors.white24,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    profile.displayName,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white54,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '${profile.host}:${profile.port}',
                    style: const TextStyle(color: Colors.white30, fontSize: 11),
                  ),
                ],
              ),
            ),
            _PlayGroupToggleButton(
              inPlayGroup: inPlayGroup,
              onPressed: () => unawaited(
                connection.setProfileInPlayGroup(profile.id, !inPlayGroup),
              ),
            ),
            if (selected)
              _ActionButton(
                label: 'Connect',
                onPressed: () => unawaited(onConnect()),
              )
            else
              _ActionButton(
                label: 'Select',
                onPressed: canSelect
                    ? () => unawaited(
                        connection.selectSavedDeviceProfile(profile.id),
                      )
                    : null,
              ),
          ],
        ),
      );
    }

    return NeumorphicTile(
      depth: 5,
      sunken: !selected,
      onTap: canSelect
          ? () => unawaited(connection.selectSavedDeviceProfile(profile.id))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      profile.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${profile.host}:${profile.port}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              HomeTileButton(
                icon: Icons.more_horiz,
                size: 18,
                onPressed: onOpenDeviceDetail,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              _StateChip(
                label: connecting
                    ? 'CONNECTING'
                    : connected
                    ? 'CONNECTED'
                    : 'DISCONNECTED',
                color: connecting
                    ? const Color(0xFFF0A202)
                    : connected
                    ? const Color(0xFF2E933C)
                    : const Color(0xFF6C757D),
              ),
              if (selected)
                const _StateChip(label: 'SELECTED', color: kAccentCyan),
              if (inPlayGroup)
                const _StateChip(
                  label: 'IN PLAY GROUP',
                  color: Color(0xFF7B61FF),
                ),
              if (running)
                const _StateChip(label: 'RUNNING', color: Color(0xFF00C2FF)),
              if (calibrating)
                const _StateChip(
                  label: 'CALIBRATING',
                  color: Color(0xFFF0A202),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (connected)
            Row(
              children: <Widget>[
                BatteryIndicator(
                  soc: batterySoc / 100.0,
                  charging: wallPowerPresent,
                  animateCharging: false,
                  width: 32,
                  height: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  '${batterySoc.round()}%',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(width: 16),
                VolumeIndicator(
                  volume: deviceVolume,
                  locked: deviceVolumeLocked,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  '${(deviceVolume * 100.0).round()}%',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            )
          else
            Text(
              selected
                  ? 'Selected endpoint ready for connection.'
                  : canSelect
                  ? 'Saved endpoint.'
                  : 'Disconnect current device to switch.',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          if (muted) ...<Widget>[const SizedBox(height: 10), _MutedBanner()],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (!selected)
                _ActionButton(
                  label: 'Select',
                  onPressed: canSelect
                      ? () => unawaited(
                          connection.selectSavedDeviceProfile(profile.id),
                        )
                      : null,
                )
              else if (connected || connecting)
                _ActionButton(
                  label: connected ? 'Disconnect' : 'Connecting...',
                  onPressed: connected && !running
                      ? () => unawaited(onDisconnect())
                      : null,
                )
              else
                _ActionButton(
                  label: 'Connect',
                  onPressed: () => unawaited(onConnect()),
                ),
              _ActionButton(
                label: inPlayGroup ? 'Leave Group' : 'Join Group',
                onPressed: () => unawaited(
                  connection.setProfileInPlayGroup(profile.id, !inPlayGroup),
                ),
              ),
              _ActionButton(
                label: 'Calibrate',
                onPressed: selected
                    ? () => unawaited(onOpenCalibration())
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCountChip extends StatelessWidget {
  const _SectionCountChip({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.40)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _MutedBanner extends StatelessWidget {
  const _MutedBanner();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.error.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 22,
            height: 22,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(Icons.volume_up, size: 18, color: scheme.onErrorContainer),
                Icon(Icons.not_interested, size: 22, color: scheme.error),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Muted By Device - Long Press Knob To Resume',
              style: TextStyle(
                color: scheme.onErrorContainer,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayGroupToggleButton extends StatelessWidget {
  const _PlayGroupToggleButton({
    required this.inPlayGroup,
    required this.onPressed,
  });

  final bool inPlayGroup;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: inPlayGroup ? 'Leave play group' : 'Join play group',
      visualDensity: VisualDensity.compact,
      iconSize: 18,
      color: onPressed == null
          ? Colors.white24
          : inPlayGroup
          ? kAccentCyan
          : Colors.white38,
      icon: Icon(inPlayGroup ? Icons.group : Icons.group_add_outlined),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: onPressed == null ? Colors.white30 : Colors.white70,
        side: BorderSide(
          color: onPressed == null
              ? Colors.white12
              : kAccentCyan.withValues(alpha: 0.35),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        visualDensity: VisualDensity.compact,
      ),
      child: Text(label),
    );
  }
}
