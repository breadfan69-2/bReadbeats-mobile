import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/device_profile.dart';
import '../models/device_models.dart';
import '../models/enums.dart';
import '../providers/connection_provider.dart';
import '../providers/telemetry_state.dart';
import '../widgets/neumorphic_tile.dart';
import '../widgets/phase_visualizer.dart';
import '../widgets/shared_widgets.dart';

class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({super.key});

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  static const Duration _sliderMinTouchDuration = Duration(milliseconds: 180);

  static const Map<CalibrationPattern, String> _pattern3Labels =
      <CalibrationPattern, String>{
        CalibrationPattern.none: 'None',
        CalibrationPattern.circle: 'Circle (CW)',
        CalibrationPattern.circleReverse: 'Circle (CCW)',
      };

  static const Map<CalibrationPattern, String> _pattern4Labels =
      <CalibrationPattern, String>{
        CalibrationPattern.none: 'None',
        CalibrationPattern.sequential1234: '1→2→3→4',
        CalibrationPattern.sequential4321: '4→3→2→1',
      };

  static const double _patternSpeedUiToRpsScale = 0.25;
  static const double _patternSpeedUiMin = 0.2;
  static const double _patternSpeedUiMax = 20.0;

  List<double> _impedanceValues(TelemetryState telemetry, bool isFourPhase) {
    final List<double> skin = <double>[
      telemetry.skinResistanceA,
      telemetry.skinResistanceB,
      telemetry.skinResistanceC,
      telemetry.skinResistanceD,
    ];
    final List<double> output = <double>[
      telemetry.outputResistanceA,
      telemetry.outputResistanceB,
      telemetry.outputResistanceC,
      telemetry.outputResistanceD,
    ];
    final double constant = telemetry.outputResistanceConstant;
    final int count = isFourPhase ? 4 : 3;

    return List<double>.generate(count, (int index) {
      final double skinValue = skin[index];
      if (skinValue > 0.0) {
        return skinValue;
      }

      final double outputValue = output[index];
      if (outputValue <= 0.0) {
        return 0.0;
      }
      if (constant > 0.0 && outputValue > constant) {
        return (outputValue - constant).clamp(0.0, outputValue).toDouble();
      }
      return outputValue;
    }, growable: false);
  }

  String _formatImpedance(double value) {
    if (!value.isFinite || value <= 0.0) {
      return '--';
    }
    return '${value.toStringAsFixed(0)} Ω';
  }

  double _patternSpeedUiValue(ConnectionProvider connection) {
    return (connection.calibrationPatternSpeed / _patternSpeedUiToRpsScale)
        .clamp(_patternSpeedUiMin, _patternSpeedUiMax)
        .toDouble();
  }

  void _setPatternSpeedFromUi(ConnectionProvider connection, double uiValue) {
    connection.setCalibrationPatternSpeed(uiValue * _patternSpeedUiToRpsScale);
  }

  Widget _buildElectrodeIntensityBars(
    List<double> electrodeLevels,
    List<String> electrodeLabels,
    List<double> impedanceValues,
  ) {
    return SizedBox(
      height: 64,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List<Widget>.generate(electrodeLevels.length, (int i) {
          final double level = electrodeLevels[i].clamp(0.0, 1.0).toDouble();
          final String label = electrodeLabels[i];
          final String impedance = i < impedanceValues.length
              ? _formatImpedance(impedanceValues[i])
              : '--';
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            return Stack(
                              alignment: Alignment.bottomCenter,
                              children: <Widget>[
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  curve: Curves.easeOutCubic,
                                  height: constraints.maxHeight * level,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: kElectrodeColors[i],
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ],
                            );
                          },
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      color: kElectrodeColors[i],
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    impedance,
                    style: TextStyle(
                      color: kElectrodeColors[i].withValues(alpha: 0.75),
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ConnectionProvider connection = context.watch<ConnectionProvider>();
    final DeviceProfile? selectedProfile = connection.selectedDeviceProfile;
    final selectedRuntime = connection.selectedRuntime;
    final telemetry =
        selectedRuntime?.telemetryState ?? connection.telemetryState;
    final bool is4 = connection.outputMode == OutputModeSelection.fourPhase;
    final List<String> electrodeLabels = connection.visibleElectrodeLabels;
    final List<double> impedanceValues = _impedanceValues(telemetry, is4);
    final Map<CalibrationPattern, String> patternLabels = is4
        ? _pattern4Labels
        : _pattern3Labels;
    // If current pattern isn't valid for this mode, show none.
    final CalibrationPattern activePattern =
        patternLabels.containsKey(connection.calibrationPattern)
        ? connection.calibrationPattern
        : CalibrationPattern.none;
    final double speedUiValue = _patternSpeedUiValue(connection);
    final double cal3A = selectedRuntime?.cal3Neutral ?? connection.cal3A;
    final double cal3B = selectedRuntime?.cal3Right ?? connection.cal3B;
    final double cal3C = selectedRuntime?.cal3Center ?? connection.cal3C;
    final double cal4A = selectedRuntime?.cal4A ?? connection.cal4A;
    final double cal4B = selectedRuntime?.cal4B ?? connection.cal4B;
    final double cal4C = selectedRuntime?.cal4C ?? connection.cal4C;
    final double cal4D = selectedRuntime?.cal4D ?? connection.cal4D;

    return DetailScreenScaffold(
      title: connection.outputMode == OutputModeSelection.threePhase
          ? AppLocalizations.of(context).threePhaseCalibration
          : AppLocalizations.of(context).fourPhaseCalibration,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: <Widget>[
                  if (selectedProfile != null) ...<Widget>[
                    SelectedDeviceBanner(
                      profile: selectedProfile,
                      statusLabel: AppLocalizations.of(context).editing,
                      message:
                          'Electrode calibration values on this screen apply only to this saved device. Pattern controls remain shared.',
                    ),
                    const SizedBox(height: 12),
                  ],
                  // ── Phase visualizer ──
                  PhasePositionVisualizer(
                    isFourPhase:
                        connection.outputMode == OutputModeSelection.fourPhase,
                    animate:
                        connection.captureRunning ||
                        connection.calibrationPattern !=
                            CalibrationPattern.none,
                    alpha: connection.positionAlpha,
                    beta: connection.positionBeta,
                    gamma: connection.positionGamma,
                    electrodeLevels: connection.visibleElectrodeLevels,
                    active:
                        connection.audioMotionActive ||
                        connection.calibrationPattern !=
                            CalibrationPattern.none,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _PinnedElectrodeBarsHeaderDelegate(
              child: _buildElectrodeIntensityBars(
                connection.visibleElectrodeLevels,
                electrodeLabels,
                impedanceValues,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: <Widget>[
                  const Divider(),

                  // ── Output mode selector ──
                  Text(
                    AppLocalizations.of(context).outputMode,
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<OutputModeSelection>(
                    segments: <ButtonSegment<OutputModeSelection>>[
                      ButtonSegment<OutputModeSelection>(
                        value: OutputModeSelection.threePhase,
                        label: Text(AppLocalizations.of(context).threePhase),
                      ),
                      ButtonSegment<OutputModeSelection>(
                        value: OutputModeSelection.fourPhase,
                        label: Text(AppLocalizations.of(context).fourPhase),
                      ),
                    ],
                    selected: <OutputModeSelection>{connection.outputMode},
                    onSelectionChanged:
                        (Set<OutputModeSelection> selected) async {
                          if (selected.isEmpty) return;
                          await connection.setOutputMode(selected.first);
                        },
                  ),
                  const SizedBox(height: 16),
                  const Divider(),

                  // ── Test pattern selector ──
                  Text(
                    AppLocalizations.of(context).testPattern,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: patternLabels.entries.map((
                      MapEntry<CalibrationPattern, String> e,
                    ) {
                      final bool selected = activePattern == e.key;
                      return ChoiceChip(
                        label: Text(e.value),
                        selected: selected,
                        selectedColor: kAccentCyan.withValues(alpha: 0.25),
                        backgroundColor: kNeumorphicLighter,
                        labelStyle: TextStyle(
                          color: selected ? kAccentCyan : Colors.white60,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 13,
                        ),
                        side: BorderSide(
                          color: selected
                              ? kAccentCyan.withValues(alpha: 0.5)
                              : Colors.white12,
                        ),
                        onSelected: (_) {
                          if (e.key != CalibrationPattern.none &&
                              connection.captureRunning &&
                              connection.sessionRunning) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context).calibrationPatternUnavailable,
                                ),
                              ),
                            );
                            return;
                          }
                          connection.setCalibrationPattern(e.key);
                        },
                      );
                    }).toList(),
                  ),
                  if (activePattern != CalibrationPattern.none) ...<Widget>[
                    const SizedBox(height: 8),
                    LabeledSlider(
                      label: 'Speed (${speedUiValue.toStringAsFixed(2)}×)',
                      value: speedUiValue,
                      min: _patternSpeedUiMin,
                      max: _patternSpeedUiMax,
                      divisions: 198,
                      minTouchDuration: _sliderMinTouchDuration,
                      onChanged: (double uiValue) {
                        _setPatternSpeedFromUi(connection, uiValue);
                      },
                    ),
                  ],
                  const Divider(),

                  // ── Electrode calibration sliders ──
                  if (connection.outputMode ==
                      OutputModeSelection.threePhase) ...<Widget>[
                    LabeledSlider(
                      label: AppLocalizations.of(context).electrodeLabels(electrodeLabels[0]),
                      value: cal3A,
                      min: -6.0,
                      max: 6.0,
                      divisions: 120,
                      minTouchDuration: _sliderMinTouchDuration,
                      onChanged: connection.setCal3A,
                    ),
                    LabeledSlider(
                      label: AppLocalizations.of(context).electrodeLabels(electrodeLabels[1]),
                      value: cal3B,
                      min: -6.0,
                      max: 6.0,
                      divisions: 120,
                      minTouchDuration: _sliderMinTouchDuration,
                      onChanged: connection.setCal3B,
                    ),
                    LabeledSlider(
                      label: AppLocalizations.of(context).electrodeLabels(electrodeLabels[2]),
                      value: cal3C,
                      min: -6.0,
                      max: 0.0,
                      divisions: 60,
                      minTouchDuration: _sliderMinTouchDuration,
                      onChanged: connection.setCal3C,
                    ),
                  ] else ...<Widget>[
                    LabeledSlider(
                      label: AppLocalizations.of(context).electrodeLabels('A'),
                      value: cal4A,
                      min: -6.0,
                      max: 6.0,
                      divisions: 120,
                      minTouchDuration: _sliderMinTouchDuration,
                      onChanged: connection.setCal4A,
                    ),
                    LabeledSlider(
                      label: AppLocalizations.of(context).electrodeLabels('B'),
                      value: cal4B,
                      min: -6.0,
                      max: 6.0,
                      divisions: 120,
                      minTouchDuration: _sliderMinTouchDuration,
                      onChanged: connection.setCal4B,
                    ),
                    LabeledSlider(
                      label: AppLocalizations.of(context).electrodeLabels('C'),
                      value: cal4C,
                      min: -6.0,
                      max: 6.0,
                      divisions: 120,
                      minTouchDuration: _sliderMinTouchDuration,
                      onChanged: connection.setCal4C,
                    ),
                    LabeledSlider(
                      label: AppLocalizations.of(context).electrodeLabels('D'),
                      value: cal4D,
                      min: -6.0,
                      max: 6.0,
                      divisions: 120,
                      minTouchDuration: _sliderMinTouchDuration,
                      onChanged: connection.setCal4D,
                    ),
                  ],
                  const Divider(),

                  // ── Carrier frequency range ──
                  LabeledRangeSlider(
                    label: AppLocalizations.of(context).carrierFreqRange,
                    values: RangeValues(
                      connection.carrierMinHz,
                      connection.carrierMaxHz,
                    ),
                    min: 300.0,
                    max: 2000.0,
                    divisions: 170,
                    minTouchDuration: _sliderMinTouchDuration,
                    onChanged: (RangeValues v) {
                      connection.setCarrierRange(v.start, v.end);
                    },
                  ),
                  const Divider(),

                  // ── Intensity cap ──
                  LabeledSlider(
                    label: AppLocalizations.of(context).intensityCap,
                    value: connection.intensityCap,
                    min: 0.0,
                    max: 100.0,
                    divisions: 100,
                    minTouchDuration: _sliderMinTouchDuration,
                    onChanged: connection.setIntensityCap,
                  ),
                  const Divider(),

                  LabeledSlider(
                    label: AppLocalizations.of(context).tauLabel,
                    value: connection.tauMicros,
                    min: 0.0,
                    max: 1000.0,
                    divisions: 200,
                    minTouchDuration: _sliderMinTouchDuration,
                    onChanged: connection.setTauMicros,
                  ),
                  if (telemetry.outputResistanceConstant > 0.0) ...<Widget>[
                    const Divider(),
                    Text(
                      AppLocalizations.of(context).outputConstant(telemetry.outputResistanceConstant.toStringAsFixed(0)),
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinnedElectrodeBarsHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  _PinnedElectrodeBarsHeaderDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => 80;

  @override
  double get maxExtent => 80;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: const Color(0xFF1A1A2E),
      elevation: overlapsContent ? 2 : 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedElectrodeBarsHeaderDelegate oldDelegate) {
    return true;
  }
}
