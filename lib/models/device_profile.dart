class DeviceProfile {
  const DeviceProfile({
    required this.id,
    required this.host,
    required this.port,
    this.label,
  });

  factory DeviceProfile.create({
    required String host,
    required int port,
    String? label,
  }) {
    final String normalizedHost = normalizeHost(host);
    if (normalizedHost.isEmpty) {
      throw const FormatException('Device profile host is required');
    }
    final int normalizedPort = normalizePort(port);
    return DeviceProfile(
      id: makeId(host: normalizedHost, port: normalizedPort),
      host: normalizedHost,
      port: normalizedPort,
      label: _normalizeLabel(label),
    );
  }

  factory DeviceProfile.fromJson(Map<String, dynamic> json) {
    final String host = normalizeHost(json['host'] as String? ?? '');
    if (host.isEmpty) {
      throw const FormatException('Device profile host is required');
    }

    final int port = normalizePort(_readPort(json['port']));
    return DeviceProfile(
      id: (json['id'] as String?)?.trim().isNotEmpty == true
          ? (json['id'] as String).trim()
          : makeId(host: host, port: port),
      host: host,
      port: port,
      label: _normalizeLabel(json['label'] as String?),
    );
  }

  static const int defaultPort = 55533;

  final String id;
  final String host;
  final int port;
  final String? label;

  String get displayName =>
      label?.trim().isNotEmpty == true ? label!.trim() : host;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'host': host,
      'port': port,
      if (label != null) 'label': label,
    };
  }

  DeviceProfile copyWith({
    String? id,
    String? host,
    int? port,
    Object? label = _copySentinel,
  }) {
    final String nextHost = normalizeHost(host ?? this.host);
    final int nextPort = normalizePort(port ?? this.port);
    return DeviceProfile(
      id: id ?? makeId(host: nextHost, port: nextPort),
      host: nextHost,
      port: nextPort,
      label: identical(label, _copySentinel)
          ? this.label
          : _normalizeLabel(label as String?),
    );
  }

  static String normalizeHost(String host) => host.trim();

  static int normalizePort(int port) {
    if (port > 0 && port <= 65535) {
      return port;
    }
    return defaultPort;
  }

  static String makeId({required String host, required int port}) {
    return '${normalizeHost(host)}:${normalizePort(port)}';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DeviceProfile &&
            other.id == id &&
            other.host == host &&
            other.port == port &&
            other.label == label;
  }

  @override
  int get hashCode => Object.hash(id, host, port, label);

  static int _readPort(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value.trim()) ?? defaultPort;
    }
    return defaultPort;
  }

  static String? _normalizeLabel(String? label) {
    final String? trimmed = label?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

const Object _copySentinel = Object();
