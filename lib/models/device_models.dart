enum FocstimConnectionState { disconnected, connecting, connected, error }

enum OutputModeSelection { threePhase, fourPhase }

enum FocstimProtocolMode { legacyV1, currentV2 }

class FocstimVersionMetadata {
  const FocstimVersionMetadata({
    required this.major,
    required this.minor,
    required this.revision,
    required this.branch,
    required this.comment,
  });

  final int major;
  final int minor;
  final int revision;
  final String branch;
  final String comment;

  String get pretty => '$major.$minor.$revision ($branch)';
}

class FocstimFirmwareVersion extends FocstimVersionMetadata {
  const FocstimFirmwareVersion({
    required super.major,
    required super.minor,
    required super.revision,
    required super.branch,
    required super.comment,
    required this.board,
    this.esp32Firmware,
  });

  final String board;
  final FocstimVersionMetadata? esp32Firmware;

  FocstimProtocolMode get protocolMode =>
      major >= 2 ? FocstimProtocolMode.currentV2 : FocstimProtocolMode.legacyV1;
}

class FocstimCapabilities {
  const FocstimCapabilities({
    required this.threephase,
    required this.fourphase,
    required this.battery,
    required this.deviceVolume,
    required this.lsm6dsox,
    required this.maximumWaveformAmplitudeAmps,
  });

  final bool threephase;
  final bool fourphase;
  final bool battery;
  final bool deviceVolume;
  final bool lsm6dsox;
  final double maximumWaveformAmplitudeAmps;
}
