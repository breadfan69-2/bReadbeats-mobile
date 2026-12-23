import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/device_models.dart';
import '../../providers/connection_provider.dart';
import '../../widgets/battery_indicator.dart';
import '../../widgets/neumorphic_tile.dart';
import '../../widgets/volume_indicator.dart';
import 'tile_button.dart';
import '../../l10n/app_localizations.dart';

class ConnectionTile extends StatelessWidget {
  const ConnectionTile({required this.onOpenDetail, super.key});

  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    return Selector<
      ConnectionProvider,
      ({
        FocstimConnectionState connectionState,
        FocstimConnectionState selectedConnectionState,
        int connectedRuntimeCount,
        int connectingRuntimeCount,
        double telemetryBatterySoc,
        bool telemetryWallPowerPresent,
        double telemetryDeviceVolume,
        bool telemetryDeviceVolumeLocked,
      })
    >(
      selector: (_, ConnectionProvider c) => (
        connectionState: c.aggregateConnectionState,
        selectedConnectionState: c.connectionState,
        connectedRuntimeCount: c.connectedRuntimeCount,
        connectingRuntimeCount: c.connectingRuntimeCount,
        telemetryBatterySoc: c.telemetryBatterySoc,
        telemetryWallPowerPresent: c.telemetryWallPowerPresent,
        telemetryDeviceVolume: c.telemetryDeviceVolume,
        telemetryDeviceVolumeLocked: c.telemetryDeviceVolumeLocked,
      ),
      builder: (context, data, _) {
        final bool selectedConnected =
            data.selectedConnectionState == FocstimConnectionState.connected;
        final String summaryLabel = _summaryLabel( context: context,
          connectionState: data.connectionState,
          selectedConnectionState: data.selectedConnectionState,
          connectedRuntimeCount: data.connectedRuntimeCount,
          connectingRuntimeCount: data.connectingRuntimeCount,
        );

        return NeumorphicTile(
          depth: 5,
          sunken: data.connectionState != FocstimConnectionState.connected,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.wifi,
                    size: 20,
                    color: _connectionColor(data.connectionState),
                  ),
                  const Spacer(),
                  HomeTileButton(
                    icon: Icons.more_horiz,
                    size: 18,
                    onPressed: onOpenDetail,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context).deviceTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                summaryLabel,
                style: TextStyle(
                  color: _connectionColor(data.connectionState),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (selectedConnected) ...[
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    BatteryIndicator(
                      soc: data.telemetryBatterySoc / 100.0,
                      charging: data.telemetryWallPowerPresent,
                    ),
                    const SizedBox(width: 10),
                    VolumeIndicator(
                      volume: data.telemetryDeviceVolume,
                      locked: data.telemetryDeviceVolumeLocked,
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static Color _connectionColor(FocstimConnectionState state) {
    return switch (state) {
      FocstimConnectionState.disconnected => const Color(0xFF6C757D),
      FocstimConnectionState.connecting => const Color(0xFFF0A202),
      FocstimConnectionState.connected => const Color(0xFF2E933C),
      FocstimConnectionState.error => const Color(0xFFD73A49),
    };
  }

  static String _connectionLabel(BuildContext context, FocstimConnectionState state) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      FocstimConnectionState.disconnected => l10n.deviceDisconnected,
      FocstimConnectionState.connecting => l10n.deviceConnecting,
      FocstimConnectionState.connected => l10n.deviceConnected,
      FocstimConnectionState.error => l10n.deviceError,
    };
  }

  static String _summaryLabel({
    required BuildContext context,
    required FocstimConnectionState connectionState,
    required FocstimConnectionState selectedConnectionState,
    required int connectedRuntimeCount,
    required int connectingRuntimeCount,
  }) {
    if (connectedRuntimeCount > 0) {
      if (connectedRuntimeCount == 1 &&
          selectedConnectionState != FocstimConnectionState.connected) {
        return '1 connected elsewhere';
      }

      final String selectedLabel = _connectionLabel(context,
        selectedConnectionState,
      ).toLowerCase();
      return '$connectedRuntimeCount connected • selected $selectedLabel';
    }

    if (connectingRuntimeCount > 0) {
      return connectingRuntimeCount == 1
          ? '1 device connecting'
          : '$connectingRuntimeCount devices connecting';
    }

    return _connectionLabel(context, connectionState);
  }
}
