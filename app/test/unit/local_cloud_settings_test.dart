import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:omi/backend/preferences.dart';
import 'package:omi/env/backend_url_override.dart';
import 'package:omi/env/env.dart';
import 'package:omi/models/stt_provider.dart';
import 'package:omi/services/local_cloud_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Env.clearApiBaseUrlOverrideForTesting);

  test('local cloud settings sync and restore', () async {
    SharedPreferences.setMockInitialValues({
      'customSttConfig': jsonEncode({
        'provider': 'customLive',
        'url': 'wss://primary.neon-cirius.ts.net:8444',
      }),
      'unlimitedLocalStorageEnabled': true,
    });
    await SharedPreferencesUtil.init();
    final prefs = SharedPreferencesUtil();
    prefs.customBackendUrl = 'http://100.72.143.11:11500/';
    final saved = <String, dynamic>{};

    await syncLocalCloudSettings(
      enabled: true,
      saver: (settings) async {
        saved.addAll(settings);
        return true;
      },
    );

    expect(saved['provider'], 'customLive');
    expect(saved['url'], 'wss://primary.neon-cirius.ts.net:8444');
    expect(saved['auto_sync_offline_recordings'], isTrue);
    expect(saved['unlimited_local_storage_enabled'], isTrue);

    prefs.autoSyncOfflineRecordings = false;
    prefs.unlimitedLocalStorageEnabled = false;
    await restoreLocalCloudSettings(
      enabled: true,
      fetcher: () async => {'local_settings': saved},
    );

    expect(prefs.customSttConfig.provider, SttProvider.customLive);
    expect(prefs.autoSyncOfflineRecordings, isTrue);
    expect(prefs.unlimitedLocalStorageEnabled, isTrue);
    expect(prefs.customBackendUrl, 'http://100.72.143.11:11500/');
    expect(Env.apiBaseUrl, 'http://100.72.143.11:11500/');
  });
}
