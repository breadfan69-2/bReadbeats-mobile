import 'package:breadbeats_mobile/generated/protobuf/constants.pbenum.dart'
    as enums;
import 'package:breadbeats_mobile/generated/protobuf/messages.pb.dart' as msg;
import 'package:breadbeats_mobile/models/device_models.dart';
import 'package:breadbeats_mobile/services/focstim_protocol_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('three-phase calibration compatibility', () {
    test('legacy mode preserves axis IDs and values', () {
      final Map<enums.AxisType, double> result =
          FocstimProtocolCompatibility.mapThreePhaseCalibration(
            protocolMode: FocstimProtocolMode.legacyV1,
            neutralDb: -1.0,
            rightDb: 0.25,
            centerDb: -0.75,
          );

      expect(result, <enums.AxisType, double>{
        enums.AxisType.AXIS_CALIBRATION_3_UP: -1.0,
        enums.AxisType.AXIS_CALIBRATION_3_LEFT: 0.25,
        enums.AxisType.AXIS_CALIBRATION_3_CENTER: -0.75,
      });
    });

    test('current mode matches Restim reference values', () {
      final Map<enums.AxisType, double> result =
          FocstimProtocolCompatibility.mapThreePhaseCalibration(
            protocolMode: FocstimProtocolMode.currentV2,
            neutralDb: -1.0,
            rightDb: 0.25,
            centerDb: -0.75,
          );

      expect(
        result[enums.AxisType.AXIS_CALIBRATION_3_A],
        closeTo(-0.8823204691936408, 1e-12),
      );
      expect(
        result[enums.AxisType.AXIS_CALIBRATION_3_B],
        closeTo(-0.19107340085079488, 1e-12),
      );
      expect(result[enums.AxisType.AXIS_CALIBRATION_3_C], closeTo(0.0, 1e-12));
      expect(
        result[enums.AxisType.AXIS_CALIBRATION_3_REDUCTION_IN_CENTER],
        closeTo(0.15860485835480487, 1e-12),
      );
    });

    test('neutral calibration and center limits match firmware ranges', () {
      final Map<enums.AxisType, double> neutral =
          FocstimProtocolCompatibility.mapThreePhaseCalibration(
            protocolMode: FocstimProtocolMode.currentV2,
            neutralDb: 0.0,
            rightDb: 0.0,
            centerDb: 1.0,
          );
      expect(neutral[enums.AxisType.AXIS_CALIBRATION_3_A], 0.0);
      expect(neutral[enums.AxisType.AXIS_CALIBRATION_3_B], 0.0);
      expect(neutral[enums.AxisType.AXIS_CALIBRATION_3_C], 0.0);
      expect(
        neutral[enums.AxisType.AXIS_CALIBRATION_3_REDUCTION_IN_CENTER],
        0.0,
      );

      final Map<enums.AxisType, double> minimum =
          FocstimProtocolCompatibility.mapThreePhaseCalibration(
            protocolMode: FocstimProtocolMode.currentV2,
            neutralDb: 0.0,
            rightDb: 0.0,
            centerDb: -100.0,
          );
      expect(
        minimum[enums.AxisType.AXIS_CALIBRATION_3_REDUCTION_IN_CENTER],
        0.2,
      );
    });
  });

  group('pulse frequency compatibility', () {
    test('legacy mode leaves requested frequency unchanged', () {
      expect(
        FocstimProtocolCompatibility.mapPulseFrequency(
          protocolMode: FocstimProtocolMode.legacyV1,
          requestedHz: 200.0,
          carrierHz: 300.0,
          pulseWidthCycles: 20.0,
        ),
        200.0,
      );
    });

    test('current mode preserves frequency when the pause is sufficient', () {
      expect(
        FocstimProtocolCompatibility.mapPulseFrequency(
          protocolMode: FocstimProtocolMode.currentV2,
          requestedHz: 40.0,
          carrierHz: 1000.0,
          pulseWidthCycles: 5.0,
        ),
        closeTo(40.0, 1e-12),
      );
    });

    test('current mode enforces 5ms pause and 35ms pulse duration', () {
      expect(
        FocstimProtocolCompatibility.mapPulseFrequency(
          protocolMode: FocstimProtocolMode.currentV2,
          requestedHz: 200.0,
          carrierHz: 1000.0,
          pulseWidthCycles: 5.0,
        ),
        closeTo(100.0, 1e-12),
      );
      expect(
        FocstimProtocolCompatibility.mapPulseFrequency(
          protocolMode: FocstimProtocolMode.currentV2,
          requestedHz: 500.0,
          carrierHz: 300.0,
          pulseWidthCycles: 20.0,
        ),
        closeTo(25.0, 1e-12),
      );
    });
  });

  test('firmware protobuf round trip keeps ESP32 metadata optional', () {
    final msg.ResponseFirmwareVersion withEsp32 = msg.ResponseFirmwareVersion(
      board: enums.BoardIdentifier.BOARD_FOCSTIM_V4,
      stm32FirmwareVersion2: msg.FirmwareVersion(
        major: 2,
        minor: 0,
        revision: 3,
        branch: 'main',
      ),
      esp32FirmwareVersion: msg.FirmwareVersion(
        major: 1,
        minor: 2,
        revision: 3,
        branch: 'main',
      ),
    );
    final msg.ResponseFirmwareVersion decoded =
        msg.ResponseFirmwareVersion.fromBuffer(withEsp32.writeToBuffer());
    expect(decoded.hasEsp32FirmwareVersion(), isTrue);
    expect(decoded.esp32FirmwareVersion.major, 1);
    expect(decoded.stm32FirmwareVersion2.revision, 3);

    final msg.ResponseFirmwareVersion withoutEsp32 =
        msg.ResponseFirmwareVersion(
          stm32FirmwareVersion2: msg.FirmwareVersion(
            major: 2,
            minor: 0,
            revision: 3,
            branch: 'main',
          ),
        );
    final msg.ResponseFirmwareVersion legacyDecoded =
        msg.ResponseFirmwareVersion.fromBuffer(withoutEsp32.writeToBuffer());
    expect(legacyDecoded.hasEsp32FirmwareVersion(), isFalse);
  });
}
