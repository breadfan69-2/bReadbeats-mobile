import 'dart:math' as math;

import '../generated/protobuf/constants.pbenum.dart' as enums;
import '../models/device_models.dart';

/// Translates the app's stable settings into the wire API used by each
/// supported FOC-Stim firmware generation.
abstract final class FocstimProtocolCompatibility {
  static const double maximumPulseDurationSec = 0.035;
  static const double minimumPulsePauseSec = 0.005;

  static Map<enums.AxisType, double> mapThreePhaseCalibration({
    required FocstimProtocolMode protocolMode,
    required double neutralDb,
    required double rightDb,
    required double centerDb,
  }) {
    if (protocolMode == FocstimProtocolMode.legacyV1) {
      return <enums.AxisType, double>{
        enums.AxisType.AXIS_CALIBRATION_3_UP: neutralDb,
        enums.AxisType.AXIS_CALIBRATION_3_LEFT: rightDb,
        enums.AxisType.AXIS_CALIBRATION_3_CENTER: centerDb,
      };
    }

    final List<double> ratios = _upDownLeftRightToIntensityRatio(
      neutralDb,
      rightDb,
    );
    return <enums.AxisType, double>{
      enums.AxisType.AXIS_CALIBRATION_3_A: _ratioToDb(ratios[0]),
      enums.AxisType.AXIS_CALIBRATION_3_B: _ratioToDb(ratios[1]),
      enums.AxisType.AXIS_CALIBRATION_3_C: _ratioToDb(ratios[2]),
      enums.AxisType.AXIS_CALIBRATION_3_REDUCTION_IN_CENTER:
          (1.0 - math.pow(10.0, centerDb / 10.0)).clamp(0.0, 0.2),
    };
  }

  static double mapPulseFrequency({
    required FocstimProtocolMode protocolMode,
    required double requestedHz,
    required double carrierHz,
    required double pulseWidthCycles,
  }) {
    if (protocolMode == FocstimProtocolMode.legacyV1) {
      return requestedHz;
    }

    final double boundedRequestedHz = requestedHz.clamp(1.0, 200.0);
    final double safeCarrierHz = math.max(carrierHz, 1.0);
    final double pulseDurationSec = math.min(
      math.max(pulseWidthCycles, 0.0) / safeCarrierHz,
      maximumPulseDurationSec,
    );
    final double pauseDurationSec = math.max(
      minimumPulsePauseSec,
      1.0 / boundedRequestedHz - pulseDurationSec,
    );
    return 1.0 / (pulseDurationSec + pauseDurationSec);
  }

  /// Port of Restim's ud_lr_to_intensity_ratio(), preserving its A/B/C
  /// electrode ordering (A neutral, B left, C right).
  static List<double> _upDownLeftRightToIntensityRatio(
    double upDownDb,
    double leftRightDb,
  ) {
    if (upDownDb == 0.0 && leftRightDb == 0.0) {
      return const <double>[1.0, 1.0, 1.0];
    }

    final double theta = math.atan2(leftRightDb, upDownDb) / 2.0;
    final double norm = math.sqrt(
      upDownDb * upDownDb + leftRightDb * leftRightDb,
    );
    final double scale = 1.0 / math.pow(10.0, norm / 10.0);
    final double a = math.sin(-theta);
    final double b = math.cos(theta);
    final double s = scale - 1.0;

    final double t11 = 1.0 + s * a * a;
    final double t12 = s * a * b;
    final double t21 = t12;
    final double t22 = 1.0 + s * b * b;
    const double h = 0.8660254037844386;

    final List<double> intensities = <double>[
      math.sqrt(t11 * t11 + t12 * t12),
      math.sqrt(
        math.pow(-0.5 * t11 + h * t21, 2) + math.pow(-0.5 * t12 + h * t22, 2),
      ),
      math.sqrt(
        math.pow(-0.5 * t11 - h * t21, 2) + math.pow(-0.5 * t12 - h * t22, 2),
      ),
    ];
    final double maximum = intensities.reduce(math.max);
    return intensities
        .map((double intensity) => intensity / maximum)
        .toList(growable: false);
  }

  static double _ratioToDb(double ratio) => 10.0 * math.log(ratio) / math.ln10;
}
