import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/device_profile.dart';
import '../models/device_models.dart';
import '../providers/connection_provider.dart';
import '../widgets/battery_indicator.dart';
import '../widgets/shared_widgets.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  late final TextEditingController _hostController;
  late final TextEditingController _portController;
  late final FocusNode _hostFocusNode;
  late final FocusNode _portFocusNode;

  Future<void> _showAddDeviceDialog(ConnectionProvider connection) async {
    final _AddDeviceDialogResult? result =
        await showDialog<_AddDeviceDialogResult>(
          context: context,
          builder: (BuildContext context) {
            return _AddDeviceDialog(
              initialHost: connection.host,
              initialPort: connection.port,
              hostHistory: connection.hostHistory,
            );
          },
        );
    if (result == null) {
      return;
    }

    try {
      await connection.saveDeviceProfile(
        host: result.host,
        port: result.port,
        label: result.label,
        select: true,
      );
      if (result.testConnection) {
        await connection.testConnect();
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(connection.lastError ?? error.toString())),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    final ConnectionProvider connection = context.read<ConnectionProvider>();
    _hostController = TextEditingController(text: connection.host);
    _portController = TextEditingController(text: connection.port.toString());
    _hostFocusNode = FocusNode();
    _portFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _hostFocusNode.dispose();
    _portFocusNode.dispose();
    super.dispose();
  }

  void _syncInputs(ConnectionProvider connection) {
    if (!_hostFocusNode.hasFocus && _hostController.text != connection.host) {
      _hostController.text = connection.host;
    }
    final String portText = connection.port.toString();
    if (!_portFocusNode.hasFocus && _portController.text != portText) {
      _portController.text = portText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ConnectionProvider connection = context.watch<ConnectionProvider>();
    _syncInputs(connection);

    return DetailScreenScaffold(
      title: 'Device Connection',
      actions: <Widget>[
        IconButton(
          tooltip: 'Add device',
          onPressed: connection.canChangeSelectedDeviceProfile
              ? () => _showAddDeviceDialog(connection)
              : null,
          icon: const Icon(Icons.add),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: HostHistoryTextField(
                  controller: _hostController,
                  focusNode: _hostFocusNode,
                  hostHistory: connection.hostHistory,
                  onChanged: connection.setHost,
                  historyEnabled: !connection.sessionRunning,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 90,
                child: TextField(
                  controller: _portController,
                  focusNode: _portFocusNode,
                  onChanged: connection.setPort,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Port'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StatusChip(state: connection.connectionState),
          if (connection.firmware != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'FW ${connection.firmware!.pretty}  •  ${connection.firmware!.board}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ),
          if (connection.lastError != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              connection.lastError!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ],
          const SizedBox(height: 16),
          _ConnectButton(connection: connection),
          const SizedBox(height: 20),
          _SavedDevicesSection(connection: connection),
          const SizedBox(height: 12),
          if (connection.connectionState == FocstimConnectionState.connected)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: <Widget>[
                  BatteryIndicator(
                    soc: connection.telemetryBatterySoc / 100.0,
                    charging: connection.telemetryWallPowerPresent,
                    animateCharging: false,
                    width: 36,
                    height: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${connection.telemetryBatterySoc.round()}%'
                    '${connection.telemetryWallPowerPresent ? '  charging' : ''}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          SwitchListTile(
            title: const Text('Enable IMU sensor streaming'),
            subtitle: Text(
              'LSM6DSOX on-device sensors. Applies on next session start. '
              'Capability: ${connection.telemetryImuCapabilityStatus} • '
              'Status: ${connection.telemetryImuStreamingStatus}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            value: connection.imuStreamingEnabled,
            onChanged: connection.sessionRunning
                ? null
                : connection.setImuStreamingEnabled,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _SavedDevicesSection extends StatelessWidget {
  const _SavedDevicesSection({required this.connection});

  final ConnectionProvider connection;

  @override
  Widget build(BuildContext context) {
    final List<DeviceProfile> profiles = connection.savedDeviceProfiles;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Saved Devices',
          style: textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          profiles.isEmpty
              ? 'Test a connection to save this endpoint here.'
              : connection.canChangeSelectedDeviceProfile
              ? 'Tap a saved device to load its IP and port.'
              : 'Disconnect first to switch to another saved device.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        if (profiles.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          ...profiles.map(
            (DeviceProfile profile) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _SavedDeviceTile(connection: connection, profile: profile),
            ),
          ),
        ],
      ],
    );
  }
}

class _AddDeviceDialogResult {
  const _AddDeviceDialogResult({
    required this.host,
    required this.port,
    required this.label,
    required this.testConnection,
  });

  final String host;
  final int port;
  final String? label;
  final bool testConnection;
}

class _AddDeviceDialog extends StatefulWidget {
  const _AddDeviceDialog({
    required this.initialHost,
    required this.initialPort,
    required this.hostHistory,
  });

  final String initialHost;
  final int initialPort;
  final List<String> hostHistory;

  @override
  State<_AddDeviceDialog> createState() => _AddDeviceDialogState();
}

class _AddDeviceDialogState extends State<_AddDeviceDialog> {
  late final TextEditingController _labelController;
  late final TextEditingController _hostController;
  late final TextEditingController _portController;
  late final FocusNode _hostFocusNode;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController();
    _hostController = TextEditingController(text: widget.initialHost);
    _portController = TextEditingController(
      text: widget.initialPort.toString(),
    );
    _hostFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _labelController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _hostFocusNode.dispose();
    super.dispose();
  }

  void _submit({required bool testConnection}) {
    final String host = _hostController.text.trim();
    final int? port = int.tryParse(_portController.text.trim());
    if (host.isEmpty) {
      setState(() {
        _errorText = 'IP address is required.';
      });
      return;
    }
    if (port == null || port <= 0 || port > 65535) {
      setState(() {
        _errorText = 'Enter a valid port between 1 and 65535.';
      });
      return;
    }

    Navigator.of(context).pop(
      _AddDeviceDialogResult(
        host: host,
        port: port,
        label: _labelController.text.trim().isEmpty
            ? null
            : _labelController.text.trim(),
        testConnection: testConnection,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      title: const Text('Add Device'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Device name (optional)',
                hintText: 'Desk Left',
              ),
            ),
            const SizedBox(height: 12),
            HostHistoryTextField(
              controller: _hostController,
              focusNode: _hostFocusNode,
              hostHistory: widget.hostHistory,
              onChanged: (_) {},
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _portController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Port'),
            ),
            if (_errorText != null) ...<Widget>[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorText!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => _submit(testConnection: false),
          child: const Text('Save'),
        ),
        FilledButton(
          onPressed: () => _submit(testConnection: true),
          child: const Text('Save & Test'),
        ),
      ],
    );
  }
}

class _SavedDeviceTile extends StatelessWidget {
  const _SavedDeviceTile({required this.connection, required this.profile});

  final ConnectionProvider connection;
  final DeviceProfile profile;

  @override
  Widget build(BuildContext context) {
    final bool selected = connection.selectedDeviceProfileId == profile.id;
    final bool canSelect =
        selected || connection.canChangeSelectedDeviceProfile;
    final runtime = connection.runtimeForProfile(profile.id);
    final bool connected =
        runtime?.connectionState == FocstimConnectionState.connected;
    final bool connecting =
        runtime?.connectionState == FocstimConnectionState.connecting;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: canSelect
          ? () => connection.selectSavedDeviceProfile(profile.id)
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.7)
                : Colors.white24,
          ),
          color: selected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.02),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 18,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.white38,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    profile.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${profile.host}:${profile.port}',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (connected)
              _SavedDeviceStatusChip(
                label: 'Connected',
                color: const Color(0xFF2E933C),
              )
            else if (connecting)
              const _SavedDeviceStatusChip(
                label: 'Connecting',
                color: Color(0xFFF0A202),
              )
            else if (!canSelect)
              const _SavedDeviceStatusChip(
                label: 'Busy',
                color: Color(0xFFF0A202),
              )
            else if (selected)
              _SavedDeviceStatusChip(
                label: 'Selected',
                color: Theme.of(context).colorScheme.primary,
              ),
            const SizedBox(width: 4),
            if (connected)
              IconButton(
                icon: const Icon(Icons.link_off, size: 18),
                color: Colors.white54,
                tooltip: 'Disconnect device',
                onPressed: connection.anySessionRunning
                    ? null
                    : () => connection.disconnectProfile(profile.id),
              )
            else if (!connecting)
              IconButton(
                icon: const Icon(Icons.link, size: 18),
                color: Colors.white54,
                tooltip: 'Connect device',
                onPressed: connection.anySessionRunning
                    ? null
                    : () => connection.connectProfile(profile.id),
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18),
              color: Colors.white30,
              tooltip: 'Remove saved device',
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (BuildContext ctx) => AlertDialog(
                    title: const Text('Remove device?'),
                    content: Text(
                      'Remove "${profile.displayName}" from saved devices?',
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Remove'),
                      ),
                    ],
                  ),
                ).then((bool? confirmed) {
                  if (confirmed == true) {
                    connection.deleteDeviceProfile(profile.id);
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedDeviceStatusChip extends StatelessWidget {
  const _SavedDeviceStatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.40)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ConnectButton extends StatelessWidget {
  const _ConnectButton({required this.connection});

  final ConnectionProvider connection;

  @override
  Widget build(BuildContext context) {
    final bool connecting =
        connection.connectionState == FocstimConnectionState.connecting;
    final bool connected =
        connection.connectionState == FocstimConnectionState.connected;
    final bool sessionRunning = connection.sessionRunning;

    if (connected) {
      return OutlinedButton(
        onPressed: sessionRunning ? null : () => connection.disconnect(),
        child: const Text('Disconnect'),
      );
    }

    return ElevatedButton(
      onPressed: (connecting || sessionRunning)
          ? null
          : () => connection.testConnect(),
      child: connecting
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Test Connection'),
    );
  }
}
