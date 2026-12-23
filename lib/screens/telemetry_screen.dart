import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/connection_provider.dart';
import '../widgets/neumorphic_tile.dart';
import '../widgets/shared_widgets.dart';

class TelemetryScreen extends StatelessWidget {
  const TelemetryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ConnectionProvider connection = context.watch<ConnectionProvider>();
    final selectedProfile = connection.selectedDeviceProfile;
    final selectedRuntime = connection.selectedRuntime;
    final telemetry =
        selectedRuntime?.telemetryState ?? connection.telemetryState;
    final capabilities = selectedRuntime?.capabilities;
    final String imuCapabilityStatus = capabilities == null
        ? 'unknown'
        : (capabilities.lsm6dsox ? 'yes' : 'no');
    final String imuStreamingStatus =
        selectedRuntime?.imuStreamingStatus ?? 'not_requested';
    final int imuNotificationCount = telemetry.categoryCounts['lsm6dsox'] ?? 0;
    final List<MapEntry<String, int>> telemetryCategoryCountEntries =
        telemetry.categoryCountEntries;

    return DetailScreenScaffold(
      title: 'Telemetry',
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: <Widget>[
          if (selectedProfile != null) ...<Widget>[
            SelectedDeviceBanner(
              profile: selectedProfile,
              statusLabel: 'Viewing',
              message:
                  'Telemetry shown here belongs to the currently selected device.',
            ),
            const SizedBox(height: 14),
          ],
          // ── Overview ──
          _SectionTile(
            icon: Icons.analytics_outlined,
            title: AppLocalizations.of(context).overview,
            trailing: _ClearButton(onPressed: connection.clearTelemetry),
            children: <Widget>[
              TelemetryRow(
                label: AppLocalizations.of(context).notifications,
                value: '${telemetry.notificationCount}',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).rateLabel,
                value: '${telemetry.rateHz.toStringAsFixed(1)} Hz',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).categoriesSeen,
                value:
                    '${telemetry.seenCategories}/${ConnectionProvider.totalTelemetryCategories}',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).lastCategory,
                value: telemetry.lastCategory,
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).hdlcDropped,
                value: '${telemetry.hdlcDroppedFrames}',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Signal + Current Stats ──
          _SectionTile(
            icon: Icons.electric_bolt,
            title: AppLocalizations.of(context).signalCurrent,
            children: <Widget>[
              TelemetryRow(
                label: AppLocalizations.of(context).actualPulse,
                value:
                    '${telemetry.actualPulseFrequency.toStringAsFixed(2)} Hz',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).vDrive,
                value: '${telemetry.vDrive.toStringAsFixed(2)} Vpp',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).transformerUtil,
                value:
                    '${(telemetry.transformerUtilization * 100.0).toStringAsFixed(1)}%',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).voltageUtil,
                value:
                    '${(telemetry.voltageUtilization * 100.0).toStringAsFixed(1)}%',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).outputPower,
                value:
                    '${telemetry.outputPowerW.toStringAsFixed(2)} W (${telemetry.outputPowerSkinW.toStringAsFixed(2)} W skin)',
              ),
              const SizedBox(height: 6),
              _ElectrodeQuadRow(
                label: AppLocalizations.of(context).rmsLabel,
                values: <double>[
                  telemetry.rmsA,
                  telemetry.rmsB,
                  telemetry.rmsC,
                  telemetry.rmsD,
                ],
                decimals: 3,
                unit: 'A',
              ),
              _ElectrodeQuadRow(
                label: AppLocalizations.of(context).peakLabel,
                values: <double>[
                  telemetry.peakA,
                  telemetry.peakB,
                  telemetry.peakC,
                  telemetry.peakD,
                ],
                decimals: 3,
                unit: 'A',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── System / Battery / Debug ──
          _SectionTile(
            icon: Icons.battery_charging_full,
            title: AppLocalizations.of(context).systemBattery,
            children: <Widget>[
              TelemetryRow(
                label: AppLocalizations.of(context).systemVariant,
                value: telemetry.systemVariant,
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).stm32Temp,
                value: '${telemetry.systemTempStm32.toStringAsFixed(1)} °C',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).batteryLabel,
                value:
                    '${telemetry.batteryVoltage.toStringAsFixed(2)} V, ${telemetry.batterySoc.toStringAsFixed(1)}%, wall=${telemetry.wallPowerPresent ? 'yes' : 'no'}',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).deviceVolume,
                value:
                    '${(telemetry.deviceVolume * 100.0).toStringAsFixed(1)}% (${telemetry.deviceVolumeLocked ? 'locked' : 'unlocked'})',
              ),
              TelemetryRow(
                label: AppLocalizations.of(context).pressureLabel,
                value: '${telemetry.pressurePa.toStringAsFixed(1)} Pa',
              ),
              TelemetryRow(
                label: 'Button',
                value:
                    '${telemetry.buttonState} @ ${telemetry.buttonTimestampMs} ms',
              ),
              TelemetryRow(
                label: 'Debug String',
                value: telemetry.debugString.isEmpty
                    ? '(none)'
                    : telemetry.debugString,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Model / IMU / Impedance ──
          _SectionTile(
            icon: Icons.sensors,
            title: 'MODEL / IMU',
            children: <Widget>[
              TelemetryRow(
                label: 'IMU Capable (fw)',
                value: imuCapabilityStatus,
              ),
              TelemetryRow(label: 'IMU Stream', value: imuStreamingStatus),
              TelemetryRow(label: 'IMU Notifs', value: '$imuNotificationCount'),
              const SizedBox(height: 6),
              _ElectrodeQuadRow(
                label: 'Out R',
                values: <double>[
                  telemetry.outputResistanceA,
                  telemetry.outputResistanceB,
                  telemetry.outputResistanceC,
                  telemetry.outputResistanceD,
                ],
                decimals: 2,
                unit: 'Ω',
              ),
              _ElectrodeQuadRow(
                label: 'Out X',
                values: <double>[
                  telemetry.outputReluctanceA,
                  telemetry.outputReluctanceB,
                  telemetry.outputReluctanceC,
                  telemetry.outputReluctanceD,
                ],
                decimals: 2,
                unit: 'Ω',
              ),
              _ElectrodeQuadRow(
                label: 'Skin R',
                values: <double>[
                  telemetry.skinResistanceA,
                  telemetry.skinResistanceB,
                  telemetry.skinResistanceC,
                  telemetry.skinResistanceD,
                ],
                decimals: 2,
                unit: 'Ω',
              ),
              _ElectrodeQuadRow(
                label: 'Skin X',
                values: <double>[
                  telemetry.skinReluctanceA,
                  telemetry.skinReluctanceB,
                  telemetry.skinReluctanceC,
                  telemetry.skinReluctanceD,
                ],
                decimals: 2,
                unit: 'Ω',
              ),
              const SizedBox(height: 6),
              TelemetryRow(
                label: 'IMU Acc X/Y/Z',
                value:
                    '${telemetry.accX} / ${telemetry.accY} / ${telemetry.accZ}',
              ),
              TelemetryRow(
                label: 'IMU Gyr X/Y/Z',
                value:
                    '${telemetry.gyrX} / ${telemetry.gyrY} / ${telemetry.gyrZ}',
              ),
              TelemetryRow(
                label: 'AS5311',
                value:
                    '${telemetry.debugAs5311Raw} / ${telemetry.debugAs5311Tracked} / ${telemetry.debugAs5311Flags}',
              ),
              TelemetryRow(
                label: 'Edging thresholds',
                value:
                    '${telemetry.debugEdgingFullPowerThreshold.toStringAsFixed(3)} / ${telemetry.debugEdgingReducedPowerThreshold.toStringAsFixed(3)} / ${telemetry.debugEdgingReduction.toStringAsFixed(3)}',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Category Activity ──
          _SectionTile(
            icon: Icons.category_outlined,
            title: 'CATEGORY ACTIVITY',
            children: <Widget>[
              if (telemetryCategoryCountEntries.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'No categories received yet.',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                )
              else
                ...telemetryCategoryCountEntries.map(
                  (MapEntry<String, int> entry) =>
                      TelemetryRow(label: entry.key, value: '${entry.value}'),
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

// ── Private helper widgets ──────────────────────────────────────────────────

/// A NeumorphicTile that wraps a titled section with an icon header.
class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.icon,
    required this.title,
    required this.children,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return NeumorphicTile(
      depth: 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: kAccentCyan),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              if (trailing case final Widget trailingWidget) trailingWidget,
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

/// Color-coded A/B/C/D electrode value row.
class _ElectrodeQuadRow extends StatelessWidget {
  const _ElectrodeQuadRow({
    required this.label,
    required this.values,
    required this.decimals,
    this.unit = '',
  });

  final String label;
  final List<double> values;
  final int decimals;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 56,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          for (int i = 0; i < values.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                decoration: BoxDecoration(
                  color: kElectrodeColors[i].withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: kElectrodeColors[i].withValues(alpha: 0.3),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  values[i].toStringAsFixed(decimals),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: kElectrodeColors[i],
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          if (unit.isNotEmpty) ...<Widget>[
            const SizedBox(width: 4),
            Text(
              unit,
              style: const TextStyle(color: Colors.white38, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact clear-counters button for the overview tile header.
class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.cleaning_services, size: 14),
        label: const Text('Clear', style: TextStyle(fontSize: 11)),
        style: TextButton.styleFrom(
          foregroundColor: kAccentCyan,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}
