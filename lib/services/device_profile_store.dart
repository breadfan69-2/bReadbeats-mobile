import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/device_profile.dart';
import '../providers/user_settings.dart';

class DeviceProfileStoreSnapshot {
  const DeviceProfileStoreSnapshot({
    required this.profiles,
    required this.selectedProfileId,
  });

  final List<DeviceProfile> profiles;
  final String? selectedProfileId;

  DeviceProfile? get selectedProfile {
    final String? id = selectedProfileId;
    if (id == null) {
      return null;
    }
    for (final DeviceProfile profile in profiles) {
      if (profile.id == id) {
        return profile;
      }
    }
    return null;
  }
}

class DeviceProfileStore {
  DeviceProfileStore({SharedPreferences? sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  static const String prefsProfilesKey = 'devices.profiles.v1';
  static const String prefsSelectedProfileIdKey = 'devices.selected_profile_id';
  static const String prefsPlayGroupKey = 'devices.play_group.v1';

  final SharedPreferences? _sharedPreferences;

  Future<DeviceProfileStoreSnapshot> load({SharedPreferences? prefs}) async {
    final SharedPreferences sharedPreferences = prefs ?? await _getPrefs();

    final String? rawProfiles = sharedPreferences.getString(prefsProfilesKey);
    if (rawProfiles != null && rawProfiles.trim().isNotEmpty) {
      return _loadStoredSnapshot(sharedPreferences, rawProfiles);
    }

    final DeviceProfileStoreSnapshot migrated = _migrateLegacyPreferences(
      sharedPreferences,
    );
    if (migrated.profiles.isNotEmpty) {
      await saveSnapshot(migrated, prefs: sharedPreferences);
    }
    return migrated;
  }

  Future<void> saveSnapshot(
    DeviceProfileStoreSnapshot snapshot, {
    SharedPreferences? prefs,
  }) async {
    final SharedPreferences sharedPreferences = prefs ?? await _getPrefs();
    final List<Map<String, dynamic>> encodedProfiles = snapshot.profiles
        .map((DeviceProfile profile) => profile.toJson())
        .toList(growable: false);
    await sharedPreferences.setString(
      prefsProfilesKey,
      jsonEncode(encodedProfiles),
    );

    final String? selectedProfileId = _resolveSelectedProfileId(
      profiles: snapshot.profiles,
      requestedSelectedProfileId: snapshot.selectedProfileId,
    );
    if (selectedProfileId == null) {
      await sharedPreferences.remove(prefsSelectedProfileIdKey);
    } else {
      await sharedPreferences.setString(
        prefsSelectedProfileIdKey,
        selectedProfileId,
      );
    }
  }

  Future<DeviceProfileStoreSnapshot> upsertProfile(
    DeviceProfile profile, {
    bool select = true,
    SharedPreferences? prefs,
  }) async {
    final SharedPreferences sharedPreferences = prefs ?? await _getPrefs();
    final DeviceProfileStoreSnapshot current = await load(
      prefs: sharedPreferences,
    );

    final List<DeviceProfile> nextProfiles = <DeviceProfile>[profile];
    for (final DeviceProfile existing in current.profiles) {
      if (existing.id != profile.id) {
        nextProfiles.add(existing);
      }
    }

    final DeviceProfileStoreSnapshot next = DeviceProfileStoreSnapshot(
      profiles: nextProfiles,
      selectedProfileId: select ? profile.id : current.selectedProfileId,
    );
    await saveSnapshot(next, prefs: sharedPreferences);
    return next;
  }

  Future<DeviceProfileStoreSnapshot> removeProfile(
    String profileId, {
    SharedPreferences? prefs,
  }) async {
    final SharedPreferences sharedPreferences = prefs ?? await _getPrefs();
    final DeviceProfileStoreSnapshot current = await load(
      prefs: sharedPreferences,
    );
    final List<DeviceProfile> nextProfiles = current.profiles
        .where((DeviceProfile profile) => profile.id != profileId)
        .toList(growable: false);
    final String? nextSelectedProfileId = current.selectedProfileId == profileId
        ? (nextProfiles.isEmpty ? null : nextProfiles.first.id)
        : current.selectedProfileId;

    final DeviceProfileStoreSnapshot next = DeviceProfileStoreSnapshot(
      profiles: nextProfiles,
      selectedProfileId: nextSelectedProfileId,
    );
    await saveSnapshot(next, prefs: sharedPreferences);
    return next;
  }

  Future<DeviceProfileStoreSnapshot> setSelectedProfileId(
    String? profileId, {
    SharedPreferences? prefs,
  }) async {
    final SharedPreferences sharedPreferences = prefs ?? await _getPrefs();
    final DeviceProfileStoreSnapshot current = await load(
      prefs: sharedPreferences,
    );
    final DeviceProfileStoreSnapshot next = DeviceProfileStoreSnapshot(
      profiles: current.profiles,
      selectedProfileId: profileId,
    );
    await saveSnapshot(next, prefs: sharedPreferences);
    return DeviceProfileStoreSnapshot(
      profiles: current.profiles,
      selectedProfileId: _resolveSelectedProfileId(
        profiles: current.profiles,
        requestedSelectedProfileId: profileId,
      ),
    );
  }

  /// Loads the persisted play-group profile ids (devices that take part in a
  /// multi-device session). Unknown ids are returned as-is; callers intersect
  /// them with the profiles that still exist.
  Future<Set<String>> loadPlayGroup({SharedPreferences? prefs}) async {
    final SharedPreferences sharedPreferences = prefs ?? await _getPrefs();
    final List<String>? stored = sharedPreferences.getStringList(
      prefsPlayGroupKey,
    );
    if (stored == null) {
      return <String>{};
    }
    return stored
        .map((String id) => id.trim())
        .where((String id) => id.isNotEmpty)
        .toSet();
  }

  Future<void> savePlayGroup(
    Set<String> profileIds, {
    SharedPreferences? prefs,
  }) async {
    final SharedPreferences sharedPreferences = prefs ?? await _getPrefs();
    final List<String> sorted = profileIds.toList()..sort();
    if (sorted.isEmpty) {
      await sharedPreferences.remove(prefsPlayGroupKey);
      return;
    }
    await sharedPreferences.setStringList(prefsPlayGroupKey, sorted);
  }

  Future<SharedPreferences> _getPrefs() async {
    return _sharedPreferences ?? await SharedPreferences.getInstance();
  }

  DeviceProfileStoreSnapshot _loadStoredSnapshot(
    SharedPreferences sharedPreferences,
    String rawProfiles,
  ) {
    try {
      final Object decoded = jsonDecode(rawProfiles);
      if (decoded is! List) {
        return const DeviceProfileStoreSnapshot(
          profiles: <DeviceProfile>[],
          selectedProfileId: null,
        );
      }

      final List<DeviceProfile> profiles = <DeviceProfile>[];
      final Set<String> seenIds = <String>{};
      for (final Object? entry in decoded) {
        if (entry is! Map) {
          continue;
        }
        try {
          final DeviceProfile profile = DeviceProfile.fromJson(
            Map<String, dynamic>.from(entry),
          );
          if (seenIds.add(profile.id)) {
            profiles.add(profile);
          }
        } on FormatException {
          continue;
        }
      }

      final String? selectedProfileId = _resolveSelectedProfileId(
        profiles: profiles,
        requestedSelectedProfileId: sharedPreferences.getString(
          prefsSelectedProfileIdKey,
        ),
      );
      return DeviceProfileStoreSnapshot(
        profiles: profiles,
        selectedProfileId: selectedProfileId,
      );
    } on FormatException {
      return const DeviceProfileStoreSnapshot(
        profiles: <DeviceProfile>[],
        selectedProfileId: null,
      );
    }
  }

  DeviceProfileStoreSnapshot _migrateLegacyPreferences(
    SharedPreferences prefs,
  ) {
    final String? savedHost = prefs.getString(UserSettings.prefsHostKey);
    final int savedPort = DeviceProfile.normalizePort(
      prefs.getInt(UserSettings.prefsPortKey) ?? DeviceProfile.defaultPort,
    );
    final List<String> savedHistory =
        prefs.getStringList(UserSettings.prefsHostHistoryKey) ??
        const <String>[];

    final List<DeviceProfile> profiles = <DeviceProfile>[];
    final Set<String> seenIds = <String>{};

    void addProfileForHost(String host) {
      final String normalizedHost = DeviceProfile.normalizeHost(host);
      if (normalizedHost.isEmpty) {
        return;
      }
      final DeviceProfile profile = DeviceProfile.create(
        host: normalizedHost,
        port: savedPort,
      );
      if (seenIds.add(profile.id)) {
        profiles.add(profile);
      }
    }

    if (savedHost != null) {
      addProfileForHost(savedHost);
    }
    for (final String historicalHost in savedHistory) {
      addProfileForHost(historicalHost);
    }

    String? selectedProfileId;
    final String normalizedSelectedHost = DeviceProfile.normalizeHost(
      savedHost ?? '',
    );
    if (normalizedSelectedHost.isNotEmpty) {
      selectedProfileId = DeviceProfile.makeId(
        host: normalizedSelectedHost,
        port: savedPort,
      );
    }

    selectedProfileId = _resolveSelectedProfileId(
      profiles: profiles,
      requestedSelectedProfileId: selectedProfileId,
    );

    return DeviceProfileStoreSnapshot(
      profiles: profiles,
      selectedProfileId: selectedProfileId,
    );
  }

  static String? _resolveSelectedProfileId({
    required List<DeviceProfile> profiles,
    required String? requestedSelectedProfileId,
  }) {
    if (profiles.isEmpty) {
      return null;
    }
    final String? trimmed = requestedSelectedProfileId?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      for (final DeviceProfile profile in profiles) {
        if (profile.id == trimmed) {
          return trimmed;
        }
      }
    }
    return profiles.first.id;
  }
}
