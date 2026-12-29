/// Persists and restores the omi-local choices that must survive reinstall.
/// The backend stores an opaque local_settings payload through the existing preference API.
import 'package:omi/backend/http/api/users.dart';
import 'package:omi/backend/preferences.dart';
import 'package:omi/env/backend_url_override.dart';
import 'package:omi/env/environment_profile.dart';
import 'package:omi/models/stt_provider.dart';
import 'package:omi/utils/logger.dart';

typedef LocalCloudSettingsSaver = Future<bool> Function(Map<String, dynamic> settings);
typedef LocalCloudSettingsFetcher = Future<Map<String, dynamic>?> Function();

/// Saves the omi-local choices that must survive a reinstall or a new login.
Future<void> syncLocalCloudSettings({
  LocalCloudSettingsSaver? saver,
  bool enabled = kOmiLocalBuild,
}) async {
  if (!enabled) return;
  final prefs = SharedPreferencesUtil();
  final config = prefs.customSttConfig;
  final saved = await (saver ?? setLocalCloudSettings)({
    'provider': config.provider.name,
    'url': config.url,
    'send_raw_audio_to_omi': config.sendRawAudioToOmi,
    'transcription_model': prefs.transcriptionModel,
    'auto_sync_offline_recordings': prefs.autoSyncOfflineRecordings,
    'local_audio_retention': prefs.localAudioRetention,
    'unlimited_local_storage_enabled': prefs.unlimitedLocalStorageEnabled,
    'custom_backend_url': prefs.customBackendUrl,
  });
  if (!saved) Logger.debug('Local cloud settings were not saved');
}

/// Restores the account's omi-local choices after login. Older backends without
/// `local_settings` leave the current app defaults untouched.
Future<void> restoreLocalCloudSettings({
  LocalCloudSettingsFetcher? fetcher,
  bool enabled = kOmiLocalBuild,
}) async {
  if (!enabled) return;
  try {
    final response = await (fetcher ?? getLocalCloudSettings)();
    final raw = response?['local_settings'];
    if (raw is! Map) return;
    final settings = Map<String, dynamic>.from(raw);
    final prefs = SharedPreferencesUtil();
    final current = prefs.customSttConfig;
    final provider = SttProvider.fromString(settings['provider']?.toString() ?? current.provider.name);
    await prefs.saveCustomSttConfig(current.copyWith(
      provider: provider,
      url: settings['url']?.toString() ?? current.url,
      sendRawAudioToOmi: settings['send_raw_audio_to_omi'] as bool? ?? current.sendRawAudioToOmi,
    ));

    final model = settings['transcription_model'];
    if (model is String && model.isNotEmpty) prefs.transcriptionModel = model;
    final autoSync = settings['auto_sync_offline_recordings'];
    if (autoSync is bool) prefs.autoSyncOfflineRecordings = autoSync;
    final retention = settings['local_audio_retention'];
    if (retention is String && retention.isNotEmpty) prefs.localAudioRetention = retention;
    final unlimited = settings['unlimited_local_storage_enabled'];
    if (unlimited is bool) prefs.unlimitedLocalStorageEnabled = unlimited;
    final backendUrl = settings['custom_backend_url'];
    if (backendUrl is String && backendUrl.isNotEmpty) {
      prefs.customBackendUrl = backendUrl;
      BackendUrlOverride.restore(backendUrl);
    }
  } catch (error) {
    Logger.debug('Local cloud settings restore failed: $error');
  }
}
