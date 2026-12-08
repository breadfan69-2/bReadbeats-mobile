import 'package:breadbeats_mobile/generated/protobuf/constants.pbenum.dart'
    as enums;
import 'package:breadbeats_mobile/models/device_models.dart';
import 'package:breadbeats_mobile/session/session_start_primer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const SessionStartPrimer primer = SessionStartPrimer();

  Future<Map<enums.AxisType, double>> prime(
    FocstimProtocolMode protocolMode,
  ) async {
    final Map<enums.AxisType, double> sent = <enums.AxisType, double>{};
    await primer.primeAxes(
      moveAxis: (enums.AxisType axis, double value, int intervalMs) async {
        sent[axis] = value;
      },
      outputMode: OutputModeSelection.threePhase,
      initialCarrierHz: 1000.0,
      initialPulseHz: 200.0,
      pulseWidthCycles: 5.0,
      pulseRiseTimeCycles: 4.0,
      normalizedPulseIntervalRandom: 0.1,
      cal3Neutral: -1.0,
      cal3Right: 0.25,
      cal3Center: -0.75,
      cal4A: 0.0,
      cal4B: 0.0,
      cal4C: 0.0,
      cal4D: 0.0,
      protocolMode: protocolMode,
    );
    return sent;
  }

  test(
    'legacy primer preserves calibration axes and pulse frequency',
    () async {
      final Map<enums.AxisType, double> sent = await prime(
        FocstimProtocolMode.legacyV1,
      );
      expect(sent[enums.AxisType.AXIS_CALIBRATION_3_UP], -1.0);
      expect(sent[enums.AxisType.AXIS_CALIBRATION_3_LEFT], 0.25);
      expect(sent[enums.AxisType.AXIS_CALIBRATION_3_CENTER], -0.75);
      expect(sent[enums.AxisType.AXIS_PULSE_FREQUENCY_HZ], 200.0);
      expect(sent, isNot(contains(enums.AxisType.AXIS_CALIBRATION_3_A)));
    },
  );

  test('current primer converts calibration and pulse frequency', () async {
    final Map<enums.AxisType, double> sent = await prime(
      FocstimProtocolMode.currentV2,
    );
    expect(
      sent[enums.AxisType.AXIS_CALIBRATION_3_A],
      closeTo(-0.8823204691936408, 1e-12),
    );
    expect(
      sent[enums.AxisType.AXIS_CALIBRATION_3_REDUCTION_IN_CENTER],
      closeTo(0.15860485835480487, 1e-12),
    );
    expect(sent[enums.AxisType.AXIS_PULSE_FREQUENCY_HZ], closeTo(100.0, 1e-12));
    expect(sent, isNot(contains(enums.AxisType.AXIS_CALIBRATION_3_UP)));
  });
}
